$ErrorActionPreference = 'SilentlyContinue'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$flags = [System.Collections.Generic.List[string]]::new()
$notes = [System.Collections.Generic.List[string]]::new()

$newMaxCycles = 10
$newMaxPoh    = 48

function Write-Section($Title) {
    Write-Host ""
    Write-Host ("=" * 72) -ForegroundColor Cyan
    Write-Host " $Title" -ForegroundColor Cyan
    Write-Host ("=" * 72) -ForegroundColor Cyan
}

function Write-KV($Key, $Value, $Color = 'White') {
    if ($null -eq $Value -or "$Value".Trim() -eq '') { $Value = 'N/A' }
    Write-Host ("  {0,-28}: " -f $Key) -NoNewline -ForegroundColor DarkGray
    Write-Host $Value -ForegroundColor $Color
}

function Format-Bytes($Bytes) {
    if (-not $Bytes) { return 'N/A' }
    $units = 'B', 'KB', 'MB', 'GB', 'TB'
    $i = 0
    $v = [double]$Bytes
    while ($v -ge 1024 -and $i -lt 4) { $v /= 1024; $i++ }
    '{0:N2} {1}' -f $v, $units[$i]
}

function Get-EdidString($Arr) {
    if ($Arr) { (-join ($Arr | Where-Object { $_ -ne 0 } | ForEach-Object { [char]$_ })).Trim() }
}

function Get-GpuDedicatedVram($Name) {
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11cf-bfc1-08002be10318}'
    Get-ChildItem $base | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath
        if ($p.DriverDesc -eq $Name -and $p.'HardwareInformation.qwMemorySize') {
            [uint64]$p.'HardwareInformation.qwMemorySize'
        }
    } | Select-Object -First 1
}

function Test-Spec($Name, $Expected, $Actual, $Pass) {
    $status = if ($null -eq $Pass) { 'UNKNOWN' } elseif ($Pass) { 'PASS' } else { 'FAIL' }
    $color = @{ PASS = 'Green'; FAIL = 'Red'; UNKNOWN = 'Yellow' }[$status]
    Write-Host ("  [{0,-7}] {1,-22} expected: {2,-26} actual: {3}" -f $status, $Name, $Expected, $Actual) -ForegroundColor $color
    if ($status -eq 'FAIL') { $flags.Add("Spec mismatch - $Name (expected $Expected, got $Actual).") }
    elseif ($status -eq 'UNKNOWN') { $notes.Add("Could not verify: $Name.") }
}

Write-Host "LAPTOP PRE-PURCHASE REPORT - Lenovo Legion 5 15IAX10 (83F0003CVN)  ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))" -ForegroundColor Green
if (-not $isAdmin) {
    Write-Host "Not running as Administrator: SSD wear/temperature, TPM and some counters may be unavailable." -ForegroundColor Yellow
}

Write-Section 'SYSTEM / LAPTOP'
$cs   = Get-CimInstance Win32_ComputerSystem
$csp  = Get-CimInstance Win32_ComputerSystemProduct
$bios = Get-CimInstance Win32_BIOS
$bb   = Get-CimInstance Win32_BaseBoard
$enc  = Get-CimInstance Win32_SystemEnclosure
$os   = Get-CimInstance Win32_OperatingSystem
$chassisMap = @{ 8 = 'Portable'; 9 = 'Laptop'; 10 = 'Notebook'; 11 = 'Handheld'; 14 = 'Sub Notebook'; 30 = 'Tablet'; 31 = 'Convertible'; 32 = 'Detachable'; 3 = 'Desktop'; 13 = 'All-in-One' }

Write-KV 'Manufacturer' $cs.Manufacturer
Write-KV 'Model' $cs.Model
Write-KV 'Product name' $csp.Name
Write-KV 'Version' $csp.Version
Write-KV 'SKU' $cs.SystemSKUNumber
Write-KV 'Serial number' $bios.SerialNumber
Write-KV 'UUID' $csp.UUID
Write-KV 'Chassis type' (($enc.ChassisTypes | ForEach-Object { if ($chassisMap.ContainsKey([int]$_)) { $chassisMap[[int]$_] } else { $_ } }) -join ', ')
Write-KV 'Motherboard' ("{0} {1}" -f $bb.Manufacturer, $bb.Product)
Write-KV 'BIOS' ("{0} (v{1})" -f $bios.Manufacturer, $bios.SMBIOSBIOSVersion)
Write-KV 'BIOS date' $bios.ReleaseDate
Write-KV 'OS' ("{0} build {1} ({2})" -f $os.Caption, $os.BuildNumber, $os.OSArchitecture)
Write-KV 'OS install date' $os.InstallDate
Write-KV 'Last boot' $os.LastBootUpTime

$secureBoot = try { Confirm-SecureBootUEFI -ErrorAction Stop } catch { $null }
$sbText = if ($null -eq $secureBoot) { 'Unsupported / Legacy BIOS / unknown' } elseif ($secureBoot) { 'Enabled' } else { 'Disabled' }
Write-KV 'Secure Boot' $sbText
$tpm = Get-Tpm
if ($tpm) { Write-KV 'TPM' ("Present={0}, Ready={1}" -f $tpm.TpmPresent, $tpm.TpmReady) } else { Write-KV 'TPM' 'Unknown (needs admin)' }

$lic = Get-CimInstance SoftwareLicensingProduct | Where-Object { $_.PartialProductKey -and $_.Name -like 'Windows*' } | Select-Object -First 1
$licText = if ($lic.LicenseStatus -eq 1) { 'Licensed / Activated' } else { 'NOT activated' }
Write-KV 'Windows activation' $licText
Write-KV 'OEM key in BIOS' $(if ((Get-CimInstance SoftwareLicensingService).OA3xOriginalProductKey) { 'Yes' } else { 'No' })
if ($lic.LicenseStatus -ne 1) { $flags.Add('Windows is not activated.') }

Write-Section 'CPU'
$cpuObj = Get-CimInstance Win32_Processor | Select-Object -First 1
$archMap = @{ 0 = 'x86'; 5 = 'ARM'; 9 = 'x64'; 12 = 'ARM64' }
foreach ($c in Get-CimInstance Win32_Processor) {
    Write-KV 'Name' $c.Name.Trim()
    Write-KV 'Manufacturer' $c.Manufacturer
    Write-KV 'Architecture' $archMap[[int]$c.Architecture]
    Write-KV 'Cores' $c.NumberOfCores
    Write-KV 'Threads (logical)' $c.NumberOfLogicalProcessors
    Write-KV 'Max clock (rated)' ('{0} MHz ({1:N2} GHz)' -f $c.MaxClockSpeed, ($c.MaxClockSpeed / 1000))
    Write-KV 'Current clock' ('{0} MHz' -f $c.CurrentClockSpeed)
    Write-KV 'L2 cache' ('{0:N0} KB' -f $c.L2CacheSize)
    Write-KV 'L3 cache' ('{0:N0} KB' -f $c.L3CacheSize)
    Write-KV 'Socket / package' $c.SocketDesignation
    Write-KV 'Virtualization (BIOS)' $c.VirtualizationFirmwareEnabled
    Write-KV 'Current load' ('{0}%' -f $c.LoadPercentage)
    Write-KV 'Processor ID' $c.ProcessorId
}

Write-Section 'RAM'
$memType = @{ 0 = 'Unknown'; 20 = 'DDR'; 21 = 'DDR2'; 24 = 'DDR3'; 26 = 'DDR4'; 27 = 'LPDDR'; 28 = 'LPDDR2'; 29 = 'LPDDR3'; 30 = 'LPDDR4'; 34 = 'DDR5'; 35 = 'LPDDR5' }
$formMap = @{ 0 = 'Unknown'; 8 = 'DIMM'; 12 = 'SODIMM'; 13 = 'SRIMM'; 11 = 'RIMM' }
$memArray = @(Get-CimInstance Win32_PhysicalMemoryArray)
$modules  = @(Get-CimInstance Win32_PhysicalMemory)
$totalSlots = ($memArray | Measure-Object MemoryDevices -Sum).Sum
$maxKB = ($memArray | ForEach-Object { if ($_.MaxCapacityEx) { $_.MaxCapacityEx } else { $_.MaxCapacity } } | Measure-Object -Sum).Sum
$totalBytes = ($modules | Measure-Object Capacity -Sum).Sum

Write-KV 'Total installed' (Format-Bytes $totalBytes)
Write-KV 'Usable by OS' (Format-Bytes ($cs.TotalPhysicalMemory))
Write-KV 'Max supported capacity' (Format-Bytes ($maxKB * 1KB))
Write-KV 'Slots total' $totalSlots
Write-KV 'Slots populated' $modules.Count
Write-KV 'Slots empty' ([math]::Max(0, $totalSlots - $modules.Count)) $(if (($totalSlots - $modules.Count) -gt 0) { 'Green' } else { 'Yellow' })
if ($modules.Count -ge 2 -and (($modules | Select-Object -Unique Capacity).Count -eq 1)) {
    Write-KV 'Channel mode (likely)' 'Dual-channel (identical modules)'
} elseif ($modules.Count -eq 1) {
    Write-KV 'Channel mode (likely)' 'Single-channel (or soldered, check spec)' 'Yellow'
}

foreach ($m in $modules | Sort-Object DeviceLocator) {
    Write-Host ""
    Write-Host ("  Slot: {0} / {1}" -f $m.DeviceLocator, $m.BankLabel) -ForegroundColor Yellow
    $t = $memType[[int]$m.SMBIOSMemoryType]
    if (-not $t) { $t = "Code $($m.SMBIOSMemoryType)" }
    Write-KV '  Capacity' (Format-Bytes $m.Capacity)
    Write-KV '  Type' $t
    Write-KV '  Form factor' $formMap[[int]$m.FormFactor]
    Write-KV '  Rated speed' ('{0} MT/s' -f $m.Speed)
    Write-KV '  Running speed' ('{0} MT/s' -f $m.ConfiguredClockSpeed)
    Write-KV '  Bus width' ('{0}-bit (total {1}-bit)' -f $m.DataWidth, $m.TotalWidth)
    Write-KV '  Voltage' ('{0} mV' -f $m.ConfiguredVoltage)
    Write-KV '  Manufacturer' $m.Manufacturer
    Write-KV '  Part number' $m.PartNumber.Trim()
    Write-KV '  Serial' $m.SerialNumber
}
$emptyCount = $totalSlots - $modules.Count
for ($i = 1; $i -le $emptyCount; $i++) {
    Write-Host ""
    Write-Host ("  Slot: (empty #{0})" -f $i) -ForegroundColor DarkGreen
}

Write-Section 'GPU'
$gpuList = @(Get-CimInstance Win32_VideoController)
$smiName = $null; $smiVramMiB = $null; $nvVram = $null
foreach ($g in $gpuList) {
    $kind = if ($g.Name -match 'Intel') { 'Integrated (Intel)' } elseif ($g.Name -match 'NVIDIA') { 'Dedicated (NVIDIA)' } elseif ($g.Name -match 'AMD|Radeon') { 'AMD (integrated or dedicated, check model)' } else { 'Other' }
    $vram = Get-GpuDedicatedVram $g.Name
    if (-not $vram) { $vram = $g.AdapterRAM }
    if ($g.Name -match 'NVIDIA') { $nvVram = $vram }
    Write-Host ""
    Write-Host ("  {0}" -f $g.Name) -ForegroundColor Yellow
    Write-KV '  Type' $kind
    Write-KV '  Dedicated VRAM' (Format-Bytes $vram)
    Write-KV '  Driver version' $g.DriverVersion
    Write-KV '  Driver date' $g.DriverDate
    Write-KV '  Status' $g.Status
    Write-KV '  Current resolution' ('{0}x{1} @ {2} Hz' -f $g.CurrentHorizontalResolution, $g.CurrentVerticalResolution, $g.CurrentRefreshRate)
    Write-KV '  PNP device ID' $g.PNPDeviceID
}
$smi = (Get-Command nvidia-smi).Source
if (-not $smi) { $smi = @("$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1 }
if ($smi) {
    Write-Host ""
    Write-Host "  NVIDIA details (nvidia-smi)" -ForegroundColor Yellow
    $q = 'name,memory.total,driver_version,temperature.gpu,power.limit,power.max_limit,clocks.max.graphics,clocks.max.memory,pcie.link.gen.max,pcie.link.width.max,vbios_version'
    $line = & $smi --query-gpu=$q --format=csv,noheader 2>$null | Select-Object -First 1
    if ($line) {
        $p = $line -split ',\s*'
        $smiName = $p[0]
        $smiVramMiB = [int]($p[1] -replace '\D', '')
        Write-KV '  Name' $p[0]
        Write-KV '  VRAM total' $p[1]
        Write-KV '  Driver' $p[2]
        Write-KV '  Temperature' ("{0} C" -f $p[3])
        Write-KV '  Power limit (cur/max)' ("{0} / {1}" -f $p[4], $p[5])
        Write-KV '  Max clocks (gfx/mem)' ("{0} / {1}" -f $p[6], $p[7])
        Write-KV '  PCIe max (gen/width)' ("Gen{0} x{1}" -f $p[8], $p[9])
        Write-KV '  VBIOS' $p[10]
    }
} else {
    Write-KV 'nvidia-smi' 'Not found (NVIDIA driver not installed or no NVIDIA GPU)'
}

Write-Section 'STORAGE'
$physical = @(Get-PhysicalDisk | Sort-Object { [int]$_.DeviceId })
$maxPoh = $null; $maxWear = $null
Write-KV 'Physical disks detected' $physical.Count
Write-KV 'By bus type' (($physical | Group-Object BusType | ForEach-Object { "{0} x{1}" -f $_.Name, $_.Count }) -join ', ')
foreach ($pd in $physical) {
    $rel  = $pd | Get-StorageReliabilityCounter
    $disk = Get-Disk -Number $pd.DeviceId
    Write-Host ""
    Write-Host ("  Disk {0}: {1}" -f $pd.DeviceId, $pd.FriendlyName) -ForegroundColor Yellow
    Write-KV '  Media type' $pd.MediaType
    Write-KV '  Bus / interface' $pd.BusType
    Write-KV '  Capacity' (Format-Bytes $pd.Size)
    Write-KV '  Health status' $pd.HealthStatus $(if ($pd.HealthStatus -eq 'Healthy') { 'Green' } else { 'Red' })
    Write-KV '  Operational status' ($pd.OperationalStatus -join ', ')
    Write-KV '  Firmware' $pd.FirmwareVersion
    Write-KV '  Serial' $pd.SerialNumber.Trim()
    Write-KV '  Partition style' $disk.PartitionStyle
    if ($pd.MediaType -eq 'HDD') { Write-KV '  Spindle speed' $pd.SpindleSpeed }
    if ($pd.HealthStatus -ne 'Healthy') { $flags.Add("Disk $($pd.DeviceId) health is $($pd.HealthStatus).") }
    if ($rel) {
        if ($null -ne $rel.Wear) {
            Write-KV '  SSD wear used' ('{0}%  (remaining life ~{1}%)' -f $rel.Wear, (100 - $rel.Wear)) $(if ($rel.Wear -ge 50) { 'Yellow' } else { 'Green' })
            if ($rel.Wear -ge 50) { $flags.Add("Disk $($pd.DeviceId) SSD wear is $($rel.Wear)%.") }
            if ($null -eq $maxWear -or $rel.Wear -gt $maxWear) { $maxWear = $rel.Wear }
        }
        if ($null -ne $rel.PowerOnHours -and ($null -eq $maxPoh -or $rel.PowerOnHours -gt $maxPoh)) { $maxPoh = $rel.PowerOnHours }
        Write-KV '  Power-on hours' $rel.PowerOnHours
        Write-KV '  Power cycles' $rel.StartStopCycleCount
        Write-KV '  Temperature' $(if ($null -ne $rel.Temperature) { "{0} C (max seen {1} C)" -f $rel.Temperature, $rel.TemperatureMax })
        Write-KV '  Read / write errors' ("{0} / {1}" -f $rel.ReadErrorsTotal, $rel.WriteErrorsTotal)
        if ($rel.ReadErrorsTotal -gt 0 -or $rel.WriteErrorsTotal -gt 0) { $flags.Add("Disk $($pd.DeviceId) reports read/write errors.") }
    } else {
        Write-KV '  Reliability counters' 'Unavailable (run as admin / not supported by drive)' 'Yellow'
    }
}
Write-Host ""
Write-Host "  Volumes" -ForegroundColor Yellow
Get-Volume | Where-Object DriveLetter | Sort-Object DriveLetter | ForEach-Object {
    Write-KV ("  {0}: {1}" -f $_.DriveLetter, $_.FileSystemLabel) ("{0} total, {1} free, {2}" -f (Format-Bytes $_.Size), (Format-Bytes $_.SizeRemaining), $_.FileSystem)
}
Write-Host "  Note: Windows cannot report empty M.2/SATA bays. Check the service manual or open the panel." -ForegroundColor DarkYellow

Write-Section 'DISPLAY / MONITORS'
$monIds    = @(Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID)
$monParams = @(Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorBasicDisplayParams)
$panelDiag = $null
foreach ($m in $monIds) {
    $p = $monParams | Where-Object InstanceName -eq $m.InstanceName
    $diag = if ($p.MaxHorizontalImageSize) { [math]::Round([math]::Sqrt([math]::Pow($p.MaxHorizontalImageSize, 2) + [math]::Pow($p.MaxVerticalImageSize, 2)) / 2.54, 1) }
    if ($null -eq $panelDiag -and $diag) { $panelDiag = $diag }
    Write-Host ""
    Write-Host ("  {0}" -f $m.InstanceName) -ForegroundColor Yellow
    Write-KV '  Name' (Get-EdidString $m.UserFriendlyName)
    Write-KV '  Manufacturer code' (Get-EdidString $m.ManufacturerName)
    Write-KV '  Product code' (Get-EdidString $m.ProductCodeID)
    Write-KV '  Serial' (Get-EdidString $m.SerialNumberID)
    Write-KV '  Manufactured' ("week {0} of {1}" -f $m.WeekOfManufacture, $m.YearOfManufacture)
    Write-KV '  Physical size' $(if ($diag) { "{0} inch ({1} x {2} cm)" -f $diag, $p.MaxHorizontalImageSize, $p.MaxVerticalImageSize })
}
Write-Host "  Note: panel type (IPS/OLED), brightness, color gamut and dead pixels must be checked by eye." -ForegroundColor DarkYellow

Write-Section 'BATTERY'
$bats    = @(Get-CimInstance Win32_Battery)
$static  = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData)
$full    = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity)
$cycles  = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryCycleCount)
$chem    = @{ 1 = 'Other'; 2 = 'Unknown'; 3 = 'Lead Acid'; 4 = 'NiCd'; 5 = 'NiMH'; 6 = 'Li-ion'; 7 = 'Zinc Air'; 8 = 'Li-poly' }
$batStat = @{ 1 = 'Discharging'; 2 = 'On AC'; 3 = 'Fully charged'; 4 = 'Low'; 5 = 'Critical'; 6 = 'Charging'; 7 = 'Charging (high)'; 8 = 'Charging (low)'; 9 = 'Charging (critical)'; 11 = 'Partially charged' }
$batHealth = $null
$cycleNow = ($cycles | Select-Object -First 1).CycleCount
if ($bats.Count -eq 0) {
    Write-KV 'Battery' 'No battery detected'
} else {
    for ($i = 0; $i -lt $bats.Count; $i++) {
        $b = $bats[$i]
        $design = $static[$i].DesignedCapacity
        $fc = $full[$i].FullChargedCapacity
        Write-KV 'Name' $b.Name
        Write-KV 'Manufacturer' $static[$i].ManufactureName
        Write-KV 'Chemistry' $chem[[int]$b.Chemistry]
        Write-KV 'Status' $batStat[[int]$b.BatteryStatus]
        Write-KV 'Charge level' ('{0}%' -f $b.EstimatedChargeRemaining)
        Write-KV 'Design capacity' $(if ($design) { "$design mWh" })
        Write-KV 'Full-charge capacity' $(if ($fc) { "$fc mWh" })
        if ($design -and $fc) {
            $health = [math]::Round(100 * $fc / $design, 1)
            if ($i -eq 0) { $batHealth = $health }
            Write-KV 'Battery health' ("$health%") $(if ($health -ge 85) { 'Green' } elseif ($health -ge 70) { 'Yellow' } else { 'Red' })
            if ($health -lt 80) { $flags.Add("Battery health is only $health%.") }
        }
        Write-KV 'Cycle count' $cycles[$i].CycleCount
    }
}

Write-Section 'NETWORK / BLUETOOTH'
Get-NetAdapter -Physical | ForEach-Object {
    Write-KV $_.Name ("{0} | {1} | {2} | MAC {3}" -f $_.InterfaceDescription, $_.Status, $_.LinkSpeed, $_.MacAddress)
}
$wlan = netsh wlan show drivers 2>$null
$radio = ($wlan | Select-String -Pattern 'Radio types supported\s*:\s*(.+)').Matches.Groups[1].Value
if ($radio) { Write-KV 'Wi-Fi radio types' $radio.Trim() }
$bt = Get-PnpDevice -Class Bluetooth -PresentOnly | Where-Object { $_.FriendlyName -notmatch 'Enumerator|RFCOMM|Service|Protocol|Transport|LE Generic|Device Information|Gatt|Generic Attribute|Generic Access|Audio|Avrcp|A2dp|Hands' }
$bt | ForEach-Object { Write-KV 'Bluetooth adapter' $_.FriendlyName }

Write-Section 'PERIPHERALS'
Get-PnpDevice -Class Camera, Image -PresentOnly | ForEach-Object { Write-KV 'Camera' $_.FriendlyName }
Get-PnpDevice -Class Biometric -PresentOnly | ForEach-Object { Write-KV 'Fingerprint / biometric' $_.FriendlyName }
Get-CimInstance Win32_SoundDevice | ForEach-Object { Write-KV 'Audio device' $_.Name }
Get-CimInstance Win32_PointingDevice | ForEach-Object { Write-KV 'Pointing device' $_.Name }
Get-CimInstance Win32_Keyboard | ForEach-Object { Write-KV 'Keyboard' $_.Name }
Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -match 'Thunderbolt|USB4' } | Select-Object -First 5 | ForEach-Object { Write-KV 'Thunderbolt / USB4' $_.FriendlyName }
$usbc = @(Get-PnpDevice -PresentOnly -Class USB | Where-Object { $_.FriendlyName -match 'xHCI|USB 3|USB 4|Host Controller' })
Write-KV 'USB host controllers' $usbc.Count

Write-Section 'MICROSOFT OFFICE'
$c2r = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration'
$officeApp = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' |
    Where-Object { $_.DisplayName -match '^Microsoft (365|Office)' } | Select-Object -First 1
$officeInstalled = [bool]($c2r.ProductReleaseIds -or $officeApp)
$officeLic = @(Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationId='0ff1ce15-a989-479d-af46-f275c6370663'" | Where-Object PartialProductKey)
Write-KV 'Installed' $(if ($officeInstalled) { 'Yes' } else { 'No' }) $(if ($officeInstalled) { 'Green' } else { 'Yellow' })
Write-KV 'Product' $(if ($c2r.ProductReleaseIds) { $c2r.ProductReleaseIds } else { $officeApp.DisplayName })
Write-KV 'Version' $(if ($c2r.VersionToReport) { $c2r.VersionToReport } else { $officeApp.DisplayVersion })
foreach ($ol in $officeLic) {
    Write-KV 'License' ("{0} - {1}" -f $ol.Name, $(if ($ol.LicenseStatus -eq 1) { 'Licensed' } else { 'Not activated' })) $(if ($ol.LicenseStatus -eq 1) { 'Green' } else { 'Yellow' })
}
if ($officeInstalled -and -not ($officeLic | Where-Object LicenseStatus -eq 1)) {
    $notes.Add('Office is installed but not activated. OEM Office is often activated only after signing in with a Microsoft account; ask the seller for the key card or proof.')
}

Write-Section 'DRIVER PROBLEMS / STABILITY'
$bad = @(Get-CimInstance Win32_PnPEntity | Where-Object { $_.ConfigManagerErrorCode -ne 0 })
Write-KV 'Devices with problems' $bad.Count $(if ($bad.Count -gt 0) { 'Yellow' } else { 'Green' })
$bad | ForEach-Object { Write-KV '  Problem device' ("{0} (error code {1})" -f $_.Name, $_.ConfigManagerErrorCode) 'Yellow' }
if ($bad.Count -gt 0) { $flags.Add("$($bad.Count) device(s) have driver problems.") }

$since = (Get-Date).AddDays(-90)
$kp   = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-Power'; Id = 41; StartTime = $since }).Count
$bsod = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-WER-SystemErrorReporting'; Id = 1001; StartTime = $since }).Count
$whea = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-WHEA-Logger'; StartTime = $since }).Count
Write-KV 'Unexpected shutdowns (90d)' $kp
Write-KV 'Bugchecks / BSOD (90d)' $bsod
Write-KV 'WHEA hardware errors (90d)' $whea
if ($bsod -gt 0) { $flags.Add("$bsod BSOD event(s) in the last 90 days.") }
if ($whea -gt 0) { $flags.Add("$whea WHEA hardware error event(s) in the last 90 days.") }
if ($secureBoot -eq $false) { $flags.Add('Secure Boot is disabled.') }

Write-Section 'SPEC MATCH - Legion 5 15IAX10 (83F0003CVN)'
$idText = "$($cs.Model) $($csp.Version) $($cs.SystemSKUNumber) $($bb.Product)"
Test-Spec 'Manufacturer' 'LENOVO' $cs.Manufacturer ($cs.Manufacturer -match 'LENOVO')
Test-Spec 'Model' '83F0 / 15IAX10' $cs.Model ($idText -match '83F0|15IAX10')
Test-Spec 'CPU model' 'Core Ultra 7 255HX' $cpuObj.Name.Trim() ($cpuObj.Name -match '255HX')
Test-Spec 'CPU cores / threads' '20 / 20' ('{0} / {1}' -f $cpuObj.NumberOfCores, $cpuObj.NumberOfLogicalProcessors) ($cpuObj.NumberOfCores -eq 20 -and $cpuObj.NumberOfLogicalProcessors -eq 20)
Test-Spec 'RAM total' '32 GB' (Format-Bytes $totalBytes) ($totalBytes -ge 32GB)
Test-Spec 'RAM type' 'DDR5' (($modules | ForEach-Object { $memType[[int]$_.SMBIOSMemoryType] } | Select-Object -Unique) -join ', ') ($modules.Count -gt 0 -and @($modules | Where-Object { $_.SMBIOSMemoryType -ne 34 }).Count -eq 0)
Test-Spec 'RAM dual-channel' '2 modules' ("{0} module(s)" -f $modules.Count) ($modules.Count -ge 2)
Test-Spec 'SSD' '>= 1 TB NVMe' (($physical | Where-Object BusType -eq 'NVMe' | ForEach-Object { Format-Bytes $_.Size }) -join ', ') (@($physical | Where-Object { $_.BusType -eq 'NVMe' -and $_.Size -ge 900GB }).Count -ge 1)
$gpuNames = ($gpuList | ForEach-Object { $_.Name }) -join ', '
Test-Spec 'GPU model' 'RTX 5060' $gpuNames ($gpuNames -match '5060' -or $smiName -match '5060')
$vramOk = if ($smiVramMiB) { $smiVramMiB -ge 7500 } elseif ($nvVram) { $nvVram -ge 7.5GB } else { $null }
Test-Spec 'GPU VRAM' '8 GB' $(if ($smiVramMiB) { "$smiVramMiB MiB" } else { Format-Bytes $nvVram }) $vramOk
$resH = ($gpuList | Measure-Object CurrentHorizontalResolution -Maximum).Maximum
$resV = ($gpuList | Measure-Object CurrentVerticalResolution -Maximum).Maximum
Test-Spec 'Resolution (WQXGA)' '2560 x 1600' ("{0} x {1}" -f $resH, $resV) ($resH -eq 2560 -and $resV -eq 1600)
Test-Spec 'Panel size' '~15.1 inch' $(if ($panelDiag) { "$panelDiag inch" }) $(if ($panelDiag) { $panelDiag -ge 14.8 -and $panelDiag -le 15.4 } else { $null })
Test-Spec 'Windows 11' 'build >= 22000' ("{0} build {1}" -f $os.Caption, $os.BuildNumber) ([int]$os.BuildNumber -ge 22000)
Test-Spec 'Windows activated' 'Activated' $licText ($lic.LicenseStatus -eq 1)
Test-Spec 'Office installed' 'Installed' $(if ($officeInstalled) { 'Installed' } else { 'Not found' }) $officeInstalled

Write-Section 'SIGNS OF PRIOR USE (for a new unit)'
Test-Spec 'Battery cycles' "<= $newMaxCycles" $cycleNow $(if ($null -ne $cycleNow) { $cycleNow -le $newMaxCycles } else { $null })
Test-Spec 'Battery health' '>= 95%' $(if ($batHealth) { "$batHealth%" }) $(if ($batHealth) { $batHealth -ge 95 } else { $null })
Test-Spec 'SSD power-on hours' "<= $newMaxPoh" $maxPoh $(if ($null -ne $maxPoh) { $maxPoh -le $newMaxPoh } else { $null })
Test-Spec 'SSD wear' '<= 1%' $(if ($null -ne $maxWear) { "$maxWear%" }) $(if ($null -ne $maxWear) { $maxWear -le 1 } else { $null })
Write-KV 'OS install date' $os.InstallDate
Write-KV 'BIOS date' $bios.ReleaseDate

$notes.Add("Check warranty by serial $($bios.SerialNumber) on Lenovo's support site (pcsupport.lenovo.com) and compare model and purchase date.")
$notes.Add('Check by eye: dead pixels, backlight bleed, keyboard, hinges, ports, fan noise under load, charger wattage and the Lenovo Vantage hybrid/GPU mode.')
$notes.Add('Disconnect external monitors before running, otherwise the resolution/size check may read the wrong screen.')

Write-Section 'QUICK FLAGS'
if ($flags.Count -eq 0) {
    Write-Host "  No obvious red flags detected." -ForegroundColor Green
} else {
    $flags | ForEach-Object { Write-Host "  [!] $_" -ForegroundColor Red }
}

Write-Section 'TO VERIFY MANUALLY'
$notes | ForEach-Object { Write-Host "  [?] $_" -ForegroundColor Yellow }
Write-Host ""
