#!/usr/bin/env python3
"""Smart audio ducking daemon.

Watches MPRIS players through playerctl and ducks the primary player's
PipeWire stream (via wpctl) whenever another player is playing.

Rules:
1. Primary artist metadata empty -> volume 0%.
2. Artist non-empty and a transient player is playing -> 50%, otherwise 100%.
3. The target is re-applied every cycle to correct external volume resets.
"""

from __future__ import annotations

import argparse
import asyncio
import json
import logging
import signal
import sys
from pathlib import Path
from typing import AsyncIterator, Dict, Optional, Set

LOG = logging.getLogger("audio-manager")


class Config:
    PRIMARY_PLAYER = "spotify"
    TRANSIENT_PLAYER = "*"
    CHECK_INTERVAL = 0.2
    FADE_STEPS = 10
    FADE_DURATION = 0.5
    RESTORE_GRACE_PERIOD = 0.5
    VOLUME_FULL = 1.0
    VOLUME_DUCKED = 0.5
    VOLUME_MUTED = 0.0
    VOLUME_EPSILON = 0.01
    NODE_LOOKUP_COOLDOWN = 1.0
    PAUSE_LOCK_FILE = Path.home() / ".cache" / "audio_manager_paused"
    DEFAULT_BLACKLIST = {"playerctld"}
    PLAYERCTL_BIN = "playerctl"

    def __init__(self) -> None:
        self.primary_player: str = self.PRIMARY_PLAYER
        self.transient_player: str = self.TRANSIENT_PLAYER
        self.check_interval: float = self.CHECK_INTERVAL
        self.fade_steps: int = self.FADE_STEPS
        self.fade_duration: float = self.FADE_DURATION
        self.restore_grace_period: float = self.RESTORE_GRACE_PERIOD
        self.volume_full: float = self.VOLUME_FULL
        self.volume_ducked: float = self.VOLUME_DUCKED
        self.volume_muted: float = self.VOLUME_MUTED
        self.volume_epsilon: float = self.VOLUME_EPSILON
        self.node_lookup_cooldown: float = self.NODE_LOOKUP_COOLDOWN
        self.pause_lock_file: Path = self.PAUSE_LOCK_FILE
        self.blacklist: Set[str] = set(self.DEFAULT_BLACKLIST)
        self.debug: bool = False

    @classmethod
    def from_args(cls, args: argparse.Namespace) -> "Config":
        cfg = cls()
        cfg.primary_player = args.primary
        cfg.transient_player = args.transient
        cfg.check_interval = args.interval
        cfg.fade_steps = max(1, args.fade_steps)
        cfg.fade_duration = max(0.0, args.fade_duration)
        cfg.restore_grace_period = max(0.0, args.grace_period)
        cfg.pause_lock_file = Path(args.lock_file).expanduser()
        cfg.debug = args.debug

        if args.blacklist:
            cfg.blacklist |= {n.strip().lower() for n in args.blacklist.split(",") if n.strip()}
        if args.blacklist_json:
            cfg.blacklist |= cls._load_blacklist_json(args.blacklist_json)
        return cfg

    @staticmethod
    def _load_blacklist_json(path: str) -> Set[str]:
        p = Path(path).expanduser()
        try:
            with p.open("r", encoding="utf-8") as fh:
                data = json.load(fh)
        except (OSError, json.JSONDecodeError) as exc:
            LOG.error("Failed to load blacklist JSON from %s: %s", p, exc)
            return set()

        if isinstance(data, dict):
            entries = data.get("blacklist", [])
        elif isinstance(data, list):
            entries = data
        else:
            LOG.error("Unsupported blacklist JSON structure in %s", p)
            return set()
        return {str(x).strip().lower() for x in entries if str(x).strip()}


async def run_cmd(*cmd: str, timeout: float = 5.0) -> str:
    """Run a command and return stripped stdout. Raises RuntimeError on failure."""
    try:
        proc = await asyncio.create_subprocess_exec(
            *cmd,
            stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.DEVNULL,
        )
    except FileNotFoundError as exc:
        raise RuntimeError(f"'{cmd[0]}' not found in PATH") from exc

    try:
        out, _ = await asyncio.wait_for(proc.communicate(), timeout=timeout)
    except asyncio.TimeoutError as exc:
        proc.kill()
        await proc.wait()
        raise RuntimeError(f"{cmd[0]} timed out after {timeout}s") from exc

    if proc.returncode != 0:
        raise RuntimeError(f"{cmd[0]} exited with {proc.returncode}")
    return out.decode(errors="replace").strip()


async def run_playerctl(*args: str) -> str:
    """Like run_cmd, but a non-zero exit (e.g. no players) yields an empty string."""
    try:
        return await run_cmd(Config.PLAYERCTL_BIN, *args)
    except RuntimeError as exc:
        if "not found" in str(exc) or "timed out" in str(exc):
            raise
        return ""


async def stream_playerctl(*args: str) -> AsyncIterator[str]:
    """Yield lines from a `playerctl --follow` process, respawning it if it exits."""
    while True:
        proc: Optional[asyncio.subprocess.Process] = None
        try:
            proc = await asyncio.create_subprocess_exec(
                Config.PLAYERCTL_BIN,
                *args,
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.DEVNULL,
            )
            assert proc.stdout is not None
            async for raw_line in proc.stdout:
                yield raw_line.decode(errors="replace").rstrip("\n")
        except asyncio.CancelledError:
            if proc is not None and proc.returncode is None:
                proc.kill()
                await proc.wait()
            raise
        except FileNotFoundError:
            LOG.error("'%s' not found in PATH; retrying in 5s", Config.PLAYERCTL_BIN)
            await asyncio.sleep(5.0)
            continue
        except Exception as exc:  # noqa: BLE001
            LOG.warning("playerctl stream %s crashed: %s", args, exc)

        if proc is not None and proc.returncode is None:
            proc.kill()
            await proc.wait()
        await asyncio.sleep(1.0)


class VolumeController:
    """Controls the volume of the primary player's PipeWire output stream."""

    def __init__(self, player: str, cfg: Config) -> None:
        self.player = player
        self.cfg = cfg
        self._node_id: Optional[int] = None
        self._last_lookup: float = 0.0
        self._current_target: Optional[float] = None
        self._fade_task: Optional[asyncio.Task] = None
        self._last_known_volume: float = cfg.volume_full

    def is_idle(self) -> bool:
        return self._fade_task is None or self._fade_task.done()

    async def _find_node_id(self) -> Optional[int]:
        try:
            data = json.loads(await run_cmd("pw-dump"))
        except (RuntimeError, json.JSONDecodeError) as exc:
            LOG.debug("pw-dump failed: %s", exc)
            return None

        wanted = self.player.lower()
        for obj in data:
            if obj.get("type") != "PipeWire:Interface:Node":
                continue
            props = obj.get("info", {}).get("props", {})
            if props.get("media.class") != "Stream/Output/Audio":
                continue
            names = (props.get("node.name"), props.get("application.name"), props.get("media.name"))
            if any(isinstance(n, str) and n.lower() == wanted for n in names):
                return obj["id"]
        return None

    async def _resolve_node(self) -> Optional[int]:
        if self._node_id is not None:
            return self._node_id
        now = asyncio.get_running_loop().time()
        if now - self._last_lookup < self.cfg.node_lookup_cooldown:
            return None
        self._last_lookup = now
        self._node_id = await self._find_node_id()
        if self._node_id is not None:
            LOG.debug("Resolved PipeWire node %s for '%s'", self._node_id, self.player)
        return self._node_id

    async def _wpctl(self, command: str, *extra: str) -> Optional[str]:
        node = await self._resolve_node()
        if node is None:
            return None
        try:
            return await run_cmd("wpctl", command, str(node), *extra)
        except RuntimeError as exc:
            LOG.debug("wpctl %s failed for node %s: %s", command, node, exc)
            self._node_id = None
            return None

    async def get_volume(self) -> Optional[float]:
        out = await self._wpctl("get-volume")
        if not out:
            return None
        try:
            return float(out.split()[1])
        except (IndexError, ValueError):
            LOG.debug("Unparseable wpctl output: %r", out)
            return None

    async def set_volume(self, value: float) -> None:
        value = max(0.0, min(1.0, value))
        if await self._wpctl("set-volume", f"{value:.3f}") is not None:
            self._last_known_volume = value

    async def fade_to(self, target: float) -> None:
        target = max(0.0, min(1.0, target))

        if self._current_target is not None and abs(self._current_target - target) < self.cfg.volume_epsilon:
            return

        if self._fade_task is not None and not self._fade_task.done():
            self._fade_task.cancel()
            try:
                await self._fade_task
            except asyncio.CancelledError:
                pass

        self._current_target = target
        self._fade_task = asyncio.create_task(self._do_fade(target))

    async def _do_fade(self, target: float) -> None:
        start = await self.get_volume()
        if start is None:
            start = self._last_known_volume

        steps = max(1, self.cfg.fade_steps)
        delta = target - start

        if abs(delta) < self.cfg.volume_epsilon or self.cfg.fade_duration <= 0:
            await self.set_volume(target)
            return

        step_delay = self.cfg.fade_duration / steps
        try:
            for i in range(1, steps + 1):
                await self.set_volume(start + delta * (i / steps))
                await asyncio.sleep(step_delay)
            LOG.info("Volume for '%s' faded to %.0f%%", self.player, target * 100)
        except asyncio.CancelledError:
            LOG.debug("Fade for '%s' interrupted by a newer target", self.player)
            raise


class DuckingEngine:
    def __init__(self, cfg: Config) -> None:
        self.cfg = cfg
        self.volume_ctl = VolumeController(cfg.primary_player, cfg)

        self.artist: str = ""
        self.player_statuses: Dict[str, str] = {}

        self._false_since: Optional[float] = None
        self._steady_target: float = cfg.volume_full

        self.change_event = asyncio.Event()
        self.shutdown_event = asyncio.Event()

    def is_relevant_player(self, name: str) -> bool:
        lname = name.lower()
        if lname == self.cfg.primary_player.lower():
            return False
        if lname in self.cfg.blacklist:
            return False
        if self.cfg.transient_player != "*" and lname != self.cfg.transient_player.lower():
            return False
        return True

    def _recompute_transient_active(self) -> bool:
        return any(
            status.lower() == "playing" and self.is_relevant_player(name)
            for name, status in self.player_statuses.items()
        )

    def _is_paused_override(self) -> bool:
        return self.cfg.pause_lock_file.exists()

    def _update_hysteresis(self) -> bool:
        """Duck instantly, but restore only after the grace period of silence."""
        now = asyncio.get_running_loop().time()

        if self._recompute_transient_active():
            self._false_since = None
            return True

        if self._false_since is None:
            self._false_since = now
        return (now - self._false_since) < self.cfg.restore_grace_period

    async def _watch_artist(self) -> None:
        args = (f"--player={self.cfg.primary_player}", "--follow", "metadata", "--format", "{{artist}}")
        async for line in stream_playerctl(*args):
            new_artist = line.strip()
            if new_artist != self.artist:
                LOG.info("Primary player artist changed: %r -> %r", self.artist, new_artist)
                self.artist = new_artist
                self.change_event.set()

    async def _watch_players(self) -> None:
        args = ("--all-players", "--follow", "metadata", "--format", "{{playerName}}::{{status}}")
        async for line in stream_playerctl(*args):
            if "::" not in line:
                continue
            name, status = (part.strip() for part in line.split("::", 1))
            if not name:
                continue
            key = name.lower()
            if self.player_statuses.get(key) != status:
                self.player_statuses[key] = status
                if self.is_relevant_player(name):
                    LOG.debug("Player '%s' status -> %s", name, status)
                self.change_event.set()

    async def _resync_players(self) -> None:
        try:
            out = await run_playerctl("--all-players", "metadata", "--format", "{{playerName}}::{{status}}")
        except RuntimeError as exc:
            LOG.debug("Player resync failed: %s", exc)
            return
        if not out:
            self.player_statuses.clear()
            return

        seen: Set[str] = set()
        for line in out.splitlines():
            if "::" not in line:
                continue
            name, status = (part.strip() for part in line.split("::", 1))
            if not name:
                continue
            seen.add(name.lower())
            self.player_statuses[name.lower()] = status

        for stale in set(self.player_statuses) - seen:
            del self.player_statuses[stale]

    async def _resync_artist(self) -> None:
        try:
            out = await run_playerctl(f"--player={self.cfg.primary_player}", "metadata", "--format", "{{artist}}")
        except RuntimeError as exc:
            LOG.debug("Artist resync failed: %s", exc)
            return
        if out != self.artist:
            self.artist = out

    async def _apply_state(self) -> None:
        paused = self._is_paused_override()
        effective_transient = self._update_hysteresis()

        if paused:
            target = self.cfg.volume_full
        elif self.artist == "":
            target = self.cfg.volume_muted
        elif effective_transient:
            target = self.cfg.volume_ducked
        else:
            target = self.cfg.volume_full

        if abs(target - self._steady_target) > self.cfg.volume_epsilon:
            LOG.info(
                "State change -> target %.0f%% (artist=%r, transient_active=%s, paused=%s)",
                target * 100,
                self.artist,
                effective_transient,
                paused,
            )
            self._steady_target = target
            await self.volume_ctl.fade_to(target)
        elif self.volume_ctl.is_idle():
            actual = await self.volume_ctl.get_volume()
            if actual is not None and abs(actual - target) > self.cfg.volume_epsilon:
                LOG.info(
                    "Volume drift for '%s' (actual=%.0f%%, expected=%.0f%%); re-applying",
                    self.cfg.primary_player,
                    actual * 100,
                    target * 100,
                )
                await self.volume_ctl.set_volume(target)

    async def _periodic_loop(self) -> None:
        while not self.shutdown_event.is_set():
            try:
                await asyncio.wait_for(self.change_event.wait(), timeout=self.cfg.check_interval)
            except asyncio.TimeoutError:
                pass
            self.change_event.clear()

            await self._resync_players()
            await self._resync_artist()
            await self._apply_state()

    async def _restore_on_exit(self) -> None:
        LOG.info("Restoring '%s' volume to 100%% before exit", self.cfg.primary_player)
        await self.volume_ctl.set_volume(self.cfg.volume_full)

    def _install_signal_handlers(self) -> None:
        loop = asyncio.get_running_loop()
        for sig in (signal.SIGINT, signal.SIGTERM):
            loop.add_signal_handler(sig, self._handle_signal, sig)

    def _handle_signal(self, sig: signal.Signals) -> None:
        LOG.info("Received signal %s, shutting down", sig.name)
        self.shutdown_event.set()

    async def run(self) -> None:
        LOG.info(
            "Starting audio-manager (primary=%s, transient=%s, interval=%.1fs, "
            "fade=%.1fs/%d steps, grace=%.1fs, blacklist=%s)",
            self.cfg.primary_player,
            self.cfg.transient_player,
            self.cfg.check_interval,
            self.cfg.fade_duration,
            self.cfg.fade_steps,
            self.cfg.restore_grace_period,
            sorted(self.cfg.blacklist) or "(none)",
        )
        self._install_signal_handlers()

        tasks = [
            asyncio.create_task(self._watch_artist(), name="watch-artist"),
            asyncio.create_task(self._watch_players(), name="watch-players"),
            asyncio.create_task(self._periodic_loop(), name="periodic-loop"),
        ]

        try:
            await self.shutdown_event.wait()
        finally:
            for t in tasks:
                t.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
            await self._restore_on_exit()

        LOG.info("audio-manager stopped cleanly")


def parse_args(argv: Optional[list] = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        prog="audio-manager",
        description="Smart audio ducking daemon using playerctl and PipeWire.",
    )
    parser.add_argument(
        "--primary", default=Config.PRIMARY_PLAYER,
        help="MPRIS player name to duck; also matched against the PipeWire stream name "
             f"(default: {Config.PRIMARY_PLAYER})",
    )
    parser.add_argument(
        "--transient", default=Config.TRANSIENT_PLAYER,
        help=f"Player that triggers ducking, or '*' for any other (default: {Config.TRANSIENT_PLAYER})",
    )
    parser.add_argument(
        "--interval", type=float, default=Config.CHECK_INTERVAL,
        help=f"Self-healing check interval in seconds (default: {Config.CHECK_INTERVAL})",
    )
    parser.add_argument(
        "--fade-steps", type=int, default=Config.FADE_STEPS,
        help=f"Steps per fade (default: {Config.FADE_STEPS})",
    )
    parser.add_argument(
        "--fade-duration", type=float, default=Config.FADE_DURATION,
        help=f"Fade duration in seconds (default: {Config.FADE_DURATION})",
    )
    parser.add_argument(
        "--grace-period", type=float, default=Config.RESTORE_GRACE_PERIOD,
        help=f"Seconds of silence before restoring volume (default: {Config.RESTORE_GRACE_PERIOD})",
    )
    parser.add_argument(
        "--lock-file", default=str(Config.PAUSE_LOCK_FILE),
        help=f"While this file exists, ducking is disabled (default: {Config.PAUSE_LOCK_FILE})",
    )
    parser.add_argument(
        "--blacklist", default="",
        help="Comma-separated player names to always ignore",
    )
    parser.add_argument(
        "--blacklist-json", default=None,
        help="JSON file with a blacklist array, or {'blacklist': [...]}",
    )
    parser.add_argument("--debug", action="store_true", help="Enable debug logging")
    return parser.parse_args(argv)


def setup_logging(debug: bool) -> None:
    logging.basicConfig(
        stream=sys.stdout,
        level=logging.DEBUG if debug else logging.INFO,
        format="[%(levelname)s] %(name)s: %(message)s",
    )


def main() -> None:
    args = parse_args()
    setup_logging(args.debug)
    cfg = Config.from_args(args)
    engine = DuckingEngine(cfg)
    try:
        asyncio.run(engine.run())
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
