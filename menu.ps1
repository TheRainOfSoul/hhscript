# =====================================================================
#  HH Script — универсальный лаунчер
#  Запуск:  irm win.hhtdom.ru | iex
# =====================================================================

# --- Ссылка, по которой запускается это меню (для перезапуска от админа).
$LauncherUrl = 'https://win.hhtdom.ru'
$GuiUrl      = 'https://raw.githubusercontent.com/TheRainOfSoul/hhscript/main/gui.ps1'

# --- Совместимость со старыми системами + кириллица ------------------
try { [Net.ServicePointManager]::SecurityProtocol = `
        [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { $null = $_ }
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { $null = $_ }

$HasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)
$Version   = '2026.07.11'                              # версия скрипта (в шапке меню)
$LogFile   = Join-Path $env:USERPROFILE 'HHToolbox.log' # лог действий (для истории/акта)

# =====================================================================
#  СПИСОК ПРОГРАММ для подменю установки.
#  Winget — id пакета (ставится одной командой). Url — запасная ссылка,
#  откроется в браузере, если winget недоступен или пакета нет.
# =====================================================================
$Programs = @(
    # --- Браузер / общее ---
    @{ Group = 'Браузер / общее'; Name = 'Google Chrome';        Winget = 'Google.Chrome';                   Url = 'https://www.google.com/chrome/' }
    @{ Name = '7-Zip';                Winget = '7zip.7zip';                       Url = 'https://www.7-zip.org/' }
    @{ Name = 'VLC media player';     Winget = 'VideoLAN.VLC';                    Url = 'https://www.videolan.org/vlc/' }
    @{ Name = 'K-Lite Codec Pack Mega'; Winget = 'CodecGuide.K-LiteCodecPack.Mega'; Url = 'https://codecguide.com/download_k-lite_codec_pack_mega.htm' }
    @{ Name = 'qBittorrent';          Winget = 'qBittorrent.qBittorrent';         Url = 'https://www.qbittorrent.org/download' }
    @{ Name = 'Notepad++';            Winget = 'Notepad++.Notepad++';             Url = 'https://notepad-plus-plus.org/downloads/' }
    # --- Удалёнка / доступ ---
    @{ Group = 'Удалёнка / доступ'; Name = 'HHDevice — постоянный доступ в HHDesk'; Download = 'https://agent.hhtdom.ru/device'; File = 'HHDevice.exe' }
    @{ Name = 'AnyDesk';              Winget = 'AnyDesk.AnyDesk';                  Url = 'https://anydesk.com/download' }
    @{ Name = 'TightVNC';             Winget = 'GlavSoft.TightVNC';               Url = 'https://www.tightvnc.com/download.php' }
    @{ Name = 'mRemoteNG';            Winget = 'mRemoteNG.mRemoteNG';             Url = 'https://mremoteng.org/download' }
    @{ Name = 'MobaXterm';            Winget = 'Mobatek.MobaXterm';               Url = 'https://mobaxterm.mobatek.net/download.html' }
    # --- Сеть / диагностика ---
    @{ Group = 'Сеть / диагностика'; Name = 'Advanced IP Scanner';  Winget = 'Famatech.AdvancedIPScanner';      Url = 'https://www.advanced-ip-scanner.com/' }
    @{ Name = 'Angry IP Scanner';     Winget = 'angryziber.AngryIPScanner';       Url = 'https://angryip.org/download/' }
    @{ Name = 'Nmap';                 Winget = 'Insecure.Nmap';                   Url = 'https://nmap.org/download.html' }
    @{ Name = 'Wireshark';            Winget = 'WiresharkFoundation.Wireshark';   Url = 'https://www.wireshark.org/download.html' }
    @{ Name = 'Winbox (MikroTik)';    Winget = 'Mikrotik.Winbox';                 Url = 'https://mikrotik.com/download' }
    @{ Name = 'PuTTY';                Winget = 'PuTTY.PuTTY';                     Url = 'https://www.putty.org/' }
    @{ Name = 'WinSCP';               Winget = 'WinSCP.WinSCP';                   Url = 'https://winscp.net/eng/download.php' }
    @{ Name = 'Speedtest CLI (Ookla)'; Winget = 'Ookla.Speedtest.CLI';            Url = 'https://www.speedtest.net/apps/cli' }
    # --- Система / диски / поиск ---
    @{ Group = 'Система / диски / поиск'; Name = 'Sysinternals Suite';   Winget = 'Microsoft.Sysinternals.Suite';    Url = 'https://learn.microsoft.com/sysinternals/downloads/sysinternals-suite' }
    @{ Name = 'HWiNFO (мониторинг)';  Winget = 'REALiX.HWiNFO';                   Url = 'https://www.hwinfo.com/download/' }
    @{ Name = 'CrystalDiskInfo';      Winget = 'CrystalDewWorld.CrystalDiskInfo'; Url = 'https://crystalmark.info/en/software/crystaldiskinfo/' }
    @{ Name = 'CrystalDiskMark';      Winget = 'CrystalDewWorld.CrystalDiskMark'; Url = 'https://crystalmark.info/en/software/crystaldiskmark/' }
    @{ Name = 'DiskGenius (разделы/восстановление)'; Winget = 'Eassos.DiskGenius'; Url = 'https://www.diskgenius.com/download.php' }
    @{ Name = 'TestDisk + PhotoRec (восстановление)'; Winget = 'CGSecurity.TestDisk'; Url = 'https://www.cgsecurity.org/wiki/TestDisk_Download' }
    @{ Name = 'WizTree (диск)';       Winget = 'AntibodySoftware.WizTree';        Url = 'https://diskanalyzer.com/download' }
    @{ Name = 'Everything (поиск)';   Winget = 'voidtools.Everything';            Url = 'https://www.voidtools.com/downloads/' }
    @{ Name = 'Glow (анализ системы)'; Download = 'https://files.dg-solutions.am/HHScript/Glow_v26.11.zip'; File = 'Glow_v26.11.zip' }
    # --- Стресс / бенчмарк ---
    @{ Group = 'Стресс / бенчмарк'; Name = 'OCCT (стресс-тест)';   Winget = 'OCBase.OCCT.Personal';            Url = 'https://www.ocbase.com/' }
    @{ Name = 'FurMark (стресс GPU)'; Winget = 'Geeks3D.FurMark.2';               Url = 'https://geeks3d.com/furmark/' }
    # --- Загрузочные USB ---
    @{ Group = 'Загрузочные USB'; Name = 'Rufus (загруз. USB)';  Winget = 'Rufus.Rufus';                     Url = 'https://rufus.ie/' }
    @{ Name = 'Ventoy (мультизагр.)'; Winget = 'Ventoy.Ventoy';                   Url = 'https://www.ventoy.net/' }
    # --- Безопасность ---
    @{ Group = 'Безопасность'; Name = 'Malwarebytes';         Winget = 'Malwarebytes.Malwarebytes';       Url = 'https://www.malwarebytes.com/' }
    @{ Name = 'KeePassXC (пароли)';   Winget = 'KeePassXCTeam.KeePassXC';         Url = 'https://keepassxc.org/download/' }
    @{ Name = 'MinerSearch (антимайнер)'; Download = 'https://github.com/BlendLog/MinerSearch/releases/download/v1.4.9.2/MinerSearch_v1.4.9.2.zip'; File = 'MinerSearch_v1.4.9.2.zip'; Url = 'https://github.com/BlendLog/MinerSearch/releases' }
    # --- Оболочка ---
    @{ Group = 'Оболочка'; Name = 'PowerShell 7';         Winget = 'Microsoft.PowerShell';            Url = 'https://github.com/PowerShell/PowerShell/releases' }
    @{ Name = 'Windows Terminal';     Winget = 'Microsoft.WindowsTerminal';       Url = 'https://github.com/microsoft/terminal/releases' }
    # --- CCTV (в winget нет — открывается официальная страница загрузки) ---
    @{ Group = 'CCTV'; Name = 'Dahua ConfigTool'; Download = 'https://files.dg-solutions.am/HHScript/General_ConfigTool_ChnEng_V5.001.0000006.2.R.20250922.exe'; File = 'General_ConfigTool_ChnEng_V5.001.0000006.2.R.20250922.exe' }
    @{ Name = 'Dahua ConfigTool (портативный)'; Download = 'https://files.dg-solutions.am/HHScript/ConfigTool.exe'; File = 'ConfigTool.exe' }
    @{ Name = 'Dahua SmartPSS Lite';  Download = 'https://files.dg-solutions.am/HHScript/General_SmartPSSLite_MultiLang_Win64-Install_IS_V1.006.0000000.1.R.260305.exe'; File = 'General_SmartPSSLite_MultiLang_Win64-Install_IS_V1.006.0000000.1.R.260305.exe' }
    @{ Name = 'SADP (Hikvision)';     Download = 'https://files.dg-solutions.am/HHScript/SADP.exe'; File = 'SADP.exe' }
    @{ Name = 'HiTools Delivery (Hikvision)'; Download = 'https://files.dg-solutions.am/HHScript/HiToolsDeliverySetup_EN.exe'; File = 'HiToolsDeliverySetup_EN.exe' }
    @{ Name = 'iVMS-4200 (Hikvision)'; Download = 'https://files.dg-solutions.am/HHScript/iVMS-4200V3.14.1.3_E.exe'; File = 'iVMS-4200V3.14.1.3_E.exe' }
    @{ Name = 'Genform'; Download = 'https://files.dg-solutions.am/HHScript/Genform.exe'; File = 'Genform.exe' }
    @{ Name = 'ControlConfig (2025.12.03)'; Download = 'https://files.dg-solutions.am/HHScript/ControlConfig2025.12.03.rar'; File = 'ControlConfig2025.12.03.rar' }
    # --- CCTV — прочие вендоры (winget / страница загрузки) ---
    @{ Group = 'CCTV — прочие вендоры'; Name = 'ONVIF Device Manager (универсальный)'; Download = 'https://downloads.sourceforge.net/project/onvifdm/odm-v2.2.250r.msi'; File = 'odm-v2.2.250r.msi'; Url = 'https://sourceforge.net/projects/onvifdm/' }
    @{ Name = 'Reolink Client';       Winget = 'Reolink.Reolink';                 Url = 'https://reolink.com/software-and-manual/' }
    @{ Name = 'Uniview EZStation';    Url = 'https://global.uniview.com/Support/Download_Center/Tools/Software/' }
    @{ Name = 'EZVIZ Studio';         Url = 'https://www.ezviz.com/download' }
    @{ Name = 'Amcrest Surveillance Pro'; Url = 'https://amcrest.com/surveillance-pro' }
    # --- Удалёнка (доп.) ---
    @{ Group = 'Удалёнка (доп.)'; Name = 'RustDesk';           Winget = 'RustDesk.RustDesk';               Url = 'https://rustdesk.com/' }
    @{ Name = 'TeamViewer';           Winget = 'TeamViewer.TeamViewer';           Url = 'https://www.teamviewer.com/download/' }
    @{ Name = 'Tailscale';            Winget = 'Tailscale.Tailscale';             Url = 'https://tailscale.com/download/windows' }
    @{ Name = 'WireGuard (клиент)';   Winget = 'WireGuard.WireGuard';             Url = 'https://www.wireguard.com/install/' }
    @{ Name = 'UltraVNC';             Winget = 'uvncbvba.UltraVNC';               Url = 'https://uvnc.com/downloads/ultravnc.html' }
    # --- Сеть — доп. инструменты ---
    @{ Group = 'Сеть — доп.'; Name = 'NetSetMan (профили IP)'; Winget = 'NetSetMan.NetSetMan';             Url = 'https://www.netsetman.com/en/download' }
    @{ Name = 'Fing Desktop';         Winget = 'Fing.Fing';                       Url = 'https://www.fing.com/products/fing-desktop' }
    @{ Name = 'Npcap (для сниферов)'; Url = 'https://npcap.com/#download' }
    @{ Name = 'WinMTR';               Winget = 'leeter.WinMTR';                   Url = 'https://github.com/White-Tiger/WinMTR/releases' }
    # --- Утилиты (доп.) ---
    @{ Group = 'Утилиты (доп.)'; Name = 'ShareX (скриншоты)';  Winget = 'ShareX.ShareX';                   Url = 'https://getsharex.com/' }
    @{ Name = 'PowerToys';            Winget = 'Microsoft.PowerToys';             Url = 'https://github.com/microsoft/PowerToys/releases' }
    @{ Name = 'FileZilla';            Winget = 'TimKosse.FileZilla.Client';       Url = 'https://filezilla-project.org/download.php' }
    @{ Name = 'WinDirStat (диск)';    Winget = 'WinDirStat.WinDirStat';           Url = 'https://windirstat.net/' }
    @{ Name = 'WinMerge (сравнение)'; Winget = 'WinMerge.WinMerge';               Url = 'https://winmerge.org/downloads/' }
    @{ Name = 'Bitwarden (пароли)';   Winget = 'Bitwarden.Bitwarden';             Url = 'https://bitwarden.com/download/' }
    # --- Офис / документы (авто-загрузка с Я.Диска) ---
    @{ Group = 'Офис / документы'; Name = 'ABBYY FineReader PDF 16'; Download = 'https://files.dg-solutions.am/HHScript/ABBYY.FineReader.PDF.16.v16.0.14.7295-full.exe' }
    @{ Name = 'Adobe Acrobat Pro DC 2022'; Download = 'https://files.dg-solutions.am/HHScript/Adobe.Acrobat.Pro.DC.2022.x64.Multilingual.iso' }
    @{ Name = 'Adobe InDesign 2022';       Download = 'https://files.dg-solutions.am/HHScript/Adobe.InDesign.2022.u1.Multilingual.iso' }
    @{ Name = 'WinRAR 5.50 (RU)';          Download = 'https://files.dg-solutions.am/HHScript/WinRAR%205.50%20x64%20RU.exe' }
    # --- Раскладки клавиатуры (MSKLC, фонетические, из репозитория) ---
    @{ Group = 'Раскладки клавиатуры'; Name = 'Русская фонетическая раскладка';  Layout = 'https://raw.githubusercontent.com/TheRainOfSoul/hhscript/main/layouts/RussianPhonetic.zip' }
    @{ Name = 'Армянская фонетическая раскладка'; Layout = 'https://raw.githubusercontent.com/TheRainOfSoul/hhscript/main/layouts/ArmenianPhonetic.zip' }
)

# =====================================================================
#  Библиотеки и среды выполнения (runtime). WingetList — набор пакетов
#  одним пунктом; Action='netfx3' — включение .NET 3.5 через DISM.
# =====================================================================
$Runtimes = @(
    @{ Name = 'Visual C++ Redist (2005-2022, x86+x64)'; WingetList = @(
            'Microsoft.VCRedist.2015+.x64', 'Microsoft.VCRedist.2015+.x86',
            'Microsoft.VCRedist.2013.x64', 'Microsoft.VCRedist.2013.x86',
            'Microsoft.VCRedist.2012.x64', 'Microsoft.VCRedist.2012.x86',
            'Microsoft.VCRedist.2010.x64', 'Microsoft.VCRedist.2010.x86',
            'Microsoft.VCRedist.2008.x64', 'Microsoft.VCRedist.2008.x86',
            'Microsoft.VCRedist.2005.x64', 'Microsoft.VCRedist.2005.x86') }
    @{ Name = '.NET Desktop Runtime 8 (LTS)';  Winget = 'Microsoft.DotNet.DesktopRuntime.8' }
    @{ Name = '.NET Desktop Runtime 6 (LTS)';  Winget = 'Microsoft.DotNet.DesktopRuntime.6' }
    @{ Name = '.NET Framework 3.5 (DISM)';     Action = 'netfx3' }
    @{ Name = 'DirectX End-User Runtime';      Winget = 'Microsoft.DirectX' }
    @{ Name = 'Edge WebView2 Runtime';         Winget = 'Microsoft.EdgeWebView2Runtime' }
    @{ Name = 'Windows App Runtime (WinUI 3)'; Winget = 'Microsoft.WindowsAppRuntime.1.5' }
    @{ Name = 'Java Temurin JRE 8';            Winget = 'EclipseAdoptium.Temurin.8.JRE' }
    @{ Name = 'Java Temurin JRE 17 (LTS)';     Winget = 'EclipseAdoptium.Temurin.17.JRE' }
)

# =====================================================================
#  Вспомогательные функции
# =====================================================================
# raw.githubusercontent -> cdn.jsdelivr.net (зеркало на другом CDN), иначе $null.
function ConvertTo-JsDelivr {
    param([string]$Url)
    if ($Url -match '^https?://raw\.githubusercontent\.com/([^/]+)/([^/]+)/([^/]+)/(.+)$') {
        return "https://cdn.jsdelivr.net/gh/$($Matches[1])/$($Matches[2])@$($Matches[3])/$($Matches[4])"
    }
    return $null
}

# Текст удалённого скрипта: сперва raw, при сбое (503/таймаут) — зеркало jsDelivr.
# BOM (U+FEFF) срезаем, иначе iex падает на первом токене.
function Get-RemoteText {
    param([string]$Url)
    $urls = @($Url); $alt = ConvertTo-JsDelivr $Url; if ($alt) { $urls += $alt }
    $lastErr = $null
    foreach ($u in $urls) {
        try { return ([string](Invoke-RestMethod -Uri $u -ErrorAction Stop)).TrimStart([char]0xFEFF) }
        catch { $lastErr = $_ }
    }
    throw $lastErr
}

function Test-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole(
        [Security.Principal.WindowsBuiltinRole]::Administrator)
}

function Invoke-AdminRestart {
    Write-Host "`n  Перезапуск от имени администратора..." -ForegroundColor Yellow
    Start-Process powershell -Verb RunAs -ArgumentList @(
        '-NoProfile','-ExecutionPolicy','Bypass','-Command',"irm $LauncherUrl | iex")
    exit
}

# Скачать и выполнить удалённый скрипт в памяти (irm | iex)
function Invoke-Remote {
    param([string]$Url)
    try {
        Write-Host "`n  Загрузка: $Url`n" -ForegroundColor DarkGray
        # Get-RemoteText: чистит BOM (иначе iex падает на первом токене) и при сбое
        # raw переключается на зеркало jsDelivr. Чужие URL (не raw) идут как есть.
        Invoke-Expression (Get-RemoteText $Url)
    } catch {
        Write-Host "`n  Ошибка: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# MAS (get.activated.win) в unattended-режиме: флаги отдаём самому скрипту, как
# в официальной документации — &([ScriptBlock]::Create((irm ...))) /HWID /Ohook.
# /HWID = Windows (цифровая лицензия навсегда), /Ohook = Office (навсегда).
function Invoke-MAS {
    param([string[]]$Flags)
    try {
        Write-Host "`n  Загрузка MAS (get.activated.win)..." -ForegroundColor DarkGray
        Write-Host "  Режим: $($Flags -join ' ')  (нужны права администратора)`n" -ForegroundColor DarkGray
        $text = Get-RemoteText 'https://get.activated.win'
        if (-not $text) { Write-Host '  Не удалось загрузить MAS.' -ForegroundColor Red; return }
        & ([ScriptBlock]::Create($text)) @Flags
    } catch {
        Write-Host "`n  Ошибка MAS: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Сброс ID AnyDesk (порт renew_anydesk_id.bat): чистит service/system-конфиги, в
# которых зашит ID, сохраняя user.conf (алиас/настройки). AnyDesk при старте
# генерит новый ID. Добавлена остановка службы — иначе конфиги заняты и не чистятся.
function Reset-AnyDeskId {
    $pd = Join-Path $env:ProgramData 'AnyDesk'
    $ad = Join-Path $env:APPDATA   'AnyDesk'
    $cands = @()
    if (${env:ProgramFiles(x86)}) { $cands += (Join-Path ${env:ProgramFiles(x86)} 'AnyDesk\AnyDesk.exe') }
    if ($env:ProgramFiles)        { $cands += (Join-Path $env:ProgramFiles 'AnyDesk\AnyDesk.exe') }
    $cands += (Join-Path $ad 'AnyDesk.exe')
    $exe = $cands | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $exe) {
        $cmd = Get-Command AnyDesk.exe -ErrorAction SilentlyContinue
        if ($cmd) { $exe = $cmd.Source }
    }
    if (-not $exe) { Write-Host "`n   AnyDesk.exe не найден — установи AnyDesk сначала." -ForegroundColor Yellow; return }

    Write-Host "`n   Сброс ID AnyDesk..." -ForegroundColor Cyan
    # 1) стоп службы и процессов (иначе конфиги заняты)
    Get-Service -Name AnyDesk -ErrorAction SilentlyContinue | Stop-Service -Force -ErrorAction SilentlyContinue
    Stop-Process -Name AnyDesk -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800

    # 2) бэкап user.conf (его сохраняем)
    $backup = Join-Path $pd 'backup'
    try { New-Item -ItemType Directory -Force -Path $backup | Out-Null } catch { $null = $_ }
    $userConf = Join-Path $ad 'user.conf'
    if (Test-Path $userConf) { Copy-Item $userConf (Join-Path $backup 'user.conf') -Force -ErrorAction SilentlyContinue }

    # 3) удалить конфиги с ID в ProgramData и AppData (-File не трогает папку backup)
    foreach ($dir in @($pd, $ad)) {
        if (Test-Path $dir) {
            Get-ChildItem -Path $dir -File -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
        }
    }

    # 4) старт -> дать сгенерить новый ID -> стоп
    Write-Host "   Запускаю AnyDesk для генерации нового ID..." -ForegroundColor DarkGray
    Start-Process $exe
    Start-Sleep -Seconds 5
    Stop-Process -Name AnyDesk -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500

    # 5) вернуть user.conf и снова запустить
    $bUser = Join-Path $backup 'user.conf'
    if (Test-Path $bUser) {
        try { New-Item -ItemType Directory -Force -Path $ad | Out-Null } catch { $null = $_ }
        Copy-Item $bUser $userConf -Force -ErrorAction SilentlyContinue
    }
    Start-Process $exe
    Write-Host "   Готово. Новый ID появится в окне AnyDesk (настройки сохранены)." -ForegroundColor Green
}

# --- Автоустановка winget (App Installer), если его нет --------------
# На чистой/LTSC Windows winget часто отсутствует и установки молча падают.
# Confirm-Winget вызывается перед winget-операциями: один раз за сеанс пытается
# поставить App Installer и обновляет $HasWinget. На системах без Appx-подсистемы
# (Server Core, часть LTSC) честно вернёт $false — вызвавший код уйдёт на Url/сайт.
$script:WingetTried = $false
function Install-Winget {
    if (Get-Command winget -ErrorAction SilentlyContinue) { return $true }

    # Архитектура ОС (для пакетов зависимостей). Именно ОС, а не процесса:
    # 32-битный PowerShell на x64 всё равно должен ставить x64-зависимости.
    $arch = if ($env:PROCESSOR_ARCHITECTURE -match 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -match 'ARM64') { 'arm64' }
    elseif ([Environment]::Is64BitOperatingSystem) { 'x64' } else { 'x86' }

    # 1) App Installer есть в системе, но не зарегистрирован для пользователя.
    try {
        $pkg = Get-AppxPackage -Name Microsoft.DesktopAppInstaller -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($pkg -and $pkg.InstallLocation) {
            Add-AppxPackage -DisableDevelopmentMode -Register (Join-Path $pkg.InstallLocation 'AppXManifest.xml') -ErrorAction Stop
            if (Get-Command winget -ErrorAction SilentlyContinue) { return $true }
        }
    } catch { Write-Host "   (перерегистрация App Installer не помогла: $($_.Exception.Message))" -ForegroundColor DarkGray }

    # 2) Скачать App Installer с зависимостями и поставить. Ошибки НЕ глушим —
    #    иначе на объекте не понять, почему не встал.
    $tmp = Join-Path $env:TEMP 'hh-winget'
    try { New-Item -ItemType Directory -Force -Path $tmp | Out-Null } catch { $null = $_ }
    $wc  = New-Object System.Net.WebClient
    $get = {
        param($url, $file)
        $dst = Join-Path $tmp $file
        $wc.DownloadFile($url, $dst)
        return $dst
    }.GetNewClosure()

    # Зависимости: VCLibs (обязателен) + UI.Xaml 2.8 (нужен новым сборкам).
    $deps = @(
        @{ Url = "https://aka.ms/Microsoft.VCLibs.$arch.14.00.Desktop.appx"; File = 'vclibs.appx' }
        @{ Url = "https://github.com/microsoft/microsoft-ui-xaml/releases/download/v2.8.6/Microsoft.UI.Xaml.2.8.$arch.appx"; File = 'xaml.appx' }
    )
    foreach ($d in $deps) {
        try { Add-AppxPackage -Path (& $get $d.Url $d.File) -ErrorAction Stop }
        catch { Write-Host "   Зависимость $($d.File): $($_.Exception.Message)" -ForegroundColor DarkGray }
    }

    # Сам App Installer (msixbundle с официального редиректа aka.ms/getwinget).
    $bundle = $null
    try { $bundle = & $get 'https://aka.ms/getwinget' 'winget.msixbundle' }
    catch { Write-Host "   Не удалось скачать App Installer: $($_.Exception.Message)" -ForegroundColor Red; return $false }
    try {
        Add-AppxPackage -Path $bundle -ErrorAction Stop
    } catch {
        Write-Host "   Установка для пользователя не удалась: $($_.Exception.Message)" -ForegroundColor Yellow
        # Fallback: провизионинг для всех пользователей (нужен админ; надёжнее в elevated).
        if (Test-Admin) {
            try {
                Write-Host "   Пробую установить для всех (провизионинг, DISM)..." -ForegroundColor DarkGray
                Add-AppxProvisionedPackage -Online -PackagePath $bundle -SkipLicense -ErrorAction Stop | Out-Null
            } catch { Write-Host "   Провизионинг не удался: $($_.Exception.Message)" -ForegroundColor Red }
        }
    }

    # winget.exe появляется alias-ом в WindowsApps — добавим в PATH текущего сеанса,
    # чтобы Get-Command нашёл его без перезапуска PowerShell.
    $wa = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps'
    if (($env:Path -split ';') -notcontains $wa) { $env:Path = "$env:Path;$wa" }
    return [bool](Get-Command winget -ErrorAction SilentlyContinue)
}

# Гарантировать winget перед winget-операцией. Возвращает $true, если доступен.
function Confirm-Winget {
    if (Get-Command winget -ErrorAction SilentlyContinue) { $script:HasWinget = $true; return $true }
    if ($script:WingetTried) { return $false }   # уже пробовали в этом сеансе — не долбим
    $script:WingetTried = $true
    Write-Host "`n   winget не найден — пробую установить App Installer..." -ForegroundColor Yellow
    $ok = Install-Winget
    $script:HasWinget = $ok
    if ($ok) { Write-Host "   winget установлен." -ForegroundColor Green }
    else { Write-Host "   Не удалось поставить winget. Где возможно — установлю через сайт." -ForegroundColor Yellow }
    return $ok
}

# Уже установлен ли пакет winget (по id). $true — стоит (тогда пропускаем установку).
function Test-WingetInstalled {
    param([string]$Id)
    try {
        winget list --id $Id -e --accept-source-agreements *> $null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}

# Скачать файл по прямой ссылке (с учётом редиректов) в Downloads и запустить.
# UA не браузерный: SourceForge и часть хостов отдают браузеру HTML-заглушку, а
# curl/wget-подобному клиенту — сам файл. Имя из $Name либо из ответа сервера.
function Get-DirectFile {
    param([string]$Url, [string]$Name)
    try {
        $fname = $Name
        if (-not $fname) {
            try {
                $req = [System.Net.HttpWebRequest]::Create($Url)
                $req.AllowAutoRedirect = $true; $req.UserAgent = 'HHToolbox/1.0'; $req.Timeout = 30000
                $resp = $req.GetResponse()
                $cd = [string]$resp.Headers['Content-Disposition']
                if ($cd -match 'filename\*?=(?:UTF-8'''')?"?([^";]+)"?') { $fname = [uri]::UnescapeDataString($Matches[1]) }
                if (-not $fname) { $fname = [IO.Path]::GetFileName(([uri]$resp.ResponseUri.AbsoluteUri).AbsolutePath) }
                $resp.Close()
            } catch { $null = $_ }
        }
        if (-not $fname -or $fname -notmatch '\.\w{2,5}$') { $fname = 'hh-download.exe' }
        $out = Join-Path ([Environment]::GetFolderPath('UserProfile')) "Downloads\$fname"
        Write-Host "   Скачивание '$fname' (несколько секунд)..." -ForegroundColor DarkGray
        $wc = New-Object System.Net.WebClient
        $wc.Headers.Add('User-Agent', 'HHToolbox/1.0')
        try { $wc.DownloadFile($Url, $out) } finally { $wc.Dispose() }
        Write-Host "   Сохранено: $out — запускаю." -ForegroundColor Green
        Start-Process $out
        return $true
    } catch {
        Write-Host "   Ошибка прямой загрузки: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# Ярлыки приложений (меню Пуск + рабочий стол, для всех и для текущего юзера).
# Снимок до установки + снимок после = появившийся ярлык, который и запускаем.
function Get-AppShortcuts {
    $dirs = @(
        [Environment]::GetFolderPath('CommonStartMenu'),
        [Environment]::GetFolderPath('StartMenu'),
        [Environment]::GetFolderPath('CommonDesktopDirectory'),
        [Environment]::GetFolderPath('Desktop')
    ) | Where-Object { $_ -and (Test-Path $_) }
    if (-not $dirs) { return @() }
    @(Get-ChildItem -Path $dirs -Recurse -Filter *.lnk -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty FullName)
}

# Запустить только что установленное приложение: ярлык, которого не было в $Before.
# Служебные ярлыки (деинсталл/сайт/справка) отсеиваем, из остатка берём лучший по имени.
function Start-NewApp {
    param([string[]]$Before, [string]$Name)
    $new = @((Get-AppShortcuts) | Where-Object { $_ -notin $Before })
    if (-not $new.Count) { return }
    $junk = 'uninstall|deinstall|удал|website|home ?page|сайт|readme|documentation|docs|help|справк|manual|changelog|release'
    $cand = @($new | Where-Object { [IO.Path]::GetFileNameWithoutExtension($_) -notmatch $junk })
    if (-not $cand.Count) { $cand = $new }
    $best = $null
    foreach ($w in ($Name -split '[\s/()]+' | Where-Object { $_.Length -ge 3 })) {
        $best = $cand | Where-Object { [IO.Path]::GetFileNameWithoutExtension($_) -like "*$w*" } | Select-Object -First 1
        if ($best) { break }
    }
    if (-not $best) { $best = $cand[0] }
    try {
        Write-Host "   Запускаю '$([IO.Path]::GetFileNameWithoutExtension($best))'..." -ForegroundColor Green
        Start-Process $best
    } catch { Write-Host "   Не удалось запустить: $($_.Exception.Message)" -ForegroundColor Yellow }
}

# Установить один пункт: winget (Winget или WingetList), сайт (Url) или DISM
# (Action='netfx3'). Возвращает $true при успехе, $false при проблеме — для сводки.
function Install-Item {
    param($p)
    if ($p.Action -eq 'netfx3') {
        Write-Host "`n   .NET Framework 3.5 (DISM, тянет из Windows Update)..." -ForegroundColor Green
        DISM /Online /Enable-Feature /FeatureName:NetFx3 /All /NoRestart | Out-Null
        return ($LASTEXITCODE -eq 0)
    }
    if ($p.Yadisk) {
        Write-Host "`n   '$($p.Name)' — загрузка с Яндекс.Диска..." -ForegroundColor Green
        return (Get-YadiskFile -PublicUrl $p.Yadisk -Name $p.File)
    }
    if ($p.Download) {
        Write-Host "`n   '$($p.Name)' — прямая загрузка..." -ForegroundColor Green
        if (Get-DirectFile -Url $p.Download -Name $p.File) { return $true }
        if ($p.Url) { Write-Host "   Прямая ссылка не сработала — открываю страницу." -ForegroundColor Yellow; Start-Process $p.Url; return $true }
        return $false
    }
    if ($p.Layout) { return (Install-KbLayout -ZipUrl $p.Layout -Name $p.Name) }
    $ids = if ($p.WingetList) { $p.WingetList } elseif ($p.Winget) { @($p.Winget) } else { @() }
    if ($ids.Count -and (Confirm-Winget)) {
        $ok = $true
        $before = Get-AppShortcuts
        Write-Host "`n   Установка '$($p.Name)'..." -ForegroundColor Green
        foreach ($id in $ids) {
            if (Test-WingetInstalled $id) {
                Write-Host "    уже установлено: $id — пропускаю" -ForegroundColor DarkGray
                continue
            }
            Write-Host "    winget: $id" -ForegroundColor DarkGray
            winget install --id $id -e --source winget --accept-package-agreements --accept-source-agreements
            if ($LASTEXITCODE -ne 0) { $ok = $false }
        }
        # после установки открыть появившееся приложение (ярлык, которого не было)
        if ($ok) { Start-NewApp -Before $before -Name $p.Name; return $true }
        # winget не смог — если есть страница загрузки, открываем её (а не тихий провал)
        if ($p.Url) {
            Write-Host "   winget не справился — открываю страницу загрузки '$($p.Name)'." -ForegroundColor Yellow
            Start-Process $p.Url
            return $true
        }
        return $false
    }
    if ($p.Url) {
        Write-Host "`n   Открываю страницу загрузки '$($p.Name)' в браузере..." -ForegroundColor Yellow
        Start-Process $p.Url
        return $true
    }
    Write-Host "`n   Нет данных для установки '$($p.Name)'." -ForegroundColor Red
    return $false
}

# Установить MSKLC-раскладку клавиатуры: скачать zip из репозитория, распаковать,
# запустить setup.exe (ставит тихо, нужен админ). Возвращает $true/$false.
function Install-KbLayout {
    param([string]$ZipUrl, [string]$Name)
    Write-Host "`n   Установка раскладки '$Name'..." -ForegroundColor Green
    $tmp = Join-Path $env:TEMP 'hh-kb'
    try {
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
        New-Item -ItemType Directory -Force -Path $tmp | Out-Null
        $zip = Join-Path $env:TEMP 'hh-kb.zip'
        $wc = New-Object System.Net.WebClient
        $urls = @($ZipUrl); $altZip = ConvertTo-JsDelivr $ZipUrl; if ($altZip) { $urls += $altZip }
        try {
            $ok = $false
            foreach ($u in $urls) { try { $wc.DownloadFile($u, $zip); $ok = $true; break } catch { $null = $_ } }
            if (-not $ok) { throw 'не удалось скачать (raw и jsDelivr недоступны)' }
        } finally { $wc.Dispose() }
        Expand-Archive -Path $zip -DestinationPath $tmp -Force
        Remove-Item $zip -Force -ErrorAction SilentlyContinue
    } catch { Write-Host "   Ошибка загрузки раскладки: $($_.Exception.Message)" -ForegroundColor Red; return $false }
    $setup = Get-ChildItem $tmp -Recurse -Filter 'setup.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $setup) { Write-Host "   setup.exe не найден в архиве." -ForegroundColor Yellow; return $false }
    try {
        $proc = Start-Process $setup.FullName -Verb RunAs -Wait -PassThru
        if ($proc.ExitCode -eq 0) {
            Write-Host "   Раскладка установлена. Добавь её в Параметры → Время и язык, если не появилась." -ForegroundColor Green
            return $true
        }
        Write-Host "   setup.exe завершился с кодом $($proc.ExitCode)." -ForegroundColor Yellow; return $false
    } catch { Write-Host "   Не удалось запустить setup.exe: $($_.Exception.Message)" -ForegroundColor Red; return $false }
}

# Скачать и запустить файл по публичной ссылке Яндекс.Диска. Свежая прямая
# ссылка берётся через публичный API (не протухает, авторизация не нужна).
function Get-YadiskFile {
    param([string]$PublicUrl, [string]$Name)
    try {
        $enc = [uri]::EscapeDataString($PublicUrl)
        if (-not $Name) { $Name = (Invoke-RestMethod -Uri "https://cloud-api.yandex.net/v1/disk/public/resources?public_key=$enc").name }
        $href = (Invoke-RestMethod -Uri "https://cloud-api.yandex.net/v1/disk/public/resources/download?public_key=$enc").href
        $out  = Join-Path ([Environment]::GetFolderPath('UserProfile')) "Downloads\$Name"
        Write-Host "   Скачивание '$Name' (несколько секунд)..." -ForegroundColor DarkGray
        # WebClient, а не Invoke-WebRequest: у IWR в PS 5.1 прогресс-бар тормозит
        # скачивание в разы. WebClient качает на полной скорости.
        $wc = New-Object System.Net.WebClient
        try { $wc.DownloadFile($href, $out) } finally { $wc.Dispose() }
        Write-Host "   Сохранено: $out — запускаю." -ForegroundColor Green
        Start-Process $out
        return $true
    } catch {
        Write-Host "   Ошибка загрузки с Яндекс.Диска: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# Лог действий в файл (для истории/акта на объекте).
function Write-Log {
    param([string]$Message)
    try { ("{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message) |
        Out-File -FilePath $LogFile -Append -Encoding utf8 -ErrorAction SilentlyContinue } catch { $null = $_ }
}

# Точка восстановления перед разрушающими действиями. Нужен админ;
# система сама троттлит создание (обычно раз в ~24 ч) — это нормально.
function Add-RestorePoint {
    param([string]$Description = 'HH Toolbox')
    if (-not (Test-Admin)) { return }
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description $Description -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
        Write-Host "   Точка восстановления создана." -ForegroundColor DarkGray
    } catch {
        Write-Host "   Точку восстановления создать не удалось (пропуск)." -ForegroundColor DarkYellow
    }
}

function Wait-Continue {
    Write-Host "`n  Нажми Enter для продолжения..." -ForegroundColor DarkGray
    [void](Read-Host)
}

function Write-Box {
    param([string]$Text, [string]$Color = 'Cyan')
    $inner = 44
    $pad   = $inner - $Text.Length
    $left  = [int]([math]::Floor($pad / 2))
    $line  = (' ' * $left) + $Text
    $line  = $line.PadRight($inner)
    Clear-Host
    Write-Host ""
    Write-Host ("  ╔" + ('═' * $inner) + "╗") -ForegroundColor $Color
    Write-Host ("  ║" + $line + "║")           -ForegroundColor $Color
    Write-Host ("  ╚" + ('═' * $inner) + "╝") -ForegroundColor $Color
    Write-Host ""
}

function Write-Kv {
    param([string]$Key, [string]$Value, [int]$Width = 16)
    Write-Host ("   {0,-$Width}" -f $Key) -NoNewline -ForegroundColor Gray
    Write-Host $Value -ForegroundColor White
}

# =====================================================================
#  Информация о ПК (всё локально, ничего не качается)
# =====================================================================
function Get-ActivationStatus {
    try {
        $p = Get-CimInstance -ClassName SoftwareLicensingProduct `
            -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" `
            -ErrorAction Stop | Select-Object -First 1
        if (-not $p) { return 'Не активирована (ключ не найден)' }
        switch ([int]$p.LicenseStatus) {
            1 { 'Активирована' }
            0 { 'Не активирована' }
            2 { 'Льготный период (Grace)' }
            5 { 'Требуется активация' }
            6 { 'Расширенный льготный период' }
            default { "Статус: $($p.LicenseStatus)" }
        }
    } catch { 'н/д' }
}

function Show-PCInfo {
    Write-Box 'Информация о ПК' 'Green'
    Write-Host "   Сбор данных..." -ForegroundColor DarkGray

    $os   = Get-CimInstance Win32_OperatingSystem      -ErrorAction SilentlyContinue
    $cs   = Get-CimInstance Win32_ComputerSystem       -ErrorAction SilentlyContinue
    $cpu  = Get-CimInstance Win32_Processor            -ErrorAction SilentlyContinue | Select-Object -First 1
    $bb   = Get-CimInstance Win32_BaseBoard            -ErrorAction SilentlyContinue
    $bios = Get-CimInstance Win32_BIOS                 -ErrorAction SilentlyContinue
    $ram  = Get-CimInstance Win32_PhysicalMemory       -ErrorAction SilentlyContinue
    $gpu  = (Get-CimInstance Win32_VideoController     -ErrorAction SilentlyContinue).Name -join ', '

    Write-Box 'Информация о ПК' 'Green'
    Write-Kv 'Имя ПК:'        $cs.Name
    Write-Kv 'Пользователь:'  "$env:USERDOMAIN\$env:USERNAME"
    Write-Kv 'ОС:'            "$($os.Caption) (сборка $($os.BuildNumber))"
    Write-Kv 'Разрядность:'   $os.OSArchitecture
    Write-Kv 'Активация:'     (Get-ActivationStatus)
    Write-Kv 'Производитель:' "$($cs.Manufacturer) $($cs.Model)"
    Write-Kv 'Мат. плата:'    "$($bb.Manufacturer) $($bb.Product)"
    Write-Kv 'BIOS:'          $bios.SMBIOSBIOSVersion
    Write-Kv 'Процессор:'     "$($cpu.Name.Trim()) ($($cpu.NumberOfCores) ядер / $($cpu.NumberOfLogicalProcessors) потоков)"

    $ramGb   = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    $ramMhz  = ($ram | Select-Object -First 1 -ExpandProperty Speed -ErrorAction SilentlyContinue)
    $ramMods = ($ram | Measure-Object).Count
    Write-Kv 'ОЗУ:'           "$ramGb ГБ ($ramMods модулей, $ramMhz МГц)"
    Write-Kv 'Видеокарта:'    $gpu

    Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue | ForEach-Object {
        $free = [math]::Round($_.FreeSpace / 1GB, 1)
        $size = [math]::Round($_.Size / 1GB, 1)
        Write-Kv ("Диск " + $_.DeviceID) "$free ГБ свободно из $size ГБ"
    }

    $cfg = Get-NetIPConfiguration -ErrorAction SilentlyContinue | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1
    if ($cfg) {
        Write-Kv 'Локальный IP:' $cfg.IPv4Address.IPAddress
        Write-Kv 'Шлюз:'         $cfg.IPv4DefaultGateway.NextHop
    }
    $pub = try { (Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 5) } catch { 'н/д' }
    Write-Kv 'Внешний IP:'    $pub

    if ($os.LastBootUpTime) {
        $up = (Get-Date) - $os.LastBootUpTime
        Write-Kv 'Аптайм:'     "$($up.Days)д $($up.Hours)ч $($up.Minutes)м"
    }
}

# =====================================================================
#  История IP-адресов ПК: текущие адреса (v4/v6, статик/DHCP), аренды
#  DHCP со временем (из реестра), таймлайн из журналов событий
#  (IP + время + источник), внешний IP. Весь вывод кладём в буфер обмена.
#  ВАЖНО: Windows не ведёт единый журнал всех IP — собираем максимум из
#  доступного; ручная смена статического IP обычно НЕ логируется.
# =====================================================================
function Show-IpHistory {
    Write-Box 'История IP-адресов' 'Green'
    Write-Host "   Собираю данные (журналы — несколько секунд)..." -ForegroundColor DarkGray

    $out  = New-Object System.Collections.Generic.List[string]
    # Копим строки отчёта (в терминал НЕ пишем — он неудобен; покажем отдельным окном).
    $line = {
        param([string]$Text = '', [string]$Color = 'Gray')
        $out.Add($Text)
    }

    # Вытащить валидные IPv4/IPv6 из произвольного текста (TryParse отсекает мусор).
    $grabIPs = {
        param([string]$Text)
        $res = New-Object System.Collections.Generic.List[string]
        if (-not $Text) { return $res }
        $ref = $null
        foreach ($m in [regex]::Matches($Text, '\b\d{1,3}(?:\.\d{1,3}){3}\b')) {
            if ([System.Net.IPAddress]::TryParse($m.Value, [ref]$ref) -and "$($ref.AddressFamily)" -eq 'InterNetwork') {
                if ($m.Value -ne '0.0.0.0' -and $m.Value -ne '255.255.255.255') { [void]$res.Add($m.Value) }
            }
        }
        foreach ($m in [regex]::Matches($Text, '(?:[0-9A-Fa-f]{1,4}:){2,}[0-9A-Fa-f]{1,4}|[0-9A-Fa-f:]*::[0-9A-Fa-f:]*')) {
            if ([System.Net.IPAddress]::TryParse($m.Value, [ref]$ref) -and "$($ref.AddressFamily)" -eq 'InterNetworkV6') {
                $s = $ref.IPAddressToString
                # отсекаем огрызки вида ::x (фрагменты из текста событий), оставляем реальные адреса
                if ($s -ne '::' -and $s -ne '::1' -and ($s -notmatch '^::[0-9A-Fa-f]{1,4}$')) { [void]$res.Add($s) }
            }
        }
        return ($res | Select-Object -Unique)
    }

    # Копилка всех найденных IP: IP -> { First, Last, Tags } — для итоговой сводки.
    $seen = @{}
    $note = {
        param([string]$Ip, $When, [string]$Tag)
        if (-not $Ip) { return }
        if (-not $seen.ContainsKey($Ip)) {
            $seen[$Ip] = [pscustomobject]@{ Ip = $Ip; First = $When; Last = $When; Tags = (New-Object System.Collections.Generic.List[string]) }
        }
        $o = $seen[$Ip]
        if ($When) {
            if ((-not $o.First) -or ($When -lt $o.First)) { $o.First = $When }
            if ((-not $o.Last) -or ($When -gt $o.Last)) { $o.Last = $When }
        }
        if ($Tag -and (-not $o.Tags.Contains($Tag))) { [void]$o.Tags.Add($Tag) }
    }
    $toDate = {
        param($v)
        try { if ($v -and [int64]$v -gt 0) { return [DateTimeOffset]::FromUnixTimeSeconds([int64]$v).LocalDateTime } } catch { $null = $_ }
        return $null
    }
    $fmt = { param($d) if ($d) { return $d.ToString('yyyy-MM-dd HH:mm:ss') } return '—' }

    & $line ("  HH Toolbox — история IP  |  $env:COMPUTERNAME  |  " + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) 'Cyan'

    # === 1) Текущие адреса ===
    & $line ''
    & $line '  === Текущие IP-адреса ===' 'Green'
    $ads = @(Get-NetIPAddress -ErrorAction SilentlyContinue | Sort-Object InterfaceAlias, AddressFamily, IPAddress)
    if ($ads.Count) {
        foreach ($a in $ads) {
            $origin = switch ("$($a.PrefixOrigin)") {
                'Manual'              { 'статический' }
                'Dhcp'                { 'DHCP' }
                'WellKnown'           { 'системный' }
                'RouterAdvertisement' { 'авто (RA)' }
                default               { "$($a.PrefixOrigin)" }
            }
            & $line ("   {0,-18} {1,-5} {2}/{3}  [{4}]  {5}" -f $a.InterfaceAlias, "$($a.AddressFamily)", $a.IPAddress, $a.PrefixLength, $origin, "$($a.AddressState)")
            if ("$($a.PrefixOrigin)" -eq 'Manual' -or "$($a.PrefixOrigin)" -eq 'Dhcp') { & $note "$($a.IPAddress)" $null 'текущий' }
        }
    } else { & $line '   (Get-NetIPAddress недоступен — старая ОС?)' 'Yellow' }

    # Шлюз/DNS/MAC по адаптерам
    & $line ''
    & $line '  === Адаптеры (MAC / шлюз / DNS) ===' 'Green'
    foreach ($cfg in @(Get-NetIPConfiguration -ErrorAction SilentlyContinue)) {
        $mac = (Get-NetAdapter -InterfaceIndex $cfg.InterfaceIndex -ErrorAction SilentlyContinue | Select-Object -First 1).MacAddress
        if (-not $mac) { $mac = '—' }
        & $line ("   {0}  MAC {1}" -f $cfg.InterfaceAlias, $mac) 'White'
        if ($cfg.IPv4DefaultGateway) { & $line ("      шлюз v4: {0}" -f (($cfg.IPv4DefaultGateway.NextHop) -join ', ')) }
        if ($cfg.IPv6DefaultGateway) { & $line ("      шлюз v6: {0}" -f (($cfg.IPv6DefaultGateway.NextHop) -join ', ')) }
        if ($cfg.DNSServer)          { & $line ("      DNS:     {0}" -f (($cfg.DNSServer.ServerAddresses) -join ', ')) }
    }

    # === 2) Аренды DHCP из реестра (IPv4) со временем ===
    & $line ''
    & $line '  === Аренды DHCP (реестр, со временем) ===' 'Green'
    $anyLease = $false
    foreach ($if in @(Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' -ErrorAction SilentlyContinue)) {
        $p = Get-ItemProperty $if.PSPath -ErrorAction SilentlyContinue
        $dip = "$($p.DhcpIPAddress)"
        if ($dip -and $dip -ne '0.0.0.0') {
            $anyLease = $true
            $adp = Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.InterfaceGuid -eq $if.PSChildName } | Select-Object -First 1
            $obt = & $toDate $p.LeaseObtainedTime
            if ($adp) {
                $alias = $adp.Name; $tag = 'DHCP-аренда'
                & $line ("   {0}" -f $alias) 'White'
            } else {
                $alias = $if.PSChildName; $tag = 'прошлый адаптер (отключён)'
                & $line ("   {0}  <- ПРОШЛЫЙ адаптер (сейчас не подключён)" -f $alias) 'Yellow'
            }
            & $line ("      IP:        {0}" -f $dip)
            if ($p.DhcpServer)         { & $line ("      DHCP:      {0}" -f $p.DhcpServer) }
            if ($p.DhcpDefaultGateway) { & $line ("      шлюз:      {0}" -f (($p.DhcpDefaultGateway) -join ', ')) }
            if ($p.DhcpSubnetMask)     { & $line ("      маска:     {0}" -f $p.DhcpSubnetMask) }
            if ($p.DhcpNameServer)     { & $line ("      DNS:       {0}" -f $p.DhcpNameServer) }
            & $line ("      получена:  {0}" -f (& $fmt $obt))
            & $line ("      до:        {0}" -f (& $fmt (& $toDate $p.LeaseTerminatesTime)))
            & $note $dip $obt $tag
        }
    }
    if (-not $anyLease) { & $line '   (активных DHCP-аренд нет — вероятно статический IP)' 'DarkGray' }

    # === 3) Таймлайн из журналов событий ===
    & $line ''
    & $line '  === История из журналов событий ===' 'Green'
    $events  = New-Object System.Collections.Generic.List[object]
    $missing = New-Object System.Collections.Generic.List[string]
    $channels = @(
        'Microsoft-Windows-Dhcp-Client/Admin',
        'Microsoft-Windows-Dhcp-Client/Operational',
        'Microsoft-Windows-Dhcpv6-Client/Admin',
        'Microsoft-Windows-Dhcpv6-Client/Operational'
    )
    foreach ($ch in $channels) {
        try {
            foreach ($e in @(Get-WinEvent -FilterHashtable @{ LogName = $ch } -MaxEvents 500 -ErrorAction Stop)) {
                $ips = & $grabIPs $e.Message
                if ($ips -and @($ips).Count) {
                    $src = ($ch -replace '^Microsoft-Windows-', '' -replace '/.*$', '')
                    foreach ($oneIp in @($ips)) {
                        [void]$events.Add([pscustomobject]@{ Time = $e.TimeCreated; Src = $src; Ip = $oneIp })
                        & $note $oneIp $e.TimeCreated 'журнал'
                    }
                }
            }
        } catch { [void]$missing.Add(($ch -replace '^Microsoft-Windows-', '')) }
    }
    # System: конфликты IP и события Tcpip/Dhcp (содержат адрес)
    try {
        foreach ($e in @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = @('Tcpip', 'Tcpip6', 'Microsoft-Windows-Tcpip', 'Dhcp') } -MaxEvents 500 -ErrorAction Stop)) {
            $ips = & $grabIPs $e.Message
            if ($ips -and @($ips).Count) {
                foreach ($oneIp in @($ips)) {
                    [void]$events.Add([pscustomobject]@{ Time = $e.TimeCreated; Src = 'Tcpip/System'; Ip = $oneIp })
                    & $note $oneIp $e.TimeCreated 'журнал'
                }
            }
        }
    } catch { [void]$missing.Add('System/Tcpip') }

    if ($events.Count) {
        $rows = @($events | Sort-Object Time, Ip -Unique | Sort-Object Time)
        $shown = $rows
        if ($rows.Count -gt 200) {
            & $line ("   (событий с IP: {0}, показываю последние 200)" -f $rows.Count) 'DarkGray'
            $shown = $rows[-200..-1]
        }
        foreach ($r in $shown) {
            & $line ("   {0}  [{1}]  IP: {2}" -f $r.Time.ToString('yyyy-MM-dd HH:mm:ss'), $r.Src, $r.Ip) 'White'
        }
    } else {
        & $line '   (в журналах нет событий с IP — журнал DHCP-Client/Operational по' 'DarkGray'
        & $line '    умолчанию ВЫКЛЮЧЕН, поэтому прошлые DHCP-адреса не записывались)' 'DarkGray'
        & $line '    Включить на будущее (админ): wevtutil sl Microsoft-Windows-Dhcp-Client/Operational /e:true' 'DarkGray'
    }

    # === 4) Сети, к которым ПК подключался (NetworkList, с датами) ===
    & $line ''
    & $line '  === Сети, к которым подключался ПК (с датами) ===' 'Green'
    $sysTime = {
        param($b)
        try {
            if ($b -and $b.Length -ge 16) {
                $yy = [BitConverter]::ToUInt16($b, 0);  $mo = [BitConverter]::ToUInt16($b, 2)
                $dd = [BitConverter]::ToUInt16($b, 6);  $hh = [BitConverter]::ToUInt16($b, 8)
                $mi = [BitConverter]::ToUInt16($b, 10); $ss = [BitConverter]::ToUInt16($b, 12)
                return ('{0:0000}-{1:00}-{2:00} {3:00}:{4:00}:{5:00}' -f $yy, $mo, $dd, $hh, $mi, $ss)
            }
        } catch { $null = $_ }
        return '—'
    }
    $anyNet = $false
    foreach ($pr in @(Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles' -ErrorAction SilentlyContinue)) {
        $pp = Get-ItemProperty $pr.PSPath -ErrorAction SilentlyContinue
        if ($pp -and $pp.ProfileName) {
            $anyNet = $true
            & $line ("   {0}" -f $pp.ProfileName) 'White'
            & $line ("      впервые:   {0}" -f (& $sysTime $pp.DateCreated))
            & $line ("      последний: {0}" -f (& $sysTime $pp.DateLastConnected))
        }
    }
    if (-not $anyNet) { & $line '   (список сетей недоступен — нужны права администратора)' 'DarkGray' }

    # === СВОДКА: все найденные IP-адреса (прямой ответ: какие IP были и когда) ===
    & $line ''
    & $line '  ====================================================' 'Cyan'
    & $line '  === СВОДКА: все IP, которые удалось найти, и когда ===' 'Cyan'
    & $line '  ====================================================' 'Cyan'
    if ($seen.Count) {
        foreach ($o in ($seen.Values | Sort-Object -Property @{ Expression = { if ($_.First) { $_.First } else { [datetime]'9999-01-01' } } }, Ip)) {
            $when = 'время неизвестно'
            if ($o.First) {
                $when = $o.First.ToString('yyyy-MM-dd HH:mm')
                if ($o.Last -and ("$($o.Last)" -ne "$($o.First)")) { $when = $when + '  ..  ' + $o.Last.ToString('yyyy-MM-dd HH:mm') }
            }
            & $line ("   {0,-40}  {1,-34}  [{2}]" -f $o.Ip, $when, (($o.Tags) -join ', ')) 'White'
        }
    } else { & $line '   (адресов не найдено)' 'DarkGray' }

    # Внешний IP (текущий)
    & $line ''
    $pub = ''
    try { $pub = "$(Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 5 -ErrorAction Stop)" } catch { $null = $_ }
    if ($pub) { & $line ("  Внешний IP сейчас: {0}" -f $pub) 'Green' }

    # Примечание о полноте
    & $line ''
    & $line '  === О полноте ===' 'DarkGray'
    & $line '   Единого журнала всех IP в Windows нет. Выше — максимум из доступного:'
    & $line '   текущее состояние, аренды DHCP и события журналов. Ручная смена'
    & $line '   статического IP обычно не логируется; старые записи журналов могли'
    & $line '   быть затёрты ротацией.'
    if ($missing.Count) { & $line ("   Недоступны/пусты: " + (($missing | Select-Object -Unique) -join ', ')) 'DarkGray' }

    $text = ($out -join "`r`n")
    # В буфер обмена
    try { Set-Clipboard -Value $text -ErrorAction Stop } catch { try { $text | clip.exe } catch { $null = $_ } }

    # Показываем отдельным окном — удобнее терминала: прокрутка, поиск, выделение,
    # моноширинный шрифт (колонки ровные), кнопки Копировать/Сохранить/Закрыть.
    $shown = $false
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        Add-Type -AssemblyName System.Drawing -ErrorAction Stop
        $form = New-Object System.Windows.Forms.Form
        $form.Text          = "История IP-адресов — $env:COMPUTERNAME"
        $form.Size          = New-Object System.Drawing.Size(940, 680)
        $form.StartPosition = 'CenterScreen'
        $tb = New-Object System.Windows.Forms.TextBox
        $tb.Multiline = $true; $tb.ReadOnly = $true; $tb.WordWrap = $false
        $tb.ScrollBars = 'Both'; $tb.Dock = 'Fill'
        $tb.BackColor = [System.Drawing.Color]::FromArgb(24, 24, 24)
        $tb.ForeColor = [System.Drawing.Color]::Gainsboro
        $tb.Font = New-Object System.Drawing.Font('Consolas', 10)
        $tb.Text = $text
        $tb.Select(0, 0)
        $bar = New-Object System.Windows.Forms.FlowLayoutPanel
        $bar.Dock = 'Bottom'; $bar.Height = 46; $bar.FlowDirection = 'RightToLeft'
        $bar.Padding = New-Object System.Windows.Forms.Padding(8)
        $mkBtn = { param($t) $b = New-Object System.Windows.Forms.Button; $b.Text = $t; $b.AutoSize = $true; $b.Height = 30; $b.Margin = New-Object System.Windows.Forms.Padding(6, 4, 0, 4); $b }
        $bClose = & $mkBtn 'Закрыть'
        $bClose.Add_Click({ $form.Close() }.GetNewClosure())
        $bCopy = & $mkBtn 'Копировать всё'
        $bCopy.Add_Click({ try { [System.Windows.Forms.Clipboard]::SetText($tb.Text) } catch { $null = $_ } }.GetNewClosure())
        $bSave = & $mkBtn 'Сохранить...'
        $bSave.Add_Click({
                $sfd = New-Object System.Windows.Forms.SaveFileDialog
                $sfd.Filter   = 'Текстовый файл (*.txt)|*.txt'
                $sfd.FileName = "IP_History_$env:COMPUTERNAME.txt"
                if ($sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                    try { [IO.File]::WriteAllText($sfd.FileName, $tb.Text, [Text.UTF8Encoding]::new($true)) } catch { $null = $_ }
                }
            }.GetNewClosure())
        $bar.Controls.AddRange(@($bClose, $bCopy, $bSave))
        $form.Controls.Add($tb)
        $form.Controls.Add($bar)
        [void]$form.ShowDialog()
        $form.Dispose()
        $shown = $true
    } catch { $null = $_ }

    if (-not $shown) {
        # Фолбэк: открыть в Блокноте
        try {
            $tmp = Join-Path $env:TEMP ("HH_IP_History_{0}.txt" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
            [IO.File]::WriteAllText($tmp, $text, [Text.UTF8Encoding]::new($true))
            Start-Process notepad.exe $tmp
            $shown = $true
        } catch { $null = $_ }
    }

    if ($shown) { Write-Host "`n  [OK] Отчёт показан в отдельном окне и скопирован в буфер обмена (Ctrl+V)." -ForegroundColor Green }
    else { Write-Host "`n  Отчёт в буфере обмена (Ctrl+V):" -ForegroundColor Yellow; Write-Host $text }
}

# Скачать (если нужно), распаковать и запустить Glow — портейбл-анализатор ПК.
# Отчёт сохраняется ИЗ интерфейса Glow (HTML / TXT / Markdown); CLI-экспорта у
# него нет, поэтому автоматически html-файл не создаём — Glow это делает кнопкой.
function Invoke-Glow {
    $url  = 'https://files.dg-solutions.am/HHScript/Glow_v26.11.zip'
    $dir  = Join-Path $env:LOCALAPPDATA 'HHToolbox\Glow'
    $arch = if ($env:PROCESSOR_ARCHITECTURE -match 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -match 'ARM64') { 'arm64' } else { 'x64' }
    $exe  = Get-ChildItem $dir -Recurse -Filter "Glow_$arch.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $exe) { $exe = Get-ChildItem $dir -Recurse -Filter 'Glow*.exe' -ErrorAction SilentlyContinue | Select-Object -First 1 }
    if (-not $exe) {
        Write-Host "`n   Скачиваю Glow..." -ForegroundColor Green
        try {
            $zip  = Join-Path $env:TEMP 'glow.zip'
            $wc = New-Object System.Net.WebClient
            try { $wc.DownloadFile($url, $zip) } finally { $wc.Dispose() }
            Expand-Archive -Path $zip -DestinationPath $dir -Force
            Remove-Item $zip -Force -ErrorAction SilentlyContinue
            $exe = Get-ChildItem $dir -Recurse -Filter "Glow_$arch.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
            if (-not $exe) { $exe = Get-ChildItem $dir -Recurse -Filter 'Glow*.exe' -ErrorAction SilentlyContinue | Select-Object -First 1 }
        } catch { Write-Host "   Ошибка загрузки Glow: $($_.Exception.Message)" -ForegroundColor Red; return }
    }
    if ($exe) {
        Write-Host "   Запускаю Glow. Внутри — сохранение отчёта в HTML (или TXT/Markdown)." -ForegroundColor Cyan
        Start-Process $exe.FullName
    } else {
        Write-Host "   Glow не найден после распаковки." -ForegroundColor Yellow
    }
}

# =====================================================================
#  Чек-лист с галочками.
#  Управление: ↑/↓ — навигация, Пробел — вкл/выкл, A — все/никого,
#  Enter — применить, Esc — отмена. Если консоль не даёт читать клавиши
#  (например, перенаправлённый ввод) — резервный режим с вводом номеров.
#  Возвращает массив индексов отмеченных пунктов или $null при отмене.
# =====================================================================
function Show-CheckList {
    param([string]$Title, [string[]]$Items, [string]$Color = 'Yellow', [bool]$DefaultChecked = $true, [hashtable]$Headers = $null)

    $n     = $Items.Count
    $state = @($Items | ForEach-Object { $DefaultChecked })   # стартовое состояние галочек
    $cur   = 0
    $rowOf = @{}      # индекс пункта -> строка консоли (для точечной перерисовки)

    $interactive = $true
    try { $null = [Console]::KeyAvailable } catch { $interactive = $false }

    # Перерисовать ОДНУ строку пункта на её месте (без очистки экрана) — быстро.
    function DrawRow ($i) {
        if ($rowOf.ContainsKey($i)) { try { [Console]::SetCursorPosition(0, [int]$rowOf[$i]) } catch { $null = $_ } }
        $w    = try { [Console]::WindowWidth - 1 } catch { 70 }
        $mark = if ($state[$i]) { '[x]' } else { '[ ]' }
        if ($i -eq $cur) {
            Write-Host (("   > $mark " + $Items[$i]).PadRight($w)) -ForegroundColor Black -BackgroundColor Gray
        } else {
            $col = if ($state[$i]) { 'Green' } else { 'Gray' }
            Write-Host (("       $mark " + $Items[$i]).PadRight($w)) -ForegroundColor $col
        }
    }

    # Полная отрисовка списка (первый раз и после «A»).
    function Draw {
        Write-Box $Title $Color
        if ($interactive) {
            Write-Host "   ↑/↓ — выбор   Пробел — вкл/выкл   A — все   Enter — применить   Esc — отмена`n" -ForegroundColor DarkGray
        } else {
            Write-Host "   Номера через пробел — переключить, all/none, пусто — применить, 0 — отмена`n" -ForegroundColor DarkGray
        }
        for ($i = 0; $i -lt $n; $i++) {
            if ($Headers -and $Headers.ContainsKey($i)) {
                Write-Host ("   ── " + $Headers[$i] + " ──") -ForegroundColor DarkCyan
            }
            if ($interactive) {
                $rowOf[$i] = [Console]::CursorTop
                DrawRow $i
            } else {
                $mark = if ($state[$i]) { '[x]' } else { '[ ]' }
                $col  = if ($state[$i]) { 'Green' } else { 'Gray' }
                $num  = '{0,2}. ' -f ($i + 1)
                Write-Host ("   $num$mark " + $Items[$i]) -ForegroundColor $col
            }
        }
        if ($interactive) { $rowOf['end'] = [Console]::CursorTop }
    }

    if (-not $interactive) {
        Draw
        while ($true) {
            $in = (Read-Host "   >").Trim().ToLower()
            if ($in -eq '0')    { return $null }
            if ($in -eq '')     { break }
            if ($in -eq 'all')  { for ($i=0; $i -lt $n; $i++) { $state[$i] = $true };  Draw; continue }
            if ($in -eq 'none') { for ($i=0; $i -lt $n; $i++) { $state[$i] = $false }; Draw; continue }
            foreach ($t in ($in -split '[ ,]+')) {
                if ($t -match '^\d+$' -and [int]$t -ge 1 -and [int]$t -le $n) { $state[[int]$t - 1] = -not $state[[int]$t - 1] }
            }
            Draw
        }
        return ,@(0..($n - 1) | Where-Object { $state[$_] })
    }

    # Один полный Draw, дальше — только изменившиеся строки (нет мигания/лага).
    $prevCur = $true
    try { $prevCur = [Console]::CursorVisible } catch { $null = $_ }
    try {
        try { [Console]::CursorVisible = $false } catch { $null = $_ }
        Draw
        while ($true) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'UpArrow'   { $old = $cur; $cur = ($cur - 1 + $n) % $n; DrawRow $old; DrawRow $cur }
                'DownArrow' { $old = $cur; $cur = ($cur + 1) % $n; DrawRow $old; DrawRow $cur }
                'Spacebar'  { $state[$cur] = -not $state[$cur]; DrawRow $cur }
                'Enter'     { return ,@(0..($n - 1) | Where-Object { $state[$_] }) }
                'Escape'    { return $null }
                default {
                    $ch = ([string]$k.KeyChar).ToLower()
                    if ($ch -eq 'a' -or $ch -eq 'а') {
                        $allOn = -not ($state -contains $false)
                        for ($i = 0; $i -lt $n; $i++) { $state[$i] = -not $allOn }
                        Draw
                    }
                }
            }
        }
    } finally {
        try { [Console]::CursorVisible = $prevCur } catch { $null = $_ }
        if ($rowOf.ContainsKey('end')) { try { [Console]::SetCursorPosition(0, [int]$rowOf['end']) } catch { $null = $_ } }
        Write-Host ""
    }
}

# =====================================================================
#  Лёгкая чистка: выбор пунктов галочками (приложения + TEMP + DNS)
# =====================================================================
function Invoke-LightClean {
    if (-not (Test-Admin)) {
        Write-Box 'Лёгкая чистка системы' 'Yellow'
        Write-Host "   Без прав администратора приложения удалятся только для"
        Write-Host "   текущего пользователя. Для всех — выйди и запусти [A].`n" -ForegroundColor DarkYellow
        if ((Read-Host "   Продолжить? (y/n)").Trim().ToLower() -ne 'y') { return }
    }

    # Пункты: приложения (Appx) и действия (Action). Правится свободно.
    $items = @(
        @{ Label = 'Bing Новости';          Appx = 'Microsoft.BingNews' }
        @{ Label = 'Bing Погода';           Appx = 'Microsoft.BingWeather' }
        @{ Label = 'Получить помощь';        Appx = 'Microsoft.GetHelp' }
        @{ Label = 'Советы (Get Started)';   Appx = 'Microsoft.Getstarted' }
        @{ Label = 'Microsoft Solitaire';    Appx = 'Microsoft.MicrosoftSolitaireCollection' }
        @{ Label = 'Люди (People)';          Appx = 'Microsoft.People' }
        @{ Label = 'Центр отзывов';          Appx = 'Microsoft.WindowsFeedbackHub' }
        @{ Label = 'Groove Музыка';          Appx = 'Microsoft.ZuneMusic' }
        @{ Label = 'Кино и ТВ';              Appx = 'Microsoft.ZuneVideo' }
        @{ Label = 'Связь с телефоном';      Appx = 'Microsoft.YourPhone' }
        @{ Label = 'To Do';                  Appx = 'Microsoft.Todos' }
        @{ Label = 'Clipchamp';              Appx = 'Clipchamp.Clipchamp' }
        @{ Label = 'Карты';                  Appx = 'Microsoft.WindowsMaps' }
        @{ Label = 'Office Hub';             Appx = 'Microsoft.MicrosoftOfficeHub' }
        @{ Label = 'Teams (личный)';         Appx = 'MicrosoftTeams' }
        @{ Label = 'Power Automate';         Appx = 'Microsoft.PowerAutomateDesktop' }
        @{ Label = 'Xbox Game Overlay';      Appx = 'Microsoft.XboxGameOverlay' }
        @{ Label = 'Xbox Gaming Overlay';    Appx = 'Microsoft.XboxGamingOverlay' }
        @{ Label = 'Очистить папку TEMP';    Action = 'temp' }
        @{ Label = 'Сбросить кэш DNS';       Action = 'dns' }
    )

    $sel = Show-CheckList 'Лёгкая чистка — отметь пункты' @($items | ForEach-Object { $_.Label })
    if ($null -eq $sel)   { Write-Host "`n   Отменено." -ForegroundColor DarkGray; return }
    if ($sel.Count -eq 0) { Write-Host "`n   Ничего не выбрано." -ForegroundColor DarkGray; return }

    Add-RestorePoint 'Перед лёгкой чисткой (HH Toolbox)'
    $admin = Test-Admin
    Write-Host "`n   Выполняю..." -ForegroundColor DarkGray
    foreach ($idx in $sel) {
        $it = $items[$idx]
        if ($it.Appx) {
            if ($admin) {
                Get-AppxPackage -Name $it.Appx -AllUsers -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
                Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue |
                    Where-Object DisplayName -EQ $it.Appx |
                    Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null
            } else {
                Get-AppxPackage -Name $it.Appx -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue
            }
            Write-Host "   - удалено: $($it.Label)" -ForegroundColor DarkGray
        }
        elseif ($it.Action -eq 'temp') {
            Get-ChildItem $env:TEMP -Recurse -Force -ErrorAction SilentlyContinue |
                Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "   - очищен TEMP" -ForegroundColor DarkGray
        }
        elseif ($it.Action -eq 'dns') {
            ipconfig /flushdns | Out-Null
            Write-Host "   - сброшен кэш DNS" -ForegroundColor DarkGray
        }
    }
    Write-Host "`n   Готово." -ForegroundColor Green
}

# =====================================================================
#  Базовые твики: выбор пунктов галочками (только HKCU, без админа)
# =====================================================================
function Invoke-LightTweak {
    $adv    = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    $theme  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    $search = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'
    $clsid  = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32'
    $expl   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'
    $cab    = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CabinetState'
    $cdm    = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
    $desk   = 'HKCU:\Control Panel\Desktop'
    $vfx    = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects'
    $wmet   = 'HKCU:\Control Panel\Desktop\WindowMetrics'
    $dwm    = 'HKCU:\Software\Microsoft\Windows\DWM'

    $tweaks = @(
        @{ Label = 'Показывать расширения файлов';            Do = { Set-ItemProperty $adv -Name HideFileExt -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Показывать скрытые файлы';                Do = { Set-ItemProperty $adv -Name Hidden -Value 1 -ErrorAction SilentlyContinue } }
        @{ Label = 'Тёмная тема оформления';                  Do = { Set-ItemProperty $theme -Name AppsUseLightTheme -Value 0 -ErrorAction SilentlyContinue; Set-ItemProperty $theme -Name SystemUsesLightTheme -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Классическое контекстное меню (Win11)';   Do = { New-Item -Path $clsid -Force | Out-Null; Set-ItemProperty $clsid -Name '(default)' -Value '' -ErrorAction SilentlyContinue } }
        @{ Label = 'Отключить веб-поиск Bing в меню Пуск';    Do = { Set-ItemProperty $search -Name BingSearchEnabled -Value 0 -ErrorAction SilentlyContinue; Set-ItemProperty $search -Name CortanaConsent -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Панель задач: значки слева (Win11)';      Do = { Set-ItemProperty $adv -Name TaskbarAl -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Скрыть кнопку «Виджеты» (Win11)';         Do = { Set-ItemProperty $adv -Name TaskbarDa -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Проводник открывать на «Этот компьютер»'; Do = { Set-ItemProperty $adv -Name LaunchTo -Value 1 -ErrorAction SilentlyContinue } }
        @{ Label = 'Полный путь в заголовке проводника';      Do = { New-Item -Path $cab -Force | Out-Null; Set-ItemProperty $cab -Name FullPath -Value 1 -ErrorAction SilentlyContinue } }
        @{ Label = 'Секунды в часах панели задач';            Do = { Set-ItemProperty $adv -Name ShowSecondsInSystemClock -Value 1 -ErrorAction SilentlyContinue } }
        @{ Label = 'Убрать поиск с панели задач (Win11)';     Do = { Set-ItemProperty $search -Name SearchboxTaskbarMode -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Скрыть кнопку «Чат» (Win11)';             Do = { Set-ItemProperty $adv -Name TaskbarMn -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Чистый «Быстрый доступ» (без недавних)';  Do = { Set-ItemProperty $expl -Name ShowRecent -Value 0 -ErrorAction SilentlyContinue; Set-ItemProperty $expl -Name ShowFrequent -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Отключить прозрачность';                  Do = { Set-ItemProperty $theme -Name EnableTransparency -Value 0 -ErrorAction SilentlyContinue } }
        @{ Label = 'Убрать рекомендации/рекламу Windows';     Do = {
                Set-ItemProperty $adv -Name Start_IrisRecommendations -Value 0 -ErrorAction SilentlyContinue
                foreach ($n in 'SubscribedContent-338388Enabled', 'SubscribedContent-338389Enabled', 'SubscribedContent-353694Enabled', 'SystemPaneSuggestionsEnabled', 'SilentInstalledAppsEnabled') {
                    Set-ItemProperty $cdm -Name $n -Value 0 -ErrorAction SilentlyContinue
                }
            } }
        @{ Label = 'NumLock включён при загрузке';            Do = {
                # 0x80000002 форсирует NumLock даже при «Быстром запуске».
                Set-ItemProperty 'HKCU:\Control Panel\Keyboard' -Name InitialKeyboardIndicators -Value '2147483650' -ErrorAction SilentlyContinue
                # для экрана входа / новых пользователей (нужен админ):
                Set-ItemProperty 'Registry::HKEY_USERS\.DEFAULT\Control Panel\Keyboard' -Name InitialKeyboardIndicators -Value '2147483650' -ErrorAction SilentlyContinue
            } }
        @{ Label = 'Отключить рекламу/советы (локскрин, подсказки)'; Do = {
                foreach ($n in 'RotatingLockScreenEnabled', 'RotatingLockScreenOverlayEnabled', 'SoftLandingEnabled', 'ContentDeliveryAllowed', 'SubscribedContent-338387Enabled', 'SubscribedContent-338393Enabled', 'SubscribedContent-353696Enabled', 'SubscribedContent-353698Enabled', 'SubscribedContent-310093Enabled') {
                    Set-ItemProperty $cdm -Name $n -Value 0 -ErrorAction SilentlyContinue
                }
                # «Познакомьтесь с Windows» / «Завершите настройку» после обновлений
                $upe = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement'
                New-Item -Path $upe -Force | Out-Null
                Set-ItemProperty $upe -Name ScoobeSystemSettingEnabled -Value 0 -ErrorAction SilentlyContinue
                # реклама OneDrive/синхронизации в проводнике
                Set-ItemProperty $adv -Name ShowSyncProviderNotifications -Value 0 -ErrorAction SilentlyContinue
            } }
        @{ Label = 'Эффекты: быстродействие (кроме шрифтов/эскизов/перетаскивания)'; Do = {
                Set-ItemProperty $vfx  -Name VisualFXSetting -Value 3 -Type DWord -ErrorAction SilentlyContinue
                Set-ItemProperty $desk -Name UserPreferencesMask -Value ([byte[]](0x90, 0x12, 0x03, 0x80, 0x10, 0x00, 0x00, 0x00)) -Type Binary -ErrorAction SilentlyContinue
                Set-ItemProperty $wmet -Name MinAnimate -Value '0' -Type String -ErrorAction SilentlyContinue
                Set-ItemProperty $adv  -Name ListviewAlphaSelect -Value 0 -ErrorAction SilentlyContinue
                Set-ItemProperty $adv  -Name ListviewShadow -Value 0 -ErrorAction SilentlyContinue
                Set-ItemProperty $adv  -Name TaskbarAnimations -Value 0 -ErrorAction SilentlyContinue
                Set-ItemProperty $dwm  -Name EnableAeroPeek -Value 0 -Type DWord -ErrorAction SilentlyContinue    # «Включить Peek» off
                # исключения — оставляем включёнными:
                Set-ItemProperty $desk -Name DragFullWindows -Value '1' -Type String -ErrorAction SilentlyContinue    # содержимое окна при перетаскивании
                Set-ItemProperty $desk -Name FontSmoothing -Value '2' -Type String -ErrorAction SilentlyContinue      # сглаживание шрифтов
                Set-ItemProperty $desk -Name FontSmoothingType -Value 2 -Type DWord -ErrorAction SilentlyContinue
                Set-ItemProperty $adv  -Name IconsOnly -Value 0 -ErrorAction SilentlyContinue                         # эскизы вместо значков
            } }
    )

    $sel = Show-CheckList 'Базовые твики — отметь пункты' @($tweaks | ForEach-Object { $_.Label })
    if ($null -eq $sel)   { Write-Host "`n   Отменено." -ForegroundColor DarkGray; return }
    if ($sel.Count -eq 0) { Write-Host "`n   Ничего не выбрано." -ForegroundColor DarkGray; return }

    Add-RestorePoint 'Перед твиками (HH Toolbox)'
    Write-Host "`n   Применяю..." -ForegroundColor DarkGray
    foreach ($idx in $sel) {
        & $tweaks[$idx].Do
        Write-Host "   - $($tweaks[$idx].Label)" -ForegroundColor DarkGray
    }
    Write-Host "`n   Перезапуск проводника для применения..." -ForegroundColor DarkGray
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Process explorer
    Write-Host "   Готово. Часть эффектов применится после перезахода в систему." -ForegroundColor Green
}

# =====================================================================
#  Подменю: установка программ
# =====================================================================
function Show-ProgramMenu {
    # Метки: пункты без winget откроют сайт загрузки — помечаем «(сайт)»
    $labels = @($Programs | ForEach-Object {
        if ($HasWinget -and $_.Winget) { $_.Name }
        elseif ($_.Download) { $_.Name }
        elseif ($_.Yadisk) { $_.Name }
        elseif ($_.Layout) { $_.Name + '  (раскладка)' }
        else { $_.Name + '  (сайт)' }
    })
    # Заголовки групп: у стартовой записи каждой группы задано поле Group
    $headers = @{}
    for ($i = 0; $i -lt $Programs.Count; $i++) { if ($Programs[$i].Group) { $headers[$i] = $Programs[$i].Group } }
    $sel = Show-CheckList 'Установка программ — отметь нужное' $labels 'Magenta' $false $headers
    if ($null -eq $sel)   { return }
    if ($sel.Count -eq 0) { Write-Host "`n   Ничего не выбрано." -ForegroundColor DarkGray; Wait-Continue; return }

    $ok = 0; $bad = 0
    foreach ($idx in $sel) { if (Install-Item $Programs[$idx]) { $ok++ } else { $bad++ } }
    Write-Host ("`n   Готово: успешно {0}, с проблемами {1} (уже стоит/ошибка — см. вывод выше)." -f $ok, $bad) -ForegroundColor Green
    Wait-Continue
}

function Show-RuntimeMenu {
    if (-not (Test-Admin)) {
        Write-Box 'Библиотеки и среды выполнения' 'Magenta'
        Write-Host "   Установка библиотек требует прав администратора." -ForegroundColor Yellow
        Write-Host "   Лучше выйти и запустить [A].`n" -ForegroundColor Yellow
        if ((Read-Host "   Продолжить всё равно? (y/n)").Trim().ToLower() -ne 'y') { return }
    }
    $labels = @($Runtimes | ForEach-Object { $_.Name })
    $sel = Show-CheckList 'Библиотеки и среды выполнения — отметь нужное' $labels 'Magenta' $true
    if ($null -eq $sel)   { return }
    if ($sel.Count -eq 0) { Write-Host "`n   Ничего не выбрано." -ForegroundColor DarkGray; Wait-Continue; return }

    $ok = 0; $bad = 0
    foreach ($idx in $sel) { if (Install-Item $Runtimes[$idx]) { $ok++ } else { $bad++ } }
    Write-Host ("`n   Готово: успешно {0}, с проблемами {1} (уже стоит/ошибка — см. выше)." -f $ok, $bad) -ForegroundColor Green
    Wait-Continue
}

# =====================================================================
#  Новый ПК — первичная настройка
#  Программы + иконка «Этот компьютер» + откл. виджетов + драйверы.
#  Драйверы: официальные CLI — Dell (dcu-cli) / HP (HPIA) / Lenovo (Thin
#  Installer); Intel-платы — Intel DSA; AMD/прочее — страница вендора.
#  Без Windows Update. Та же логика в пункте [D] «Обновление драйверов».
# =====================================================================
function Open-DriverPage {
    param([string]$Maker, [string]$Model)
    $map = @{
        'asus'     = 'https://www.asus.com/support/'
        'gigabyte' = 'https://www.gigabyte.com/Support'
        'msi'      = 'https://www.msi.com/support/'
        'asrock'   = 'https://www.asrock.com/support/index.asp'
        'biostar'  = 'https://www.biostar.com.tw/app/en/support/'
    }
    $url = $null
    foreach ($k in $map.Keys) { if ($Maker -match $k) { $url = $map[$k]; break } }
    if (-not $url) { $url = 'https://www.google.com/search?q=' + [uri]::EscapeDataString("$Maker $Model drivers") }
    Write-Host "   Модель для поиска: $Maker $Model" -ForegroundColor Cyan
    Write-Host "   Открываю официальную страницу: $url" -ForegroundColor DarkGray
    Start-Process $url
}

function Install-DellDriver {
    if (-not (Confirm-Winget)) { Write-Host "   Нужен winget для Dell Command Update." -ForegroundColor Yellow; return }
    Write-Host "   Установка Dell Command Update (официальный инструмент Dell)..." -ForegroundColor DarkGray
    winget install --id Dell.CommandUpdate.Universal -e --source winget --accept-package-agreements --accept-source-agreements
    $exe = @("$env:ProgramFiles\Dell\CommandUpdate\DellCommandUpdate.exe", "${env:ProgramFiles(x86)}\Dell\CommandUpdate\DellCommandUpdate.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $exe) { $exe = (Get-ChildItem "$env:ProgramFiles\Dell", "${env:ProgramFiles(x86)}\Dell" -Recurse -Filter 'DellCommandUpdate.exe' -ErrorAction SilentlyContinue | Select-Object -First 1).FullName }
    if ($exe) { Write-Host "   Запускаю Dell Command Update..." -ForegroundColor Cyan; Start-Process $exe }
    else { Write-Host "   Dell Command Update не найден — открываю страницу Dell." -ForegroundColor Yellow; Start-Process 'https://www.dell.com/support/home' }
}

function Install-HpDriver {
    if (-not (Confirm-Winget)) { Write-Host "   Нужен winget для HP Image Assistant." -ForegroundColor Yellow; return }
    Write-Host "   Установка HP Image Assistant (HPIA)..." -ForegroundColor DarkGray
    winget install --id HP.ImageAssistant -e --source winget --accept-package-agreements --accept-source-agreements
    $hpia = @("$env:ProgramFiles\HP\HPIA\HPImageAssistant.exe", "${env:ProgramFiles(x86)}\HP\HPIA\HPImageAssistant.exe", "$env:ProgramData\HP\HPIA\HPImageAssistant.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $hpia) {
        $hpia = (Get-ChildItem "$env:ProgramFiles\HP", "${env:ProgramFiles(x86)}\HP" -Recurse -Filter 'HPImageAssistant.exe' -ErrorAction SilentlyContinue | Select-Object -First 1).FullName
    }
    if (-not $hpia) {
        Write-Host "   HPImageAssistant.exe не найден — открываю страницу драйверов HP." -ForegroundColor Yellow
        Start-Process 'https://support.hp.com/us-en/drivers'
        return
    }
    Write-Host "   Запускаю HP Image Assistant..." -ForegroundColor Cyan
    Start-Process $hpia
}

function Install-LenovoDriver {
    # ВАЖНО: Thin Installer обслуживает ТОЛЬКО коммерческие модели (ThinkPad/
    # ThinkCentre/ThinkStation/ThinkBook). На потребительских (IdeaPad/Legion/Yoga)
    # он не находит драйверов — им нужен сайт Lenovo с авто-определением модели.
    $model = "$((Get-CimInstance Win32_ComputerSystemProduct -ErrorAction SilentlyContinue).Version)"
    if ($model -notmatch 'Think') {
        Write-Host "   Модель «$model» — потребительская Lenovo; Thin Installer её НЕ обслуживает." -ForegroundColor Yellow
        Write-Host "   Открываю сайт Lenovo с авто-определением драйверов под этот ноутбук..." -ForegroundColor Cyan
        Start-Process 'https://pcsupport.lenovo.com/'
        return
    }
    if (-not (Confirm-Winget)) { Write-Host "   Нужен winget для Lenovo Thin Installer." -ForegroundColor Yellow; return }
    Write-Host "   Установка Lenovo Thin Installer..." -ForegroundColor DarkGray
    winget install --id Lenovo.ThinInstaller -e --source winget --accept-package-agreements --accept-source-agreements
    $ti = @("${env:ProgramFiles(x86)}\Lenovo\ThinInstaller\ThinInstaller.exe", "$env:ProgramFiles\Lenovo\ThinInstaller\ThinInstaller.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $ti) { $ti = (Get-ChildItem "${env:ProgramFiles(x86)}\Lenovo", "$env:ProgramFiles\Lenovo" -Recurse -Filter 'ThinInstaller.exe' -ErrorAction SilentlyContinue | Select-Object -First 1).FullName }
    if (-not $ti) {
        Write-Host "   ThinInstaller.exe не найден — открываю сайт Lenovo." -ForegroundColor Yellow
        Start-Process 'https://pcsupport.lenovo.com/'
        return
    }
    Write-Host "   Запускаю Lenovo Thin Installer..." -ForegroundColor Cyan
    Start-Process $ti
}

function Install-IntelDriver {
    if (-not (Confirm-Winget)) { Write-Host "   Нужен winget для Intel DSA." -ForegroundColor Yellow; return }
    Write-Host "   Установка Intel Driver & Support Assistant..." -ForegroundColor DarkGray
    winget install --id Intel.IntelDriverAndSupportAssistant -e --source winget --accept-package-agreements --accept-source-agreements
    $dsa = Get-ChildItem "${env:ProgramFiles(x86)}\Intel", "$env:ProgramFiles\Intel" -Recurse -Filter 'DSATray.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($dsa) { Write-Host "   Запускаю Intel Driver & Support Assistant..." -ForegroundColor Cyan; Start-Process $dsa.FullName }
    Write-Host "   Открываю страницу проверки драйверов Intel (веб-интерфейс DSA)..." -ForegroundColor DarkGray
    Start-Process 'https://www.intel.com/content/www/us/en/support/detect.html'
}

function Invoke-DriverUpdate {
    Write-Box 'Обновление драйверов' 'Cyan'
    if (-not (Test-Admin)) {
        Write-Host "   Установка драйверов требует прав администратора." -ForegroundColor Yellow
        Write-Host "   Лучше выйти и запустить [A].`n" -ForegroundColor Yellow
    }
    Add-RestorePoint 'Перед обновлением драйверов (HH Toolbox)'
    $bb = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue
    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $vendor = "$($cs.Manufacturer)"
    Write-Kv 'Система:'    "$vendor $($cs.Model)"
    Write-Kv 'Мат. плата:' "$($bb.Manufacturer) $($bb.Product)"

    $missing = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue |
        Where-Object { $_.Status -ne 'OK' -and $_.Class -notin 'SoftwareDevice', 'SoftwareComponent' })
    if ($missing.Count) {
        Write-Host "`n   Устройства с проблемой драйвера ($($missing.Count)):" -ForegroundColor Yellow
        $missing | Select-Object -Unique FriendlyName | ForEach-Object {
            Write-Host "    - $($_.FriendlyName)" -ForegroundColor DarkGray
        }
    } else {
        Write-Host "`n   Устройств без драйвера не обнаружено." -ForegroundColor Green
    }

    Write-Host ""
    $v = $vendor.ToLower()
    if     ($v -match 'dell')       { Write-Host "   Инструмент: Dell Command | Update`n" -ForegroundColor Cyan; Install-DellDriver }
    elseif ($v -match 'hp|hewlett') { Write-Host "   Инструмент: HP Image Assistant`n"   -ForegroundColor Cyan; Install-HpDriver }
    elseif ($v -match 'lenovo')     { Write-Host "   Инструмент: Lenovo Thin Installer`n" -ForegroundColor Cyan; Install-LenovoDriver }
    else {
        $cpu = "$((Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1).Manufacturer)"
        if ($cpu -match 'Intel') {
            Write-Host "   Инструмент: Intel Driver & Support Assistant`n" -ForegroundColor Cyan
            Install-IntelDriver
            Write-Host "   Драйверы чипсета/звука самой платы — на официальной странице вендора." -ForegroundColor DarkGray
        } else {
            Write-Host "   Сборка не Dell/HP/Lenovo и не Intel — официального CLI нет." -ForegroundColor Yellow
            Open-DriverPage $bb.Manufacturer $bb.Product
        }
    }
}

function Invoke-NewPC {
    Write-Box 'Новый ПК — первичная настройка' 'Green'
    if (-not (Test-Admin)) {
        Write-Host "   Часть шагов (драйверы, машинная установка, политика виджетов)" -ForegroundColor Yellow
        Write-Host "   требует прав администратора. Лучше выйти и запустить [A].`n" -ForegroundColor Yellow
    }
    if ((Read-Host "   Начать настройку нового ПК? (y/n)").Trim().ToLower() -ne 'y') { return }

    # Восстановление системы — включаем ПЕРЕД точкой, иначе точки не создаются.
    if (Test-Admin) {
        try {
            Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction Stop
            # чтобы точки создавались чаще одного раза в сутки (иначе Windows пропускает)
            New-Item -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore' -Force | Out-Null
            Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore' -Name SystemRestorePointCreationFrequency -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Write-Host "`n  Восстановление системы включено на $env:SystemDrive" -ForegroundColor Green
        } catch { Write-Host "`n  Восстановление системы включить не удалось: $($_.Exception.Message)" -ForegroundColor Yellow }
    } else { Write-Host "`n  Восстановление системы — нужен админ, пропускаю." -ForegroundColor Yellow }

    Add-RestorePoint 'Перед настройкой Новый ПК (HH Toolbox)'
    # 1/6 — программы
    Write-Host "`n  [1/6] Установка программ (Chrome, 7-Zip, AnyDesk)..." -ForegroundColor Cyan
    if (Confirm-Winget) {
        foreach ($id in 'Google.Chrome', '7zip.7zip', 'AnyDesk.AnyDesk') {
            Write-Host "   winget: $id" -ForegroundColor DarkGray
            winget install --id $id -e --source winget --accept-package-agreements --accept-source-agreements
        }
    } else { Write-Host "   winget не найден — пропускаю установку программ." -ForegroundColor Yellow }

    # 2/6 — часовой пояс (Ереван)
    Write-Host "`n  [2/6] Часовой пояс — Ереван (UTC+4)..." -ForegroundColor Cyan
    try { Set-TimeZone -Id 'Caucasus Standard Time' -ErrorAction Stop; Write-Host "   Установлен: Caucasus Standard Time (Ереван)." -ForegroundColor Green }
    catch { Write-Host "   Не удалось (нужен админ): $($_.Exception.Message)" -ForegroundColor Yellow }

    # 3/6 — раскладки клавиатуры (русская + армянская фонетические)
    Write-Host "`n  [3/6] Раскладки клавиатуры (русская + армянская фонетические)..." -ForegroundColor Cyan
    $null = Install-KbLayout 'https://raw.githubusercontent.com/TheRainOfSoul/hhscript/main/layouts/RussianPhonetic.zip' 'Русская фонетическая'
    $null = Install-KbLayout 'https://raw.githubusercontent.com/TheRainOfSoul/hhscript/main/layouts/ArmenianPhonetic.zip' 'Армянская фонетическая'

    # 4/6 — иконка «Этот компьютер»
    Write-Host "`n  [4/6] Иконка «Этот компьютер» на рабочий стол..." -ForegroundColor Cyan
    $ns = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'
    New-Item -Path $ns -Force | Out-Null
    Set-ItemProperty $ns -Name '{20D04FE0-3AEA-1069-A2D8-08002B30309D}' -Value 0 -Type DWord -ErrorAction SilentlyContinue

    # 5/6 — отключить виджеты
    Write-Host "`n  [5/6] Отключение виджетов..." -ForegroundColor Cyan
    Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name TaskbarDa -Value 0 -ErrorAction SilentlyContinue
    if (Test-Admin) {
        $dsh = 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh'
        New-Item -Path $dsh -Force | Out-Null
        Set-ItemProperty $dsh -Name AllowNewsAndInterests -Value 0 -Type DWord -ErrorAction SilentlyContinue
    }

    # 6/6 — драйверы
    Write-Host "`n  [6/6] Драйверы (официальный CLI вендора, без Windows Update)..." -ForegroundColor Cyan
    Invoke-DriverUpdate

    Write-Host "`n  Перезапуск проводника для применения иконок и виджетов..." -ForegroundColor DarkGray
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Process explorer
    Write-Host "`n  Готово. Новый ПК настроен." -ForegroundColor Green
}

# =====================================================================
#  Сетевые утилиты
# =====================================================================
function Switch-Dns {
    param([string[]]$Servers)   # пусто = вернуть автоматический (DHCP)
    if (-not (Test-Admin)) {
        Write-Host "`n   Нужны права администратора — выйди и запусти [A]." -ForegroundColor Yellow
        return
    }
    $a = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object Status -EQ 'Up' | Select-Object -First 1
    if (-not $a) { Write-Host "`n   Активный адаптер не найден." -ForegroundColor Red; return }
    if ($Servers -and $Servers.Count) {
        Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $Servers -ErrorAction SilentlyContinue
        Write-Host "`n   DNS на '$($a.Name)' -> $($Servers -join ', ')" -ForegroundColor Green
    } else {
        Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ResetServerAddresses -ErrorAction SilentlyContinue
        Write-Host "`n   DNS на '$($a.Name)' -> автоматический (DHCP)" -ForegroundColor Green
    }
    ipconfig /flushdns | Out-Null
}

function Repair-Network {
    if (-not (Test-Admin)) {
        Write-Host "`n   Нужны права администратора — выйди и запусти [A]." -ForegroundColor Yellow
        return
    }
    Write-Host "`n   Сброс Winsock и стека TCP/IP..." -ForegroundColor DarkGray
    netsh winsock reset | Out-Host
    netsh int ip reset   | Out-Host
    ipconfig /flushdns   | Out-Null
    Write-Host "`n   Готово. Перезагрузи ПК, чтобы изменения вступили в силу." -ForegroundColor Green
}

function Show-AdapterInfo {
    Write-Box 'Сетевые адаптеры' 'Cyan'
    Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object Status -EQ 'Up' | ForEach-Object {
        $ip = (Get-NetIPAddress -InterfaceIndex $_.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1).IPAddress
        Write-Kv $_.Name "IP $ip   MAC $($_.MacAddress)   $($_.LinkSpeed)"
    }
}

# Строка отчёта Network Doctor: [OK]/[!!]/[~] + подпись + деталь.
function Write-DoctorLine {
    param([ValidateSet('ok', 'bad', 'warn')][string]$State, [string]$Label, [string]$Detail)
    $mark = @{ ok = '[OK]'; bad = '[!!]'; warn = '[~]' }[$State]
    $col = @{ ok = 'Green'; bad = 'Red'; warn = 'Yellow' }[$State]
    Write-Host ("   {0,-4} {1}" -f $mark, $Label) -ForegroundColor $col
    if ($Detail) { Write-Host "        $Detail" -ForegroundColor DarkGray }
}

# Пинг через .NET (одинаково в PS 5.1/7). Возвращает потери % и средний RTT.
function Test-Ping {
    param([string]$Target, [int]$Count = 4, [int]$TimeoutMs = 1000)
    $p = New-Object System.Net.NetworkInformation.Ping
    $sent = 0; $recv = 0; $rtts = @()
    for ($i = 0; $i -lt $Count; $i++) {
        $sent++
        try { $r = $p.Send($Target, $TimeoutMs); if ($r.Status -eq 'Success') { $recv++; $rtts += [int]$r.RoundtripTime } } catch { $null = $_ }
    }
    $loss = if ($sent) { [int](100 * ($sent - $recv) / $sent) } else { 100 }
    $avg = if ($rtts.Count) { [int](($rtts | Measure-Object -Average).Average) } else { $null }
    [pscustomobject]@{ Target = $Target; Sent = $sent; Recv = $recv; Loss = $loss; AvgMs = $avg }
}

# Network Doctor: батарея проверок «почему не работает сеть/интернет» + вердикт.
# Всё только читает (ping/DNS/конфиг) — ничего не меняет.
function Invoke-NetworkDoctor {
    Write-Box 'Network Doctor — диагностика сети' 'Cyan'
    $verdict = @()

    # 1) Физическая линия / адаптеры
    $ups = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object Status -eq 'Up')
    if ($ups.Count) {
        Write-DoctorLine ok 'Сетевой адаптер активен' (($ups | ForEach-Object { "$($_.Name) — $($_.LinkSpeed)" }) -join '; ')
    } else {
        Write-DoctorLine bad 'Нет активных адаптеров' 'Кабель не подключён или Wi-Fi выключен.'
        Write-Host ''; Write-Host '   → Нет физического подключения. Проверь кабель/адаптер/Wi-Fi.' -ForegroundColor Cyan
        return
    }

    # 2) IP-конфигурация (предпочитаем конфиг со шлюзом)
    $cfg = Get-NetIPConfiguration -ErrorAction SilentlyContinue |
        Where-Object { $_.IPv4Address } |
        Sort-Object { [bool]$_.IPv4DefaultGateway } -Descending | Select-Object -First 1
    $ip = $null; $gw = $null; $dns = @()
    if ($cfg) {
        $ip = [string]$cfg.IPv4Address.IPAddress
        $gw = [string]$cfg.IPv4DefaultGateway.NextHop
        $dns = @($cfg.DNSServer | Where-Object { $_.AddressFamily -eq 2 } | ForEach-Object { $_.ServerAddresses })
    }
    $ipDead = $false
    if (-not $ip) {
        Write-DoctorLine bad 'Нет IPv4-адреса' 'Адаптер активен, но адрес не назначен.'
        $verdict += 'Нет IP-адреса — DHCP не выдал. Проверь DHCP на роутере или задай статику.'
        $ipDead = $true
    } elseif ($ip -like '169.254.*') {
        Write-DoctorLine bad "APIPA-адрес $ip" 'DHCP не ответил — Windows назначил автоадрес 169.254.x.x.'
        $verdict += 'ПК не получил IP от DHCP. Проверь кабель до роутера / DHCP-сервер.'
        $ipDead = $true
    } else {
        Write-DoctorLine ok "IPv4-адрес: $ip" ("Шлюз: " + $(if ($gw) { $gw } else { 'нет' }) + "; DNS: " + $(if ($dns) { $dns -join ', ' } else { 'нет' }))
    }

    # 3) Шлюз
    $gwOk = $false
    if ($gw) {
        $g = Test-Ping -Target $gw -Count 4
        if ($g.Recv) {
            $gwOk = $true
            Write-DoctorLine ok "Шлюз $gw отвечает" ("потери $($g.Loss)%, задержка $($g.AvgMs) мс")
        } else {
            Write-DoctorLine bad "Шлюз $gw не отвечает" 'Роутер/локальная сеть недоступны.'
            $verdict += 'Шлюз недоступен — проблема в локальной сети или роутере (перезагрузи роутер, проверь кабель).'
        }
    } elseif (-not $ipDead) {
        Write-DoctorLine warn 'Шлюз по умолчанию не задан' 'Без шлюза нет выхода за пределы подсети.'
        $verdict += 'Нет шлюза по умолчанию — проверь настройки сети/DHCP.'
    }

    # 4) Интернет (ICMP до публичных адресов)
    $netOk = $false
    if (-not $ipDead) {
        $c = Test-Ping -Target '1.1.1.1' -Count 4
        if (-not $c.Recv) { $c = Test-Ping -Target '8.8.8.8' -Count 4 }
        if ($c.Recv) {
            $netOk = $true
            Write-DoctorLine ok "Интернет доступен ($($c.Target))" ("потери $($c.Loss)%, задержка $($c.AvgMs) мс")
            if ($c.Loss -ge 20) { Write-DoctorLine warn "Потери пакетов $($c.Loss)%" 'Связь нестабильна.'; $verdict += "Высокие потери ($($c.Loss)%) — нестабильный канал/Wi-Fi." }
        } else {
            Write-DoctorLine bad 'Интернет недоступен (ICMP)' 'Пинг до 1.1.1.1 и 8.8.8.8 не прошёл.'
            if ($gwOk) { $verdict += 'Локальная сеть работает, но нет выхода в интернет — проблема у провайдера/роутера (WAN).' }
        }
    }

    # 5) DNS-резолвинг
    if (-not $ipDead) {
        $dnsOk = $false
        try { $null = Resolve-DnsName -Name 'cloudflare.com' -Type A -QuickTimeout -ErrorAction Stop; $dnsOk = $true }
        catch { try { $null = [System.Net.Dns]::GetHostEntry('cloudflare.com'); $dnsOk = $true } catch { $dnsOk = $false } }
        if ($dnsOk) {
            Write-DoctorLine ok 'DNS-имена резолвятся' 'cloudflare.com → адрес получен.'
        } else {
            Write-DoctorLine bad 'DNS не резолвит имена' 'Имена сайтов не преобразуются в адреса.'
            if ($netOk) { $verdict += 'Интернет есть, но DNS не работает — смени DNS на 1.1.1.1 / 8.8.8.8 (раздел «Сетевые утилиты»).' }
        }
    }

    # 6) Внешний IP (доп. подтверждение полного доступа)
    if ($netOk) {
        $pub = try { (Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 6) } catch { $null }
        if ($pub) { Write-DoctorLine ok "Внешний IP: $pub" 'Полный доступ к интернету подтверждён.' }
    }

    # Вердикт
    Write-Host ''
    if ($verdict.Count) {
        Write-Host '   Итог:' -ForegroundColor Yellow
        $verdict | ForEach-Object { Write-Host "   → $_" -ForegroundColor Cyan }
    } else {
        Write-Host '   → Сеть работает нормально: адаптер, IP, шлюз, интернет и DNS в порядке.' -ForegroundColor Green
    }
}

# Ethr (Microsoft) — замер пропускной способности между двумя машинами
# (Windows↔Windows/Linux, в т.ч. ПК↔регистратор, два ПК через Wi-Fi-мост).
# С iperf3 НЕ совместим — это отдельный инструмент. Релиз — zip (только amd64),
# поэтому качаем+распаковываем в LOCALAPPDATA и запускаем в текущей консоли.
# Схема: на одной машине «Сервер», на второй «Клиент» на IP сервера.
function Invoke-Ethr {
    $url = 'https://github.com/microsoft/ethr/releases/download/v1.0.0/ethr_windows.zip'
    $dir = Join-Path $env:LOCALAPPDATA 'HHToolbox\Ethr'
    $exe = Get-ChildItem $dir -Recurse -Filter 'ethr.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $exe) {
        Write-Host "`n   Скачиваю Ethr..." -ForegroundColor Green
        try {
            $zip = Join-Path $env:TEMP 'ethr.zip'
            $wc = New-Object System.Net.WebClient
            $wc.Headers.Add('User-Agent', 'HHToolbox/1.0')
            try { $wc.DownloadFile($url, $zip) } finally { $wc.Dispose() }
            Expand-Archive -Path $zip -DestinationPath $dir -Force
            Remove-Item $zip -Force -ErrorAction SilentlyContinue
            $exe = Get-ChildItem $dir -Recurse -Filter 'ethr.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
        } catch { Write-Host "   Ошибка загрузки Ethr: $($_.Exception.Message)" -ForegroundColor Red; return }
    }
    if (-not $exe) { Write-Host "   Ethr не найден после распаковки (возможно, не x64)." -ForegroundColor Yellow; return }
    Write-Host ""
    Write-Host "   [1] " -NoNewline -ForegroundColor Green; Write-Host "Сервер — ждёт замеров (Ctrl+C — стоп)"
    Write-Host "   [2] " -NoNewline -ForegroundColor Green; Write-Host "Клиент — замер к IP сервера (10 сек)"
    Write-Host "   [0] " -NoNewline -ForegroundColor Red;   Write-Host "Назад"
    Write-Host ""
    switch ((Read-Host "  Выбор").Trim()) {
        '1' { Write-Host "   Сервер Ethr запущен. Пусти клиента со второй машины на IP этого ПК. Ctrl+C — остановить." -ForegroundColor Cyan; & $exe.FullName -s }
        '2' { $h = (Read-Host "   IP сервера Ethr").Trim(); if ($h) { & $exe.FullName -c $h } }
        default { return }
    }
}

function Show-NetworkMenu {
    do {
        Write-Box 'Сетевые утилиты' 'Cyan'
        Write-Host "   [1] " -NoNewline -ForegroundColor Green; Write-Host "Конфигурация сети (ipconfig /all)"
        Write-Host "   [2] " -NoNewline -ForegroundColor Green; Write-Host "Адаптеры: IP / MAC / скорость"
        Write-Host "   [3] " -NoNewline -ForegroundColor Green; Write-Host "Ping хоста"
        Write-Host "   [4] " -NoNewline -ForegroundColor Green; Write-Host "Трассировка (tracert)"
        Write-Host "   [5] " -NoNewline -ForegroundColor Green; Write-Host "Трассировка + потери на узлах (pathping)"
        Write-Host "   [6] " -NoNewline -ForegroundColor Green; Write-Host "Скорость между ПК (Ethr: сервер/клиент)"
        Write-Host "   [7] " -NoNewline -ForegroundColor Green; Write-Host "DNS -> Cloudflare (1.1.1.1)        [админ]"
        Write-Host "   [8] " -NoNewline -ForegroundColor Green; Write-Host "DNS -> Google (8.8.8.8)            [админ]"
        Write-Host "   [9] " -NoNewline -ForegroundColor Green; Write-Host "DNS -> автоматический (DHCP)       [админ]"
        Write-Host "  [10] " -NoNewline -ForegroundColor Green; Write-Host "Сброс сети (Winsock + TCP/IP)      [админ]"
        Write-Host "  [11] " -NoNewline -ForegroundColor Green; Write-Host "ONVIF-поиск камер (+ точный RTSP)"
        Write-Host "   [0] " -NoNewline -ForegroundColor Red;   Write-Host "Назад"
        Write-Host ""
        $c = (Read-Host "  Выбор").Trim()
        switch ($c) {
            '1' { ipconfig /all | Out-Host; Wait-Continue }
            '2' { Show-AdapterInfo; Wait-Continue }
            '3' { $h = Read-Host "   Хост или IP"; if ($h) { Test-Connection -ComputerName $h -Count 4 -ErrorAction SilentlyContinue | Format-Table -AutoSize | Out-Host }; Wait-Continue }
            '4' { $h = Read-Host "   Хост или IP"; if ($h) { tracert $h | Out-Host }; Wait-Continue }
            '5' { $h = Read-Host "   Хост или IP"; if ($h) { pathping -n $h | Out-Host }; Wait-Continue }
            '6' { Invoke-Ethr;                     Wait-Continue }
            '7' { Switch-Dns '1.1.1.1', '1.0.0.1'; Wait-Continue }
            '8' { Switch-Dns '8.8.8.8', '8.8.4.4'; Wait-Continue }
            '9' { Switch-Dns @();                  Wait-Continue }
            '10' { Repair-Network;                 Wait-Continue }
            '11' { Show-OnvifScan;                 Wait-Continue }
            '0' { return }
            default { Write-Host "`n  Неверный выбор." -ForegroundColor Yellow; Start-Sleep 1 }
        }
    } while ($true)
}

# =====================================================================
#  Калькуляторы для камер
# =====================================================================
function Read-Number {
    param([string]$Prompt, [double]$Default)
    $in = (Read-Host "   $Prompt [$Default]").Trim().Replace(',', '.')
    if ($in -eq '') { return $Default }
    $val = 0.0
    if ([double]::TryParse($in, [Globalization.NumberStyles]::Any, [Globalization.CultureInfo]::InvariantCulture, [ref]$val)) { return $val }
    Write-Host "   Не число — беру $Default" -ForegroundColor DarkYellow
    return $Default
}

function Read-NumberInRange {
    param([string]$Prompt, [double]$Default, [double]$Min, [double]$Max)
    while ($true) {
        $v = Read-Number $Prompt $Default
        if ($v -ge $Min -and $v -le $Max) { return $v }
        Write-Host ("   Допустимо {0}-{1} — повтори." -f $Min, $Max) -ForegroundColor DarkYellow
    }
}

function Read-Option {
    param([string]$Prompt, [string[]]$Options, [int]$DefaultIndex = 0)
    Write-Host "   $Prompt" -ForegroundColor Gray
    $line = ''
    for ($i = 0; $i -lt $Options.Count; $i++) {
        $line += ('[{0}] {1}   ' -f ($i + 1), $Options[$i])
        if (($i + 1) % 4 -eq 0) { Write-Host "    $line"; $line = '' }
    }
    if ($line -ne '') { Write-Host "    $line" }
    $in = (Read-Host ("   Выбор [{0}]" -f ($DefaultIndex + 1))).Trim()
    if ($in -eq '') { return $Options[$DefaultIndex] }
    $n = 0
    if ([int]::TryParse($in, [ref]$n) -and $n -ge 1 -and $n -le $Options.Count) { return $Options[$n - 1] }
    Write-Host "   Неверный выбор — беру $($Options[$DefaultIndex])" -ForegroundColor DarkYellow
    return $Options[$DefaultIndex]
}

# ---------------------------------------------------------------------
#  Движок калькулятора Dahua Disk & Bandwidth (Basic Mode).
#  Формулы сняты с официального калькулятора, а не подобраны:
#  dhtools.dahuasecurity.com/DiskBandwidthCalculator/#/basic
# ---------------------------------------------------------------------
$script:DahuaBase = [ordered]@{      # базовый битрейт по разрешению, Kbps
    'D1' = 1024; '720P' = 2048; '960P' = 2048; '1080P' = 4096; '3MP' = 4096; '4MP' = 5120
    '5MP' = 6144; '6MP' = 6144; '8MP' = 8192; '9MP' = 8192; '12MP' = 12288
}
$script:DahuaMin = @{                # минимальный битрейт по разрешению, Kbps
    'D1' = 128; '720P' = 384; '960P' = 384; '1080P' = 384; '3MP' = 640; '4MP' = 768
    '5MP' = 1024; '6MP' = 1152; '8MP' = 1536; '9MP' = 1536; '12MP' = 2304
}

function Get-DahuaBitRate {
    param(
        [string]$Resolution,
        [double]$FrameRate,
        [string]$VideoStandard = 'PAL',
        [string]$Compression   = 'H.264',
        [double]$Environment   = 0.5
    )
    $base = $script:DahuaBase[$Resolution]
    if (-not $base) { return 0 }

    $n = if ($VideoStandard -eq 'NTSC') { 30 } else { 25 }   # опорная частота стандарта
    $s = $FrameRate
    if ($Resolution -in @('D1', 'VGA', 'CIF')) { $s = [math]::Min([double]$FrameRate, [double]$n) }

    $u = [math]::Pow(0.8, 1 / ($n - 1))
    $m = $base / 6.4                                          # 6.4 = 8 * 0.8
    $f = 20 * $m / (9 + 2 * $n)
    $g = $f / 10

    if ($s -ge 25 -and $s -le 30) {
        $b = $f / 2 + $g * $n - $g / 2
        $d = 0.8                                              # == u^(n-1)
    } else {
        $b = $f / 2 + $g * $s - $g / 2
        $d = [math]::Pow($u, $s - 1)
    }
    $m = 8 * $b * $d

    switch ($Compression) {
        'H.265'       { $m = $m / 2 }
        'SmartH.264+' { $m = $m * $Environment }
        'SmartH.265+' { $m = $m / 2 * $Environment }
    }
    # округление вверх до кратного 256 — оригинал делает (m + 255) & ~255
    return [int](([int][math]::Truncate($m) + 255) -band -256)
}

function Get-DahuaStorageKB {
    param([double]$BitRateKbps, [double]$HoursPerDay, [double]$Days)
    return $BitRateKbps * $HoursPerDay * $Days * 3600 / 8 / 0.9   # 0.9 — заложенный Dahua запас 10%
}

function Get-DahuaDays {
    param([double]$BitRateKbps, [double]$HoursPerDay, [double]$DiskKB)
    if ($BitRateKbps -le 0 -or $HoursPerDay -le 0) { return 0 }
    return [int][math]::Floor($DiskKB * 0.9 * 8 / $BitRateKbps / 3600 / $HoursPerDay)
}

function Format-DahuaSize {
    # Единицы как на сайте: деление на 1024 и округление вверх до 0.1.
    param([double]$Value, [switch]$Bandwidth)
    $units = if ($Bandwidth) { @('Kbps', 'Mbps', 'Gbps', 'Tbps', 'Pbps', 'Ebps') }
             else            { @('KB', 'MB', 'GB', 'TB', 'PB', 'EB') }
    $i = 0
    while ($Value -gt 1024 -and $i -lt 5) { $Value = $Value / 1024; $i++ }
    $v = [math]::Ceiling($Value * 10) / 10
    return ([string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0:0.#} {1}', $v, $units[$i]))
}

function Show-StorageCalc {
    Write-Box 'Калькулятор диска Dahua (Basic)' 'Cyan'

    $channels = [int](Read-NumberInRange 'Кол-во каналов' 1 1 1024)
    $std      = Read-Option 'Стандарт:'   @('PAL', 'NTSC') 0
    $res      = Read-Option 'Разрешение:' @($script:DahuaBase.Keys) 3
    $codec    = Read-Option 'Кодек:'      @('H.264', 'H.265', 'SmartH.264+', 'SmartH.265+') 1

    $envFactor = 0.5
    if ($codec -like 'Smart*') {                     # на прочие кодеки сцена не влияет
        $envName   = Read-Option 'Сцена (environment):' @('Low', 'Medium', 'High') 1
        $envFactor = @{ 'Low' = 0.25; 'Medium' = 0.5; 'High' = 1.0 }[$envName]
    }

    $stdFps = if ($std -eq 'NTSC') { 30 } else { 25 }
    $fps    = [int](Read-NumberInRange 'Кадров в секунду' $stdFps 1 60)

    $auto = Get-DahuaBitRate -Resolution $res -FrameRate $fps -VideoStandard $std `
                             -Compression $codec -Environment $envFactor
    Write-Host ("   Расчётный битрейт: {0} Kbps" -f $auto) -ForegroundColor DarkGray
    $kbps = [int](Read-NumberInRange 'Битрейт, Kbps (Enter — принять)' $auto 1 65536)
    $min  = $script:DahuaMin[$res]
    if ($kbps -lt $min) {
        Write-Host ("   Ниже минимума Dahua для {0} ({1} Kbps) — считаю как есть." -f $res, $min) -ForegroundColor Yellow
    }

    $hours = Read-NumberInRange 'Часов записи в сутки' 24 1 24
    $sum   = [double]$kbps * $channels               # суммарный битрейт всех каналов = Bandwidth

    Write-Host "`n   Что посчитать:" -ForegroundColor Gray
    Write-Host "    [1] Объём диска на N дней   [по умолч.]"
    Write-Host "    [2] На сколько дней хватит диска"
    $mode = (Read-Host "   Выбор [1]").Trim()

    if ($mode -eq '2') {
        $unit   = Read-Option 'Единица объёма:' @('TB', 'GB') 0
        $size   = Read-NumberInRange "Объём диска, $unit" 4 0.1 100000
        $diskKB = if ($unit -eq 'TB') { $size * 1024 * 1024 * 1024 } else { $size * 1024 * 1024 }
        $result = '{0} Days' -f (Get-DahuaDays -BitRateKbps $sum -HoursPerDay $hours -DiskKB $diskKB)
        $label  = 'Storage Time'
    } else {
        $days   = Read-NumberInRange 'Срок хранения, дней' 30 1 3650
        $result = Format-DahuaSize (Get-DahuaStorageKB -BitRateKbps $sum -HoursPerDay $hours -Days $days)
        $label  = 'Required Disk Space'
    }

    Write-Host ""
    Write-Kv 'Channels'  ([string]$channels)                    21
    Write-Kv 'Bandwidth' (Format-DahuaSize $sum -Bandwidth)     21
    Write-Kv $label      $result                                21
    Write-Kv 'Параметры' ("{0}, {1}, {2}, {3} fps, {4} Kbps/канал, {5} ч/сутки" -f
                          $res, $codec, $std, $fps, $kbps, $hours) 21
    Write-Host "`n   Объём — без учёта RAID: покупаемая ёмкость должна быть больше." -ForegroundColor DarkGray
    Write-Host "   Формулы и запас 10% — как в калькуляторе Dahua." -ForegroundColor DarkGray
}

# =====================================================================
#  Утилиты: WinUtil / Win11Debloat / Sophia
# =====================================================================
# Скачать (если нужно), распаковать и запустить SophiApp — портейбл-GUI debloat.
# Всегда берём последний релиз (GitHub /latest/download/). Кэш в %LOCALAPPDATA%.
function Invoke-SophiApp {
    $dir = Join-Path $env:LOCALAPPDATA 'HHToolbox\SophiApp'
    $exe = Get-ChildItem $dir -Recurse -Filter 'SophiApp.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $exe) {
        Write-Host "`n   Скачиваю SophiApp..." -ForegroundColor Green
        try {
            $zip = Join-Path $env:TEMP 'sophiapp.zip'
            $wc = New-Object System.Net.WebClient
            try { $wc.DownloadFile('https://github.com/Sophia-Community/SophiApp/releases/latest/download/SophiApp.zip', $zip) } finally { $wc.Dispose() }
            Expand-Archive -Path $zip -DestinationPath $dir -Force
            Remove-Item $zip -Force -ErrorAction SilentlyContinue
            $exe = Get-ChildItem $dir -Recurse -Filter 'SophiApp.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
        } catch { Write-Host "   Ошибка загрузки SophiApp: $($_.Exception.Message)" -ForegroundColor Red; return }
    }
    if ($exe) { Write-Host "   Запускаю SophiApp..." -ForegroundColor Cyan; Start-Process $exe.FullName }
    else { Write-Host "   SophiApp.exe не найден после распаковки." -ForegroundColor Yellow }
}

function Show-UtilityMenu {
    do {
        Write-Box 'Утилиты: debloat и твики' 'Magenta'
        Write-Host "   [1] " -NoNewline -ForegroundColor Green; Write-Host "WinUtil (Chris Titus)"
        Write-Host "   [2] " -NoNewline -ForegroundColor Green; Write-Host "Win11Debloat (Raphire)"
        Write-Host "   [3] " -NoNewline -ForegroundColor Green; Write-Host "SophiApp (GUI, галочки)"
        Write-Host "   [0] " -NoNewline -ForegroundColor Red;   Write-Host "Назад"
        Write-Host ""
        switch ((Read-Host "  Выбор").Trim()) {
            '1' { Invoke-Remote 'https://christitus.com/win'; Wait-Continue }
            '2' { Invoke-Remote 'https://debloat.raphi.re/';  Wait-Continue }
            '3' { Invoke-SophiApp; Wait-Continue }
            '0' { return }
            default { Write-Host "`n  Неверный выбор." -ForegroundColor Yellow; Start-Sleep 1 }
        }
    } while ($true)
}

# =====================================================================
#  Проверка и восстановление системных файлов (DISM + SFC)
# =====================================================================
function Repair-System {
    Write-Box 'Проверка и восстановление системы' 'Yellow'
    if (-not (Test-Admin)) {
        Write-Host "   Требуются права администратора — выйди и запусти [A]." -ForegroundColor Yellow
        return
    }
    Write-Host "   Будут запущены DISM /RestoreHealth и sfc /scannow." -ForegroundColor Gray
    Write-Host "   Может занять 10-30 минут, нужен интернет. Не закрывай окно.`n" -ForegroundColor Gray
    if ((Read-Host "   Начать? (y/n)").Trim().ToLower() -ne 'y') { return }

    Write-Host "`n   [1/2] DISM /Online /Cleanup-Image /RestoreHealth ..." -ForegroundColor Cyan
    DISM /Online /Cleanup-Image /RestoreHealth
    Write-Host "`n   [2/2] sfc /scannow ..." -ForegroundColor Cyan
    sfc /scannow
    Write-Host "`n   Готово. Если остались ошибки — перезагрузи ПК и запусти повторно." -ForegroundColor Green
}

# =====================================================================
#  Проверка на вирусы / трояны / майнеры
# =====================================================================
# Встроенный Defender: обновить сигнатуры и просканировать в отдельной консоли
# от админа (виден прогресс). ScanType 1 = быстрый, 2 = полный.
function Invoke-DefenderScan {
    param([ValidateSet('Quick', 'Full')][string]$Type = 'Quick')
    $mp = Join-Path $env:ProgramFiles 'Windows Defender\MpCmdRun.exe'
    if (-not (Test-Path $mp)) { Write-Host "   MpCmdRun.exe не найден (Defender отключён?)." -ForegroundColor Yellow; return }
    $st = if ($Type -eq 'Full') { '2' } else { '1' }
    Write-Host "`n   Запускаю $Type-скан Defender в отдельной консоли (от админа)..." -ForegroundColor Cyan
    # Путь и ScanType встраиваем прямо в команду: elevated-консоль (RunAs) НЕ
    # наследует окружение родителя, поэтому env-переменные там пустые. Путь
    # системный, ScanType — цифра, инъекции нет.
    $inner = @"
`$ErrorActionPreference = 'Continue'
`$mp = '$mp'
Write-Host 'Windows Defender: обновляю сигнатуры...' -ForegroundColor Cyan
& `$mp -SignatureUpdate
Write-Host 'Сканирование (ScanType $st)...' -ForegroundColor Cyan
& `$mp -Scan -ScanType $st
Write-Host ''; Write-Host 'Готово. Окно можно закрыть.' -ForegroundColor Green
"@
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($inner))
    Start-Process powershell -Verb RunAs -ArgumentList @('-NoExit', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $enc)
}

# Скачать СВЕЖИЙ портейбл-сканер и запустить (сам запросит права админа).
# Всегда качаем заново — у сканеров важны свежие сигнатуры.
function Invoke-SecurityTool {
    param([string]$Url, [string]$Name)
    $dir = Join-Path $env:LOCALAPPDATA 'HHToolbox\Security'
    $exe = Join-Path $dir $Name
    Write-Host "`n   Скачиваю $Name (свежая версия, может быть большим)..." -ForegroundColor Green
    try {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $wc = New-Object System.Net.WebClient
        try { $wc.DownloadFile($Url, $exe) } finally { $wc.Dispose() }
    } catch { Write-Host "   Ошибка загрузки: $($_.Exception.Message)" -ForegroundColor Red; return }
    Write-Host "   Запускаю $Name (запросит права администратора)..." -ForegroundColor Cyan
    Start-Process $exe
}

# Триаж: ищем НЕСОСТЫКОВКИ, а не сигнатуры.
# Зачем это нужно, когда выше уже пять сканеров. Реальный случай (16.08.2026,
# ноутбук ресепшена): Defender 11 раз подряд ловил NetSupport RAT, а рядом
# спокойно работал второй загрузчик — переименованный апдейтер Notepad++
# (GUP.exe с валидной подписью), который грузил из своей папки подменённую
# libcurl.dll. Хост подписан честно, поэтому его пропустили и Defender при
# прицельном скане обеих папок, и KVRT. Нашёлся он по расхождению: подпись
# выдана Notepad++, а метаданные соседней DLL врали «IBM Corporation», при
# subject сертификата «Dell Technologies, O=Morgan Stanley».
# Сканер ищет известное. Триаж ищет то, что не сходится.
function Invoke-Triage {
    Write-Box 'Триаж: что не сходится' 'Yellow'
    if (-not (Test-Admin)) {
        Write-Host "   Требуются права администратора — выйди и запусти [A]." -ForegroundColor Yellow
        return
    }
    Write-Host "   Ничего не удаляю и не качаю — только смотрю.`n" -ForegroundColor Gray
    $hits = 0
    # Доверенные корни. Кавычки учитываем намеренно: у служб PathName приходит
    # как "C:\Program Files\...\x.exe" /svc, и якорь ^C: без ?" не срабатывает —
    # тогда в отчёт валятся все шестьдесят легальных служб машины.
    # C:\Windows доверяем только начиная с подпапки: сам корень C:\Windows —
    # любимое место для маскировки (там лежал System32NetworkNet.exe).
    $trusted = '(?i)^"?(C:\\Windows\\[^\\]+\\|C:\\Program Files)'
    $noise   = '(?i)\\WindowsApps\\|\\Windows Defender\\Platform\\'

    # Смысл проверки: не решить за человека, а сжать стог сена. На рабочей
    # станции клиента отсюда выходит 3-10 строк, и обе находки 16.08.2026
    # были бы в этом списке — %APPDATA%\NetSupport\Service.exe и
    # C:\ProgramData\ServicesFolder\...\*.databas. Подпись печатаем рядом, но
    # валидная подпись не оправдывает файл со случайным именем в ProgramData:
    # тот загрузчик был честно подписан Notepad++, потому что это и был
    # переименованный GUP.exe.
    Write-Host "   [1/5] Процессы из нестандартных папок" -ForegroundColor Cyan
    $files = New-Object System.Collections.ArrayList
    Get-Process | Where-Object { $_.Path -and $_.Path -notmatch $trusted -and $_.Path -notmatch $noise } |
        Sort-Object Path -Unique | ForEach-Object {
            $sig  = Get-AuthenticodeSignature -FilePath $_.Path -ErrorAction SilentlyContinue
            $item = Get-Item $_.Path -ErrorAction SilentlyContinue
            $note = ''
            # ponytail: грубое сравнение по первому слову компании. Работает
            # только здесь, в пользовательских папках; в Program Files оно шумит
            # (Obsidian подписан Dynalist, Parsec — Unity Technologies) и потому
            # туда не заходит. Начнёт шуметь у клиента — вести список исключений.
            $co = $item.VersionInfo.CompanyName
            if ($sig.Status -eq 'Valid' -and $co) {
                $word = ($co -split '[ ,\.]')[0]
                if ($word.Length -gt 3 -and $sig.SignerCertificate.Subject -notmatch [regex]::Escape($word)) {
                    $note = "  ← подписал не тот, кто в метаданных ($co)"
                }
            }
            # Три признака, по которым решение принимается без антивируса.
            # Zone.Identifier — альтернативный поток NTFS: браузер пишет туда
            # адрес, откуда файл скачан. Если там сайт, которого никто не
            # открывал, разговор окончен. Дата создания говорит не меньше:
            # оба вредоноса 16.08.2026 появились за три дня до разбора.
            # CN режем регуляркой, а не split по запятой: у части издателей имя
            # само содержит запятую и берётся в кавычки — CN="Anthropic, PBC".
            # Наивный split оставлял в отчёте обрубок «"Anthropic».
            $cn = 'нет подписи'
            if ($sig.SignerCertificate) {
                $m = [regex]::Match($sig.SignerCertificate.Subject, 'CN=(?:"(?<q>[^"]*)"|(?<p>[^,]*))')
                $cn = if ($m.Groups['q'].Success) { $m.Groups['q'].Value } else { $m.Groups['p'].Value }
            }
            $zone = (Get-Content $_.Path -Stream Zone.Identifier -ErrorAction SilentlyContinue |
                     Select-String '^(HostUrl|ReferrerUrl)=' | Select-Object -First 1) -replace '^\w+=', ''
            # Ссылки со свежими подписями (Canva, S3 и подобные) бывают по 400
            # символов: в консоли режем, в HTML-отчёт кладём целиком.
            $src = if (-not $zone) { '—' } elseif ($zone.Length -gt 90) { $zone.Substring(0, 90) + '…' } else { $zone }

            $n = $files.Add([PSCustomObject]@{
                Path = $_.Path; Status = [string]$sig.Status; Signer = $cn
                Created = $item.CreationTime; Source = $zone; Note = $note
            }) + 1
            $color = if ($sig.Status -eq 'Valid' -and -not $note) { 'Gray' } else { 'Red' }
            Write-Host ("       {0,2}) [{1}] {2}{3}" -f $n, $sig.Status, $_.Path, $note) -ForegroundColor $color
            Write-Host ("           создан {0:dd.MM.yyyy} · {1} · источник: {2}" -f $item.CreationTime, $cn, $src) -ForegroundColor DarkGray
            $hits++
        }

    # Процесс виден в списке, но отсутствует в WMI — так вело себя ровно то,
    # что мы искали. Само по себе не приговор, но повод посмотреть вручную.
    Write-Host "   [2/5] Процессы, невидимые для WMI" -ForegroundColor Cyan
    $wmiIds = (Get-CimInstance Win32_Process).ProcessId
    Get-Process | Where-Object { $_.Id -notin $wmiIds -and $_.Id -gt 4 } |
        ForEach-Object { Write-Host "       PID $($_.Id)  $($_.ProcessName)" -ForegroundColor Red; $hits++ }

    Write-Host "   [3/5] Каналы внедрения в чужие процессы" -ForegroundColor Cyan
    foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows',
                   'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows') {
        $v = (Get-ItemProperty $k -ErrorAction SilentlyContinue).AppInit_DLLs
        if ($v) { Write-Host "       AppInit_DLLs = $v" -ForegroundColor Red; $hits++ }
    }
    if (Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\AppCertDlls') {
        Write-Host "       AppCertDlls присутствует — грузится в каждый новый процесс" -ForegroundColor Red; $hits++
    }
    foreach ($base in 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options',
                      'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Image File Execution Options') {
        Get-ChildItem $base -ErrorAction SilentlyContinue | ForEach-Object {
            $v = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
            if ($v.Debugger -or $v.VerifierDlls) {
                Write-Host "       IFEO $($_.PSChildName): Debugger=$($v.Debugger) VerifierDlls=$($v.VerifierDlls)" -ForegroundColor Red; $hits++
            }
        }
    }
    foreach ($scope in 'Machine', 'User') {
        [Environment]::GetEnvironmentVariables($scope).GetEnumerator() |
            Where-Object { $_.Name -match 'COR_PROFILER|CORECLR_PROFILER' } |
            ForEach-Object { Write-Host "       $scope $($_.Name) = $($_.Value)" -ForegroundColor Red; $hits++ }
    }

    # Путь до исполняемого файла приходит в трёх видах: в кавычках с аргументами
    # ("C:\...\x.exe" /svc), через переменные (%windir%\system32\defrag.exe) и в
    # формате 8.3 (C:\PROGRA~1\...). Без нормализации мимо фильтра проходят все
    # три, и отчёт забивают семь десятков штатных задач Windows.
    function Test-Suspicious ([string]$Path) {
        if (-not $Path) { return $false }
        $p = [Environment]::ExpandEnvironmentVariables($Path) -replace '^"([^"]*)".*', '$1'
        $p = $p -replace '(?i)PROGRA~1', 'Program Files' -replace '(?i)PROGRA~2', 'Program Files (x86)'
        return ($p -notmatch $trusted -and $p -notmatch $noise)
    }

    Write-Host "   [4/5] Автозапуск и службы из нестандартных папок" -ForegroundColor Cyan
    # Записи из папки «Автозагрузка» приходят одним именем ярлыка, без пути —
    # их оставляем как есть: именно так выглядел NetSupport.lnk, вторая точка
    # закрепления, которую мы нашли уже после первой «чистки».
    Get-CimInstance Win32_StartupCommand | Where-Object { Test-Suspicious $_.Command } |
        Sort-Object Command -Unique |
        ForEach-Object { Write-Host "       автозапуск $($_.Name): $($_.Command)" -ForegroundColor Yellow; $hits++ }
    Get-CimInstance Win32_Service | Where-Object { Test-Suspicious $_.PathName } |
        ForEach-Object { Write-Host "       служба $($_.Name): $($_.PathName)" -ForegroundColor Yellow; $hits++ }
    Get-ScheduledTask -ErrorAction SilentlyContinue |
        Where-Object { $_.State -ne 'Disabled' -and (Test-Suspicious ($_.Actions.Execute -join ' ')) } |
        ForEach-Object { Write-Host "       задача $($_.TaskPath)$($_.TaskName): $($_.Actions.Execute -join '; ')" -ForegroundColor Yellow; $hits++ }

    # «Faulting module name: unknown» означает выполнение кода в памяти, которой
    # не соответствует ни один загруженный модуль. Обычно это внедрение, и именно
    # эта строка вывела на загрузчик, когда Office падал, а сам был исправен.
    Write-Host "   [5/5] Падения с внедрением кода (7 дней)" -ForegroundColor Cyan
    Get-WinEvent -LogName Application -MaxEvents 400 -ErrorAction SilentlyContinue |
        Where-Object { $_.Id -eq 1000 -and $_.TimeCreated -gt (Get-Date).AddDays(-7) -and $_.Message -match 'module name: unknown' } |
        Select-Object -First 8 |
        ForEach-Object {
            $app = ([regex]::Match($_.Message, 'application name: (\S+)')).Groups[1].Value
            Write-Host "       $($_.TimeCreated)  $app" -ForegroundColor Yellow; $hits++
        }

    Write-Host ""
    if ($hits -eq 0) {
        Write-Host "   Несостыковок не найдено." -ForegroundColor Green
        Write-Log 'Триаж: чисто'
        return
    }
    Write-Host "   Отмечено пунктов: $hits" -ForegroundColor Yellow
    Write-Host "   Это не приговор — часть окажется своим софтом." -ForegroundColor Gray
    Write-Log "Триаж: отмечено пунктов $hits"

    # Окончательный ответ «вирус или нет» даёт VirusTotal: 70+ движков по хешу,
    # ключ API не нужен, файл никуда не загружается — уходит только SHA256.
    #
    # Отчёт делаем HTML-файлом, а НЕ вопросом «введи номер» в консоли: в GUI
    # Read-Host подменён на модальное окно ввода, и оно перекрывает ровно тот
    # список, по которому надо выбирать. В браузере список листается, ссылки
    # кликаются, а файл заодно годится как акт на объекте — кладём его рядом
    # с HHToolbox.log, в профиль пользователя.
    if ($files.Count -eq 0) { return }
    Write-Host ""
    Write-Host "   Считаю SHA256 для отчёта ($($files.Count) файлов)..." -ForegroundColor Cyan
    $esc = { param($s) ([string]$s).Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;') }
    $rows = foreach ($it in $files) {
        $sha = try { (Get-FileHash -Path $it.Path -Algorithm SHA256 -ErrorAction Stop).Hash } catch { '' }
        $vt  = if ($sha) { "<a href=""https://www.virustotal.com/gui/file/$sha"" target=""_blank"">проверить</a>" } else { 'нет доступа к файлу' }
        $bad = if ($it.Status -ne 'Valid' -or $it.Note) { ' class="bad"' } else { '' }
        $srcCell = if ($it.Source) { "<a href=""$(& $esc $it.Source)"" target=""_blank"">$(& $esc $it.Source)</a>" } else { '—' }
        "<tr$bad><td>$(& $esc $it.Path)$(& $esc $it.Note)</td><td>$(& $esc $it.Status)</td><td>$(& $esc $it.Signer)</td><td>$('{0:dd.MM.yyyy}' -f $it.Created)</td><td class=""src"">$srcCell</td><td class=""h"">$sha</td><td>$vt</td></tr>"
    }
    $html = @"
<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><title>Триаж — $env:COMPUTERNAME</title>
<style>
 body{background:#1e1e1e;color:#ddd;font:14px/1.5 "Segoe UI",sans-serif;margin:24px}
 h1{font-size:20px;margin:0 0 4px} p.sub{color:#888;margin:0 0 20px}
 table{border-collapse:collapse;width:100%} th,td{padding:7px 10px;border-bottom:1px solid #333;text-align:left;vertical-align:top}
 th{color:#8ab4f8;font-weight:600;white-space:nowrap} tr.bad td{background:#2b1d1d}
 td.h{font:12px Consolas,monospace;color:#888;word-break:break-all} td.src{max-width:340px;word-break:break-all}
 a{color:#8ab4f8} .note{color:#888;margin-top:18px}
</style></head><body>
<h1>Триаж: процессы из нестандартных папок</h1>
<p class="sub">$env:COMPUTERNAME · $(Get-Date -Format 'dd.MM.yyyy HH:mm') · отмечено пунктов всего: $hits</p>
<table><tr><th>Файл</th><th>Подпись</th><th>Издатель</th><th>Создан</th><th>Источник</th><th>SHA256</th><th>VirusTotal</th></tr>
$($rows -join "`n")
</table>
<p class="note">Ссылка отправляет на VirusTotal только хеш — сам файл никуда не загружается.<br>
Красным отмечены строки без действительной подписи или с расхождением издателя и метаданных. Это не приговор: смотри дату создания и источник.</p>
</body></html>
"@
    $report = Join-Path $env:USERPROFILE 'HHToolbox-triage.html'
    try {
        $html | Out-File -FilePath $report -Encoding utf8 -ErrorAction Stop
        Write-Host "   Отчёт: $report" -ForegroundColor Green
        Write-Log "Триаж: отчёт $report"
        Start-Process $report
    } catch {
        Write-Host "   Не удалось записать отчёт: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

function Show-SecurityScan {
    do {
        Write-Box 'Проверка на вирусы / майнеры' 'Yellow'
        Write-Host "   [1] " -NoNewline -ForegroundColor Green; Write-Host "Defender — быстрый скан (встроен)"
        Write-Host "   [2] " -NoNewline -ForegroundColor Green; Write-Host "Defender — полный скан (встроен)"
        Write-Host "   [3] " -NoNewline -ForegroundColor Green; Write-Host "KVRT — Kaspersky Virus Removal Tool"
        Write-Host "   [4] " -NoNewline -ForegroundColor Green; Write-Host "Emsisoft Emergency Kit"
        Write-Host "   [5] " -NoNewline -ForegroundColor Green; Write-Host "AdwCleaner — реклама/PUP/тулбары"
        Write-Host "   [6] " -NoNewline -ForegroundColor Green; Write-Host "Dr.Web CureIt! (сайт)"
        Write-Host "   [7] " -NoNewline -ForegroundColor Green; Write-Host "Триаж — искать то, что сканеры не видят"
        Write-Host "   [0] " -NoNewline -ForegroundColor Red;   Write-Host "Назад"
        Write-Host ""
        switch ((Read-Host "  Выбор").Trim()) {
            '1' { Invoke-DefenderScan -Type Quick; Wait-Continue }
            '2' { Invoke-DefenderScan -Type Full;  Wait-Continue }
            '3' { Invoke-SecurityTool 'https://devbuilds.s.kaspersky-labs.com/devbuilds/KVRT/latest/full/KVRT.exe' 'KVRT.exe'; Wait-Continue }
            '4' { Invoke-SecurityTool 'https://dl.emsisoft.com/EmsisoftEmergencyKit.exe' 'EmsisoftEmergencyKit.exe'; Wait-Continue }
            '5' { Invoke-SecurityTool 'https://downloads.malwarebytes.com/file/adwcleaner' 'AdwCleaner.exe'; Wait-Continue }
            '6' { Start-Process 'https://free.drweb.com/cureit/'; Wait-Continue }
            '7' { Invoke-Triage; Wait-Continue }
            '0' { return }
            default { Write-Host "`n  Неверный выбор." -ForegroundColor Yellow; Start-Sleep 1 }
        }
    } while ($true)
}

function Invoke-WingetUpgrade {
    if (Confirm-Winget) {
        Write-Host "`n   Обновление всего установленного софта..." -ForegroundColor Green
        winget upgrade --all --include-unknown --accept-package-agreements --accept-source-agreements
    } else { Write-Host "`n   winget не найден." -ForegroundColor Yellow }
}

# =====================================================================
#  ГЛАВНОЕ МЕНЮ — описание данными. Добавить пункт = одна строка ниже;
#  номера проставляются автоматически, перенумерация не нужна.
#  Поля: Section — заголовок; Label + Action — пункт; Admin=$true — нужен
#  админ (предложит перезапуск); Color — цвет номера.
# =====================================================================
# =====================================================================
#  Сканер сети — найти устройства в подсети (IP / MAC / вендор / имя).
#  Вендор определяется по OUI (первые 3 байта MAC). Таблица — подборка под
#  CCTV/сети (Dahua, Hikvision, Uniview, Axis, TP-Link, MikroTik, Ubiquiti,
#  виртуалки), не полная база IEEE: неизвестный бренд покажет «—».
# =====================================================================
$script:OuiVendors = @{
    '3C:EF:8C' = 'Dahua'; '90:02:A9' = 'Dahua'; 'E0:50:8B' = 'Dahua'; 'BC:32:5F' = 'Dahua'; '4C:11:BF' = 'Dahua'
    '08:ED:ED' = 'Dahua'; '14:A7:8B' = 'Dahua'; 'A0:BD:1D' = 'Dahua'; '38:AF:29' = 'Dahua'; '24:52:6A' = 'Dahua'
    '44:19:B6' = 'Hikvision'; '4C:BD:8F' = 'Hikvision'; '28:57:BE' = 'Hikvision'; 'C0:56:E3' = 'Hikvision'
    'BC:AD:28' = 'Hikvision'; '54:C4:15' = 'Hikvision'; 'A4:14:37' = 'Hikvision'; '18:80:25' = 'Hikvision'
    '58:03:FB' = 'Hikvision'; 'E0:BA:AD' = 'Hikvision'; '24:28:FD' = 'Hikvision'
    '48:EA:63' = 'Uniview'
    '00:40:8C' = 'Axis'; 'AC:CC:8E' = 'Axis'; 'B8:A4:4F' = 'Axis'
    '50:C7:BF' = 'TP-Link'; 'F4:F2:6D' = 'TP-Link'; '14:CC:20' = 'TP-Link'; 'EC:08:6B' = 'TP-Link'
    '4C:5E:0C' = 'MikroTik'; '64:D1:54' = 'MikroTik'; 'CC:2D:E0' = 'MikroTik'; '48:8F:5A' = 'MikroTik'; 'DC:2C:6E' = 'MikroTik'
    '24:A4:3C' = 'Ubiquiti'; '44:D9:E7' = 'Ubiquiti'; '78:8A:20' = 'Ubiquiti'; 'FC:EC:DA' = 'Ubiquiti'; 'E0:63:DA' = 'Ubiquiti'
    '00:1B:21' = 'Intel'; '3C:FD:FE' = 'Intel'; 'A0:36:9F' = 'Intel'; '00:E0:4C' = 'Realtek'
    '00:0C:29' = 'VMware'; '00:50:56' = 'VMware'; '00:05:69' = 'VMware'; '00:15:5D' = 'Hyper-V'; '52:54:00' = 'QEMU/KVM'
}
# Полная база OUI (Wireshark manuf): скачивается один раз, кэш в %LOCALAPPDATA%,
# обновляется раз в 30 дней и парсится в память при первом обращении. Поддержаны
# блоки MA-L/MA-M/MA-S (маски /24, /28, /36). Нет интернета/файла — вернём пустую
# базу, и Get-MacVendor уйдёт на встроенную таблицу. Одна попытка загрузки за сеанс.
$script:OuiDb = $null
function Get-OuiDatabase {
    param([switch]$Force)
    $file = Join-Path (Join-Path $env:LOCALAPPDATA 'HHToolbox') 'manuf.txt'
    if ($Force) {
        try { if (Test-Path $file) { Remove-Item $file -Force -ErrorAction SilentlyContinue } } catch { $null = $_ }
        $script:OuiDb = $null
    }
    if ($null -ne $script:OuiDb) { return $script:OuiDb }
    $script:OuiDb = @{ Oui24 = @{}; Fine = @{} }   # непустой маркер => повторно за сеанс не качаем
    try {
        $stale = (-not (Test-Path $file)) -or (((Get-Date) - (Get-Item $file).LastWriteTime).TotalDays -gt 30)
        if ($stale) {
            New-Item -ItemType Directory -Force -Path (Split-Path $file -Parent) | Out-Null
            $oldPP = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'
            try { Invoke-WebRequest -Uri 'https://www.wireshark.org/download/automated/data/manuf' -OutFile $file -TimeoutSec 20 -UseBasicParsing }
            finally { $ProgressPreference = $oldPP }
        }
        if (Test-Path $file) {
            foreach ($line in [IO.File]::ReadAllLines($file)) {
                if (-not $line -or $line[0] -eq '#') { continue }
                $p = $line -split "`t"
                if ($p.Count -lt 2 -or -not $p[1]) { continue }
                $name = if ($p.Count -ge 3 -and $p[2]) { $p[2].Trim() } else { $p[1].Trim() }
                $bits = 24
                if ($p[0] -match '/(\d+)\s*$') { $bits = [int]$Matches[1] }
                $hex = ((($p[0] -replace '/.*$', '') -replace '[:.\-]', '')).ToUpper()
                if ($hex.Length -lt 6) { continue }
                $grp = $hex.Substring(0, 6)
                if ($bits -le 24) {
                    $script:OuiDb.Oui24[$grp] = $name
                } else {
                    $nib = [int][math]::Floor($bits / 4)
                    if ($hex.Length -lt $nib) { continue }
                    if (-not $script:OuiDb.Fine.ContainsKey($grp)) { $script:OuiDb.Fine[$grp] = New-Object System.Collections.Generic.List[object] }
                    $script:OuiDb.Fine[$grp].Add([pscustomobject]@{ Len = $nib; Prefix = $hex.Substring(0, $nib); Vendor = $name })
                }
            }
        }
    } catch { $null = $_ }
    return $script:OuiDb
}

# Число записей в загруженной базе (для статуса в окне сканера).
function Get-OuiCount {
    $db = Get-OuiDatabase
    $fine = 0; foreach ($v in $db.Fine.Values) { $fine += $v.Count }
    return ($db.Oui24.Count + $fine)
}

# Вендор по MAC: сперва встроенная таблица (чистые имена Dahua/Hikvision/...),
# затем полная база Wireshark, иначе «—».
function Get-MacVendor {
    param([string]$Mac)
    if (-not $Mac) { return '' }
    $norm = ($Mac -replace '[-.: ]', '').ToUpper()
    if ($norm.Length -lt 6) { return '—' }
    $grp = $norm.Substring(0, 6)
    $key = $grp.Substring(0, 2) + ':' + $grp.Substring(2, 2) + ':' + $grp.Substring(4, 2)
    if ($script:OuiVendors.ContainsKey($key)) { return $script:OuiVendors[$key] }
    $db = Get-OuiDatabase
    if ($db.Fine.ContainsKey($grp)) {
        foreach ($e in ($db.Fine[$grp] | Sort-Object Len -Descending)) {
            if ($norm.Length -ge $e.Len -and $norm.Substring(0, $e.Len) -eq $e.Prefix) { return $e.Vendor }
        }
    }
    if ($db.Oui24.ContainsKey($grp)) { return $db.Oui24[$grp] }
    return '—'
}

# База подсети (первые три октета) активного адаптера, напр. "192.168.1".
function Get-LanBase {
    try {
        $cfg = Get-NetIPConfiguration -ErrorAction SilentlyContinue |
            Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
        $ip = ($cfg.IPv4Address | Select-Object -First 1).IPAddress
        if ($ip -match '^(\d+\.\d+\.\d+)\.\d+$') { return $Matches[1] }
    } catch { $null = $_ }
    try {
        $ip = (Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
            Select-Object -First 1).IPAddress
        if ($ip -match '^(\d+\.\d+\.\d+)\.\d+$') { return $Matches[1] }
    } catch { $null = $_ }
    return '192.168.1'
}

# Просканировать /24 и вернуть устройства: IP / MAC / Vendor / Name.
function Get-LanDevices {
    param([string]$Base, [scriptblock]$Progress)
    if (-not $Base) { $Base = Get-LanBase }
    $Base = $Base.Trim().TrimEnd('.')
    # 1) асинхронный ping всех адресов — находит живых и наполняет ARP-кэш.
    #    Ping держит неуправляемый ICMP-хэндл (IcmpCreateFile). Если его не
    #    закрыть, за сессию с многими сканами хэндлы копятся, и каждый следующий
    #    скан находит всё меньше устройств (пинги молча отваливаются). Поэтому
    #    храним сам объект и в конце обязательно .Dispose().
    $pings = 1..254 | ForEach-Object {
        $p = New-Object System.Net.NetworkInformation.Ping
        [pscustomobject]@{ IP = "$Base.$_"; Ping = $p; Task = $p.SendPingAsync("$Base.$_", 500) }
    }
    if ($Progress) {
        # Опрос с обратным вызовом (GUI пампит DoEvents) — окно не «висит».
        $deadline = [DateTime]::UtcNow.AddMilliseconds(4000)
        while ([DateTime]::UtcNow -lt $deadline) {
            $done = @($pings.Task | Where-Object IsCompleted).Count
            try { & $Progress "Пинг подсети: $done / 254" } catch { $null = $_ }
            if ($done -ge 254) { break }
            Start-Sleep -Milliseconds 120
        }
    } else {
        try { [System.Threading.Tasks.Task]::WaitAll(@($pings.Task), 4000) | Out-Null } catch { $null = $_ }
    }
    $alive = New-Object System.Collections.Generic.HashSet[string]
    foreach ($x in $pings) {
        try { if ($x.Task.Status -eq 'RanToCompletion' -and $x.Task.Result.Status -eq 'Success') { [void]$alive.Add($x.IP) } } catch { $null = $_ }
        try { $x.Ping.Dispose() } catch { $null = $_ }
    }
    # 2) MAC из таблицы соседей (или arp -a). Часть камер молчит на ICMP, но после
    #    запроса всё равно оседает в ARP — их тоже покажем. ВАЖНО: берём только
    #    записи с реальным MAC (Reachable/Stale/Permanent) — иначе пинг-свип
    #    оставит по записи на каждый адрес с нулевым MAC. Плюс отсекаем
    #    нулевой/широковещательный/мультикастовый MAC.
    $mac = @{}
    $bad = @('00:00:00:00:00:00', 'FF:FF:FF:FF:FF:FF')
    try {
        Get-NetNeighbor -AddressFamily IPv4 -ErrorAction Stop |
            Where-Object { $_.IPAddress -like "$Base.*" -and (([string]$_.State) -in @('Reachable', 'Stale', 'Permanent')) } |
            ForEach-Object {
                $m = (([string]$_.LinkLayerAddress) -replace '-', ':').ToUpper()
                if ($m -match '^[0-9A-F]{2}(:[0-9A-F]{2}){5}$' -and $bad -notcontains $m -and $m -notlike '01:00:5E:*') { $mac[$_.IPAddress] = $m }
            }
    } catch {
        arp.exe -a | ForEach-Object {
            if ($_ -match '^\s*(\d+\.\d+\.\d+\.\d+)\s+([0-9A-Fa-f]{2}(?:-[0-9A-Fa-f]{2}){5})') {
                $ip = $Matches[1]; $m = ($Matches[2] -replace '-', ':').ToUpper()
                if ($ip -like "$Base.*" -and $bad -notcontains $m -and $m -notlike '01:00:5E:*') { $mac[$ip] = $m }
            }
        }
    }
    # 3) объединить IP из ping и из ARP, отсортировать по адресу.
    foreach ($k in $mac.Keys) { [void]$alive.Add($k) }
    $ips = @($alive) | Sort-Object { [version]$_ }
    if (-not $ips) { return @() }
    # 4) обратный DNS — асинхронно, общий лимит ~1.5с (кто не успел — без имени).
    $dns = foreach ($ip in $ips) { [pscustomobject]@{ IP = $ip; Task = [System.Net.Dns]::GetHostEntryAsync($ip) } }
    if ($Progress) {
        $ddl = [DateTime]::UtcNow.AddMilliseconds(1500)
        while ([DateTime]::UtcNow -lt $ddl) {
            $done = @($dns.Task | Where-Object IsCompleted).Count
            try { & $Progress "Определяю имена: $done / $(@($dns).Count)" } catch { $null = $_ }
            if ($done -ge @($dns).Count) { break }
            Start-Sleep -Milliseconds 120
        }
    } else {
        try { [System.Threading.Tasks.Task]::WaitAll(@($dns.Task), 1500) | Out-Null } catch { $null = $_ }
    }
    $name = @{}
    foreach ($d in $dns) { try { if ($d.Task.Status -eq 'RanToCompletion') { $name[$d.IP] = $d.Task.Result.HostName } } catch { $null = $_ } }
    foreach ($ip in $ips) {
        $m = [string]$mac[$ip]
        [pscustomobject]@{ IP = $ip; MAC = $m; Vendor = (Get-MacVendor $m); Name = [string]$name[$ip] }
    }
}

# Типичные порты камер/регистраторов: веб, RTSP, вендорские (Dahua 37777, Hik 8000,
# XMeye/дешёвые 34567, Dahua HTTP 8899, альт-веб 88).
$script:CameraPorts = @(80, 443, 554, 8000, 37777, 34567, 8899, 88)

# Проба портов камер по списку IP одним параллельным заходом (без nmap, чистый .NET).
# Возвращает хэш: IP -> отсортированный массив открытых портов.
function Get-CameraPortMap {
    param([string[]]$IPs, [int]$TimeoutMs = 700, [scriptblock]$Progress)
    $probes = @()
    foreach ($ip in $IPs) {
        foreach ($port in $script:CameraPorts) {
            $c = New-Object System.Net.Sockets.TcpClient
            try { $probes += [pscustomobject]@{ IP = $ip; Port = $port; C = $c; AR = $c.BeginConnect($ip, $port, $null, $null) } }
            catch { $c.Close() }
        }
    }
    if ($Progress) {
        $ddl = [DateTime]::UtcNow.AddMilliseconds($TimeoutMs)
        while ([DateTime]::UtcNow -lt $ddl) { try { & $Progress 'Проверяю порты камер...' } catch { $null = $_ }; Start-Sleep -Milliseconds 120 }
    } else {
        Start-Sleep -Milliseconds $TimeoutMs
    }
    $map = @{}
    foreach ($x in $probes) {
        try { if ($x.AR.IsCompleted) { $x.C.EndConnect($x.AR); if (-not $map[$x.IP]) { $map[$x.IP] = @() } $map[$x.IP] += $x.Port } }
        catch { $null = $_ }
        $x.C.Close()
    }
    foreach ($k in @($map.Keys)) { $map[$k] = @($map[$k] | Sort-Object) }
    return $map
}

# Пресеты путей камер по вендору. Snapshot — HTTP-кадр JPEG (для встроенного
# предпросмотра, порт обычно 80); Rtsp — путь потока (порт 554). Пустая строка =
# вписать вручную (у вендора нестандартный путь). Пути проверены на массовых
# моделях Dahua/Hikvision.
$script:CamPresets = @{
    'Dahua'     = @{ Snapshot = 'cgi-bin/snapshot.cgi?channel=1';        Rtsp = 'cam/realmonitor?channel=1&subtype=0' }
    'Hikvision' = @{ Snapshot = 'ISAPI/Streaming/channels/101/picture';  Rtsp = 'Streaming/Channels/101' }
    'Uniview'   = @{ Snapshot = '';                                      Rtsp = 'unicast/c1/s0/live' }
    'Свой путь' = @{ Snapshot = '';                                      Rtsp = '' }
}

# Путь камеры по вендору и виду ('Snapshot'|'Rtsp'). Неизвестный вендор -> ''.
function Get-CamPreset {
    param([string]$Vendor, [string]$Kind)
    $v = $script:CamPresets[$Vendor]
    if ($v) { return [string]$v[$Kind] }
    return ''
}

# Собрать URL камеры. Логин/пароль экранируем (у камер пароли вида Admin#123 —
# символы @ : / # ? ломают URL). Пустой $User -> без учётки в URL (для HTTP-
# снапшота, где авторизация идёт через Digest в заголовке, а не в адресе).
function New-CamUrl {
    param([string]$Scheme, [string]$IP, [int]$Port, [string]$User, [string]$Pass, [string]$Path)
    $auth = ''
    if ($User) { $auth = "$([Uri]::EscapeDataString($User)):$([Uri]::EscapeDataString($Pass))@" }
    $p = ([string]$Path).TrimStart('/')
    return "${Scheme}://${auth}${IP}:${Port}/${p}"
}

# ==================== ONVIF ====================
# Обнаружение камер (WS-Discovery, multicast UDP 3702, без пароля) и опрос точных
# RTSP/snapshot-URI от самой камеры (ONVIF Media, с авторизацией WS-Security).
# Чистый .NET, без зависимостей.

# Значение первого элемента <ns:Local ...>...</ns:Local> без учёта namespace-префикса.
function Get-XmlLocal {
    param([string]$Xml, [string]$Local)
    $m = [regex]::Match($Xml, "(?s)<(?:[A-Za-z0-9_.]+:)?$Local\b[^>]*>(.*?)</(?:[A-Za-z0-9_.]+:)?$Local>")
    if ($m.Success) { return $m.Groups[1].Value.Trim() }
    return ''
}

# Разобрать ONVIF Scopes (onvif://.../name/... , /hardware/... , /location/...) в
# производителя/модель/имя. Значения URL-декодируем; вендор — из /manufacturer/
# либо по ключевым словам в name/hardware.
function ConvertFrom-OnvifScopes {
    param([string[]]$Scopes)
    $r = @{ Name = ''; Hardware = ''; Location = ''; Vendor = '' }
    foreach ($s in $Scopes) {
        if ($s -match 'onvif://[^/]+/name/(.+)$') { $r.Name = [uri]::UnescapeDataString($Matches[1]) }
        elseif ($s -match 'onvif://[^/]+/hardware/(.+)$') { $r.Hardware = [uri]::UnescapeDataString($Matches[1]) }
        elseif ($s -match 'onvif://[^/]+/location/(.+)$') { $r.Location = [uri]::UnescapeDataString($Matches[1]) }
        elseif ($s -match 'onvif://[^/]+/manufacturer/(.+)$') { $r.Vendor = [uri]::UnescapeDataString($Matches[1]) }
    }
    if (-not $r.Vendor) {
        $hay = "$($r.Name) $($r.Hardware)"
        foreach ($v in 'Dahua', 'Hikvision', 'Uniview', 'Amcrest', 'Reolink', 'Axis', 'Bosch', 'Hanwha', 'Ezviz', 'TP-Link', 'Tiandy') {
            if ($hay -match $v) { $r.Vendor = $v; break }
        }
    }
    return $r
}

# WS-Security PasswordDigest (OASIS WSS UsernameToken):
#   Base64( SHA1( nonce_raw + created + password ) )
# nonce_raw — СЫРЫЕ байты nonce (не base64-строка!); created/password — UTF-8.
function New-OnvifPasswordDigest {
    param([byte[]]$NonceBytes, [string]$Created, [string]$Pass)
    $crt = [System.Text.Encoding]::UTF8.GetBytes($Created)
    $pw = [System.Text.Encoding]::UTF8.GetBytes($Pass)
    $buf = New-Object byte[] ($NonceBytes.Length + $crt.Length + $pw.Length)
    [Array]::Copy($NonceBytes, 0, $buf, 0, $NonceBytes.Length)
    [Array]::Copy($crt, 0, $buf, $NonceBytes.Length, $crt.Length)
    [Array]::Copy($pw, 0, $buf, $NonceBytes.Length + $crt.Length, $pw.Length)
    $sha = [System.Security.Cryptography.SHA1]::Create()
    try { return [Convert]::ToBase64String($sha.ComputeHash($buf)) } finally { $sha.Dispose() }
}

# Заголовок wsse:Security со свежими nonce/created для одного запроса ('' без учётки).
function New-OnvifSecurityHeader {
    param([string]$User, [string]$Pass)
    if (-not $User) { return '' }
    $nonce = New-Object byte[] 16
    $rng = New-Object System.Security.Cryptography.RNGCryptoServiceProvider
    try { $rng.GetBytes($nonce) } finally { $rng.Dispose() }
    $created = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
    $digest = New-OnvifPasswordDigest -NonceBytes $nonce -Created $created -Pass $Pass
    $nb64 = [Convert]::ToBase64String($nonce)
    $u = [System.Security.SecurityElement]::Escape($User)
    return @"
<wsse:Security s:mustUnderstand="1" xmlns:wsse="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd" xmlns:wsu="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd"><wsse:UsernameToken><wsse:Username>$u</wsse:Username><wsse:Password Type="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-username-token-profile-1.0#PasswordDigest">$digest</wsse:Password><wsse:Nonce EncodingType="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-soap-message-security-1.0#Base64Binary">$nb64</wsse:Nonce><wsu:Created>$created</wsu:Created></wsse:UsernameToken></wsse:Security>
"@
}

# Один ONVIF-запрос (SOAP 1.2 POST). $BodyInner — содержимое <s:Body>. SOAP-fault
# (400/500) тоже читаем — там текст ошибки камеры.
function Invoke-OnvifSoap {
    param([string]$Url, [string]$Action, [string]$BodyInner, [string]$User, [string]$Pass, [int]$TimeoutMs = 5000)
    $sec = New-OnvifSecurityHeader -User $User -Pass $Pass
    $env = "<?xml version=`"1.0`" encoding=`"UTF-8`"?><s:Envelope xmlns:s=`"http://www.w3.org/2003/05/soap-envelope`"><s:Header>$sec</s:Header><s:Body>$BodyInner</s:Body></s:Envelope>"
    $req = [System.Net.HttpWebRequest]::Create($Url)
    $req.Method = 'POST'; $req.Timeout = $TimeoutMs; $req.ReadWriteTimeout = $TimeoutMs
    $req.ContentType = "application/soap+xml; charset=utf-8; action=`"$Action`""
    $req.UserAgent = 'HHToolbox/1.0'
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($env)
    $req.ContentLength = $bytes.Length
    $st = $req.GetRequestStream(); $st.Write($bytes, 0, $bytes.Length); $st.Close()
    $resp = $null
    try { $resp = $req.GetResponse() }
    catch [System.Net.WebException] { $resp = $_.Exception.Response; if (-not $resp) { throw } }
    $sr = New-Object System.IO.StreamReader($resp.GetResponseStream())
    try { return $sr.ReadToEnd() } finally { $sr.Close(); $resp.Close() }
}

# WS-Discovery: multicast Probe с каждого активного IPv4-интерфейса, сбор ProbeMatch.
# Возвращает массив @{IP; Xaddr; Vendor; Model; Name}. Анонимно (без пароля).
function Invoke-OnvifDiscovery {
    param([int]$TimeoutMs = 3000, [scriptblock]$Progress)
    $probe = '<?xml version="1.0" encoding="UTF-8"?><e:Envelope xmlns:e="http://www.w3.org/2003/05/soap-envelope" xmlns:w="http://schemas.xmlsoap.org/ws/2004/08/addressing" xmlns:d="http://schemas.xmlsoap.org/ws/2005/04/discovery" xmlns:dn="http://www.onvif.org/ver10/network/wsdl"><e:Header><w:MessageID>uuid:__MID__</w:MessageID><w:To e:mustUnderstand="true">urn:schemas-xmlsoap-org:ws:2005:04:discovery</w:To><w:Action e:mustUnderstand="true">http://schemas.xmlsoap.org/ws/2005/04/discovery/Probe</w:Action></e:Header><e:Body><d:Probe><d:Types>dn:NetworkVideoTransmitter</d:Types></d:Probe></e:Body></e:Envelope>'
    $ep = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Parse('239.255.255.250'), 3702)
    $found = @{}
    # Реальные IPv4-интерфейсы. Виртуальные (Hyper-V/WSL/VMware/VPN) и APIPA
    # отбрасываем — иначе на ПК с кучей адаптеров опрос тянется вечно, а камеры
    # всё равно на физическом NIC. Если после фильтра пусто — берём всё подряд.
    $skip = 'Loopback|Virtual|Hyper-?V|VMware|VirtualBox|VBox|Bluetooth|WSL|TAP|TUN|Pseudo|Tunnel|Npcap|Docker|ZeroTier|Tailscale|WireGuard|OpenVPN'
    $pickIfaces = {
        param($filter)
        $out = @()
        foreach ($ni in [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
            if ($ni.OperationalStatus -ne 'Up' -or $ni.NetworkInterfaceType -eq 'Loopback') { continue }
            if ($filter -and ("$($ni.Name) $($ni.Description)" -match $skip)) { continue }
            foreach ($ua in $ni.GetIPProperties().UnicastAddresses) {
                $a = $ua.Address
                if ($a.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork -and -not $a.ToString().StartsWith('169.254.')) { $out += $a }
            }
        }
        $out
    }
    $locals = @(& $pickIfaces $true)
    if (-not $locals) { $locals = @(& $pickIfaces $false) }
    if (-not $locals) { $locals = @([System.Net.IPAddress]::Any) }
    $locals = @($locals | Select-Object -Unique | Select-Object -First 6)
    $perIface = [Math]::Min(1500, [Math]::Max(600, [int]($TimeoutMs / [Math]::Max(1, $locals.Count))))
    foreach ($local in $locals) {
        if ($Progress) { try { & $Progress "ONVIF-опрос через $local..." } catch { $null = $_ } }
        $u = $null
        try {
            $u = New-Object System.Net.Sockets.UdpClient
            $u.Client.SetSocketOption([System.Net.Sockets.SocketOptionLevel]::Socket, [System.Net.Sockets.SocketOptionName]::ReuseAddress, $true)
            $u.Client.Bind((New-Object System.Net.IPEndPoint($local, 0)))
            $u.Client.ReceiveTimeout = 500
            $msg = $probe.Replace('__MID__', [guid]::NewGuid().ToString())
            $b = [System.Text.Encoding]::UTF8.GetBytes($msg)
            [void]$u.Send($b, $b.Length, $ep)
            $deadline = [DateTime]::UtcNow.AddMilliseconds($perIface)
            while ([DateTime]::UtcNow -lt $deadline) {
                try {
                    $rep = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Any, 0)
                    $data = $u.Receive([ref]$rep)
                    $text = [System.Text.Encoding]::UTF8.GetString($data)
                    $svc = ([regex]::Match((Get-XmlLocal $text 'XAddrs'), 'https?://[^\s]+')).Value
                    $ip = ([regex]::Match($svc, 'https?://([^/:]+)')).Groups[1].Value
                    if (-not $ip) { $ip = $rep.Address.ToString() }
                    $info = ConvertFrom-OnvifScopes @((Get-XmlLocal $text 'Scopes') -split '\s+' | Where-Object { $_ })
                    if ($ip -and -not $found[$ip]) {
                        $found[$ip] = [pscustomobject]@{ IP = $ip; Xaddr = $svc; Vendor = $info.Vendor; Model = $info.Hardware; Name = $info.Name }
                    }
                } catch { $null = $_ }   # ReceiveTimeout -> проверяем дедлайн
            }
        } catch { $null = $_ }
        finally { if ($u) { $u.Close() } }
    }
    return @($found.Values | Sort-Object { try { [version]$_.IP } catch { $_.IP } })
}

# Фаза 2: точные RTSP и snapshot URI от камеры по ONVIF (нужны логин/пароль).
# GetCapabilities(Media) -> media endpoint; GetProfiles -> токен; GetStreamUri /
# GetSnapshotUri. Возвращает @{Rtsp; Snapshot; Profile}. Кидает при отказе.
function Get-OnvifStreamUri {
    param([string]$Xaddr, [string]$User, [string]$Pass, [int]$TimeoutMs = 5000)
    $dev = 'http://www.onvif.org/ver10/device/wsdl'
    $med = 'http://www.onvif.org/ver10/media/wsdl'
    $sch = 'http://www.onvif.org/ver10/schema'
    $mediaUrl = $Xaddr
    try {
        $cap = Invoke-OnvifSoap -Url $Xaddr -Action "$dev/GetCapabilities" -User $User -Pass $Pass -TimeoutMs $TimeoutMs `
            -BodyInner "<tds:GetCapabilities xmlns:tds=`"$dev`"><tds:Category>Media</tds:Category></tds:GetCapabilities>"
        $mx = Get-XmlLocal $cap 'XAddr'
        if ($mx -match '^https?://') { $mediaUrl = $mx }
    } catch { $null = $_ }
    $prof = Invoke-OnvifSoap -Url $mediaUrl -Action "$med/GetProfiles" -User $User -Pass $Pass -TimeoutMs $TimeoutMs `
        -BodyInner "<trt:GetProfiles xmlns:trt=`"$med`"/>"
    $token = ([regex]::Match($prof, 'token="([^"]+)"')).Groups[1].Value
    if (-not $token) { throw 'камера не вернула профилей (проверь логин/пароль ONVIF)' }
    $su = Invoke-OnvifSoap -Url $mediaUrl -Action "$med/GetStreamUri" -User $User -Pass $Pass -TimeoutMs $TimeoutMs `
        -BodyInner "<trt:GetStreamUri xmlns:trt=`"$med`"><trt:StreamSetup xmlns:tt=`"$sch`"><tt:Stream>RTP-Unicast</tt:Stream><tt:Transport><tt:Protocol>RTSP</tt:Protocol></tt:Transport></trt:StreamSetup><trt:ProfileToken>$token</trt:ProfileToken></trt:GetStreamUri>"
    $rtsp = Get-XmlLocal $su 'Uri'
    $snap = ''
    try {
        $sn = Invoke-OnvifSoap -Url $mediaUrl -Action "$med/GetSnapshotUri" -User $User -Pass $Pass -TimeoutMs $TimeoutMs `
            -BodyInner "<trt:GetSnapshotUri xmlns:trt=`"$med`"><trt:ProfileToken>$token</trt:ProfileToken></trt:GetSnapshotUri>"
        $snap = Get-XmlLocal $sn 'Uri'
    } catch { $null = $_ }
    return [pscustomobject]@{ Rtsp = $rtsp; Snapshot = $snap; Profile = $token }
}

# CLI: ONVIF-поиск камер + опционально точные RTSP/snapshot по логину/паролю.
function Show-OnvifScan {
    Write-Box 'ONVIF-поиск камер (WS-Discovery)' 'Cyan'
    Write-Host "   Опрашиваю сеть (несколько секунд)..." -ForegroundColor DarkGray
    $cams = @(Invoke-OnvifDiscovery -TimeoutMs 3500)
    if (-not $cams.Count) {
        Write-Host "`n   ONVIF-камеры не найдены (проверь, что ПК в той же подсети/VLAN)." -ForegroundColor Yellow
        return
    }
    Write-Host ""
    $i = 0
    foreach ($c in $cams) {
        $i++
        $desc = (@($c.Vendor, $c.Model, $c.Name) | Where-Object { $_ }) -join ' '
        Write-Host ("   [{0}] {1,-15} {2}" -f $i, $c.IP, $desc) -ForegroundColor Green
        Write-Host ("        $($c.Xaddr)") -ForegroundColor DarkGray
    }
    Write-Host ""
    $sel = (Read-Host "   № камеры для точного RTSP/snapshot (Enter — пропустить)").Trim()
    if ($sel -match '^\d+$' -and [int]$sel -ge 1 -and [int]$sel -le $cams.Count) {
        $cam = $cams[[int]$sel - 1]
        $u = Read-Host "   Логин ONVIF"
        $p = Read-Host "   Пароль ONVIF"
        try {
            $onv = Get-OnvifStreamUri -Xaddr $cam.Xaddr -User $u -Pass $p
            Write-Host "`n   RTSP:     $($onv.Rtsp)" -ForegroundColor Cyan
            if ($onv.Snapshot) { Write-Host "   Snapshot: $($onv.Snapshot)" -ForegroundColor Cyan }
        } catch {
            Write-Host "`n   ONVIF не удалось: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

# Путь к vlc.exe (Program Files / реестр / PATH), иначе $null.
function Get-VlcPath {
    $cand = @()
    if ($env:ProgramFiles) { $cand += (Join-Path $env:ProgramFiles 'VideoLAN\VLC\vlc.exe') }
    $p86 = ${env:ProgramFiles(x86)}
    if ($p86) { $cand += (Join-Path $p86 'VideoLAN\VLC\vlc.exe') }
    foreach ($c in $cand) {
        if (Test-Path $c) { return $c }
    }
    foreach ($k in 'HKLM:\SOFTWARE\VideoLAN\VLC', 'HKLM:\SOFTWARE\WOW6432Node\VideoLAN\VLC') {
        try { $d = (Get-ItemProperty $k -ErrorAction Stop).InstallDir; if ($d) { $p = Join-Path $d 'vlc.exe'; if (Test-Path $p) { return $p } } } catch { $null = $_ }
    }
    $g = Get-Command vlc.exe -ErrorAction SilentlyContinue
    if ($g) { return $g.Source }
    return $null
}

# CLI-версия сканера (в GUI подменяется окном Show-GuiNetworkScan).
function Show-NetworkScan {
    $base = Get-LanBase
    $inp = (Read-Host "   Подсеть [$base]").Trim()
    if ($inp) { $base = $inp }
    Write-Host "`n   Сканирую $base.1-254 (несколько секунд)..." -ForegroundColor Green
    $devs = Get-LanDevices -Base $base
    if (-not $devs) { Write-Host "   Устройств не найдено." -ForegroundColor Yellow; return }
    Write-Host ("`n   {0,-16}{1,-20}{2,-12}{3}" -f 'IP', 'MAC', 'Вендор', 'Имя') -ForegroundColor Cyan
    foreach ($d in $devs) {
        $macShow = if ($d.MAC) { $d.MAC } else { '—' }
        Write-Host ("   {0,-16}{1,-20}{2,-12}{3}" -f $d.IP, $macShow, $d.Vendor, $d.Name)
    }
    Write-Host "`n   Найдено устройств: $($devs.Count)" -ForegroundColor Green
}

# Полный скан портов устройства через RustScan в ОТДЕЛЬНОЙ консоли: скан всех
# 65535 портов ~30с — окно утилит им не блокируем. Если rustscan нет — ставим
# через winget (bee-san.RustScan). Хост передаём переменной окружения (данные,
# не код — без инъекций). Флаг -g: только порты, без nmap.
function Invoke-RustScan {
    param($HostTarget)
    $h = ([string]$HostTarget).Trim()
    if (-not $h) { Write-Host "   Укажи хост/IP." -ForegroundColor Yellow; return }
    $env:HH_RSHOST = $h
    $inner = @'
$ErrorActionPreference = 'Continue'
$rs = (Get-Command rustscan -ErrorAction SilentlyContinue).Source
if (-not $rs) {
    Write-Host 'Устанавливаю RustScan (winget)...' -ForegroundColor Yellow
    winget install --id bee-san.RustScan -e --source winget --accept-package-agreements --accept-source-agreements
    $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
    $rs = (Get-Command rustscan -ErrorAction SilentlyContinue).Source
}
$nmap = (Get-Command nmap -ErrorAction SilentlyContinue)
if (-not $nmap) {
    Write-Host 'Устанавливаю Nmap (winget)...' -ForegroundColor Yellow
    winget install --id Insecure.Nmap -e --source winget --accept-package-agreements --accept-source-agreements
    $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
    $nmap = (Get-Command nmap -ErrorAction SilentlyContinue)
}
if ($rs) {
    if ($nmap) {
        Write-Host "RustScan + Nmap $env:HH_RSHOST - порты и версии сервисов..." -ForegroundColor Cyan
        & $rs -a $env:HH_RSHOST --ulimit 5000 -- -sV -Pn
    } else {
        Write-Host "Nmap недоступен - только порты (rustscan -g)..." -ForegroundColor Yellow
        & $rs -a $env:HH_RSHOST -g --ulimit 5000
    }
} else { Write-Host 'RustScan установить не удалось.' -ForegroundColor Red }
Write-Host ''; Write-Host 'Готово. Окно можно закрыть.' -ForegroundColor Green
'@
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($inner))
    Start-Process powershell -ArgumentList '-NoExit', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $enc
}

$Menu = @(
    @{ Section = 'Диагностика и сеть' }
    @{ Label = 'Информация о ПК';                                 Action = { Show-PCInfo; Wait-Continue } }
    @{ Label = 'История IP-адресов ПК (копия в буфер)';           Action = { Show-IpHistory; Wait-Continue }; Admin = $true }
    @{ Label = 'Анализ ПК — Glow (сохранение в HTML)';            Action = { Invoke-Glow; Wait-Continue } }
    @{ Label = 'Сетевые утилиты (DNS, ping, сброс сети)';         Action = { Show-NetworkMenu } }
    @{ Label = 'Network Doctor (диагностика проблем сети)';       Action = { Invoke-NetworkDoctor; Wait-Continue } }
    @{ Label = 'Сканер сети (найти камеры/устройства)';           Action = { Show-NetworkScan; Wait-Continue } }
    @{ Label = 'Калькулятор диска и полосы (клон Dahua Basic)';   Action = { Show-StorageCalc; Wait-Continue } }
    @{ Label = 'Стресс-тест ПК (CPU-прожиг + OCCT/FurMark/диск)'; Action = { Invoke-Remote 'https://raw.githubusercontent.com/TheRainOfSoul/hhscript/main/scripts/stresstest.ps1'; Wait-Continue } }
    @{ Section = 'Программы' }
    @{ Label = 'Установить winget (App Installer)';              Action = {
            if (Get-Command winget -ErrorAction SilentlyContinue) {
                Write-Host "`n   winget уже установлен: $(winget --version)" -ForegroundColor Green
            } else {
                Write-Host "`n   Устанавливаю winget (App Installer)..." -ForegroundColor Cyan
                if (Install-Winget) { $script:HasWinget = $true; Write-Host "   Готово: $(winget --version)" -ForegroundColor Green }
                else { Write-Host "   Не удалось установить winget — подробности выше." -ForegroundColor Yellow }
            }
            Wait-Continue
        }; Admin = $true }
    @{ Label = 'Установить программы (галочками)';                Action = { Show-ProgramMenu } }
    @{ Label = 'Обновить весь софт (winget upgrade)';            Action = { Invoke-WingetUpgrade; Wait-Continue } }
    @{ Label = 'Утилиты: WinUtil / Win11Debloat / Sophia';        Action = { Show-UtilityMenu } }
    @{ Label = 'Библиотеки и среды выполнения (галочками)';       Action = { Show-RuntimeMenu } }
    @{ Section = 'Обслуживание Windows' }
    @{ Label = 'Лёгкая чистка (лишнее + TEMP + DNS)';            Action = { Invoke-LightClean; Wait-Continue }; Admin = $true }
    @{ Label = 'Базовые твики (расширения, тёмная тема, меню)';  Action = { Invoke-LightTweak; Wait-Continue } }
    @{ Label = 'Проверка/восстановление системы (DISM + SFC)';   Action = { Repair-System; Wait-Continue }; Admin = $true }
    @{ Label = 'Обновление драйверов (Dell/HP/Lenovo/Intel)';    Action = { Invoke-DriverUpdate; Wait-Continue }; Admin = $true }
    @{ Label = 'Проверка на вирусы / майнеры';                  Action = { Show-SecurityScan; Wait-Continue } }
    @{ Label = 'Сбросить ID AnyDesk (новый ID, настройки сохранит)'; Action = { Reset-AnyDeskId; Wait-Continue }; Admin = $true }
    @{ Section = 'Установка и активация' }
    @{ Label = 'MAS — активация Windows / Office (меню)';         Action = { Invoke-Remote 'https://get.activated.win'; Wait-Continue } }
    @{ Label = 'Активировать Windows (одной кнопкой)';           Action = { Invoke-MAS @('/HWID'); Wait-Continue }; Admin = $true }
    @{ Label = 'Активировать Office (одной кнопкой)';            Action = { Invoke-MAS @('/Ohook'); Wait-Continue }; Admin = $true }
    @{ Label = 'Активировать Windows + Office (одной кнопкой)';  Action = { Invoke-MAS @('/HWID', '/Ohook'); Wait-Continue }; Admin = $true; Color = 'Magenta' }
    @{ Label = 'Новый ПК — первичная настройка';                Action = { Invoke-NewPC; Wait-Continue }; Admin = $true; Color = 'Magenta' }
)

# Рендер меню: печатает секции и авто-номера, возвращает карту «номер -> пункт».
function Show-Menu {
    Clear-Host
    $mode = if (Test-Admin) { 'АДМИН' } else { 'обычный пользователь' }
    Write-Host ""
    Write-Host "  ╔════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "  ║                  HH Toolbox                ║" -ForegroundColor Cyan
    Write-Host "  ╚════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host "   Режим: $mode · v$Version`n" -ForegroundColor DarkGray

    $map = @{}
    $num = 0
    $first = $true
    foreach ($e in $Menu) {
        if ($e.Section) {
            if (-not $first) { Write-Host "" }
            Write-Host "  ━━ $($e.Section) ━━" -ForegroundColor DarkCyan
            $first = $false
            continue
        }
        $num++
        $map["$num"] = $e
        $col = if ($e.Color) { $e.Color } else { 'Green' }
        $pad = if ($num -lt 10) { "[$num]  " } else { "[$num] " }
        Write-Host "   $pad" -NoNewline -ForegroundColor $col
        Write-Host $e.Label
    }
    Write-Host ""
    Write-Host "   [A]  " -NoNewline -ForegroundColor Yellow; Write-Host "Перезапустить от имени администратора"
    Write-Host "   [0]  " -NoNewline -ForegroundColor Red;    Write-Host "Выход"
    Write-Host ""
    return $map
}

# По умолчанию открывается ОКОННЫЙ интерфейс (gui.ps1). Консольное меню —
# только если GUI невозможен: не STA-поток (pwsh 7), нет рабочего стола
# (SSH/Server Core) или ошибка загрузки. Принудительно консоль: $ForceCli = $true.
# gui.ps1 выставляет $SkipCliMenu = $true, когда грузит этот файл ради данных.
if (-not $SkipCliMenu) {
    $GuiStarted = $false
    if (-not $ForceCli -and [Threading.Thread]::CurrentThread.GetApartmentState() -eq 'STA') {
        Write-Host "`n  HH Toolbox — загрузка интерфейса..." -ForegroundColor Cyan
        try { Invoke-Expression (Get-RemoteText $GuiUrl) }
        catch {
            Write-Host "`n  GUI не запустился ($($_.Exception.Message))." -ForegroundColor DarkYellow
            Write-Host "  Открываю консольное меню.`n" -ForegroundColor DarkYellow
        }
    }
    # Окно закрыли — закрываем и консольный сеанс, чтобы не оставалось лишнего окна.
    if ($GuiStarted) { exit }
}

if (-not $SkipCliMenu -and -not $GuiStarted) {
    do {
        $map = Show-Menu
        $choice = (Read-Host "  Выбор").Trim().ToUpper()
        if ($choice -eq '0') { break }
        if ($choice -eq 'A') { Invoke-AdminRestart; continue }
        $item = $map[$choice]
        if (-not $item) { Write-Host "`n  Неверный выбор." -ForegroundColor Yellow; Start-Sleep 1; continue }

        if ($item.Admin -and -not (Test-Admin)) {
            Write-Host "`n  Пункт «$($item.Label)» требует прав администратора." -ForegroundColor Yellow
            if ((Read-Host "  Перезапустить меню от админа? (y/n)").Trim().ToLower() -eq 'y') { Invoke-AdminRestart }
        }
        Write-Log "Запуск: $($item.Label)"
        & $item.Action
    } while ($true)

    Write-Host "`n  Готово. До встречи!`n" -ForegroundColor Cyan
}
