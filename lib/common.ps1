# =====================================================================
#  Docker One-Click Kit - 공용 함수 (common.ps1)
#  주의: 이 파일은 UTF-8 BOM 으로 저장되어야 한글이 깨지지 않습니다.
# =====================================================================

# --- 콘솔 UTF-8 설정 (한글 출력/입력 안깨짐) ---
function Initialize-Console {
    try {
        [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
        $global:OutputEncoding   = [System.Text.Encoding]::UTF8
        try { [Console]::InputEncoding = [System.Text.Encoding]::UTF8 } catch {}
        # 창을 조금 넓게 (가능할 때만)
        try {
            $raw = $Host.UI.RawUI
            if ($raw.WindowSize.Width -lt 90) {
                $buf = $raw.BufferSize; $buf.Width = 100; $raw.BufferSize = $buf
                $win = $raw.WindowSize; $win.Width = 100; $raw.WindowSize = $win
            }
        } catch {}
    } catch {}
}

# --- 색깔 출력 ---
function Write-Title($text) {
    Write-Host ""
    Write-Host ("=" * 64) -ForegroundColor Cyan
    Write-Host ("  " + $text) -ForegroundColor Cyan
    Write-Host ("=" * 64) -ForegroundColor Cyan
}
function Write-Header($subtitle) {
    Clear-Host
    Write-Host ""
    Write-Host "  ==================================================" -ForegroundColor Cyan
    Write-Host "         Docker 원클릭 키트" -ForegroundColor Cyan
    if ($subtitle) { Write-Host ("         " + $subtitle) -ForegroundColor DarkCyan }
    Write-Host "  ==================================================" -ForegroundColor Cyan
}
function Write-Section($text) { Write-Host ""; Write-Host ("[ " + $text + " ]") -ForegroundColor Magenta }
function Write-Step($text)    { Write-Host ""; Write-Host ("> " + $text) -ForegroundColor White }
function Write-Ok($text)      { Write-Host ("  [OK] "  + $text) -ForegroundColor Green }
function Write-WarnLine($text){ Write-Host ("  [!] "   + $text) -ForegroundColor Yellow }
function Write-ErrLine($text) { Write-Host ("  [X] "   + $text) -ForegroundColor Red }
function Write-Info($text)    { Write-Host ("  " + $text) -ForegroundColor Gray }
function Write-Tip($text)     { Write-Host ("  * " + $text) -ForegroundColor DarkGray }
function Write-Safe($text)    { Write-Host ("  (안전) " + $text) -ForegroundColor DarkGreen }

# --- Docker 공식 링크 모음 (.Docker 관련 주소.md 기반) ---
$global:DockerUrls = @{
    Home          = "https://www.docker.com/"
    GetStarted    = "https://www.docker.com/get-started/"
    Desktop       = "https://www.docker.com/products/docker-desktop/"
    Docs          = "https://docs.docker.com/"
    DesktopDocs   = "https://docs.docker.com/desktop/"
    WinInstall    = "https://docs.docker.com/desktop/setup/install/windows-install/"
    Hub           = "https://hub.docker.com/"
    Dashboard     = "https://app.docker.com/"
    Account       = "https://app.docker.com/settings"
    Scout         = "https://docs.docker.com/scout/"
    Compose       = "https://docs.docker.com/compose/"
    Dockerfile    = "https://docs.docker.com/reference/dockerfile/"
    ComposeFile   = "https://docs.docker.com/reference/compose-file/"
    Status        = "https://status.docker.com/"
    ReleaseNotes  = "https://docs.docker.com/desktop/release-notes/"
    Pricing       = "https://www.docker.com/pricing/"
    Troubleshoot  = "https://docs.docker.com/desktop/troubleshoot/"
    AwesomeCompose= "https://github.com/docker/awesome-compose"
}

# Docker Desktop 공식 설치파일 (Windows amd64)
$global:DockerInstallerUrl = "https://desktop.docker.com/win/main/amd64/Docker Desktop Installer.exe"

# --- 브라우저로 URL 열기 ---
function Open-Url($url) {
    try { Start-Process $url | Out-Null; Write-Ok ("브라우저에서 열었습니다: " + $url) }
    catch { Write-ErrLine ("열기 실패: " + $url) }
}

# --- 관리자 권한 여부 ---
function Test-Admin {
    try {
        $id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
        $pr = New-Object System.Security.Principal.WindowsPrincipal($id)
        return $pr.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

# --- 관리자 권한으로 자기 자신 다시 실행 (UAC) ---
#  반환: $true  = 관리자 창을 새로 띄움 -> 호출한 쪽은 종료해야 함
#        $false = 권한 얻기 실패(사용자 거부 등)
function Request-Elevation([string]$scriptPath, [string[]]$extraArgs) {
    # Enter 없이 곧장 UAC. (보통은 .bat이 먼저 승격하므로 이 경로는 거의 안 쓰임)
    Write-Info "관리자 권한 창(UAC)이 뜨면 [예]를 눌러주세요. 잠시만요..."
    $argList = @("-NoProfile","-ExecutionPolicy","Bypass","-File",("`"" + $scriptPath + "`""))
    if ($extraArgs) { $argList += $extraArgs }
    try {
        Start-Process -FilePath "powershell.exe" -ArgumentList $argList -Verb RunAs | Out-Null
        return $true
    } catch {
        Write-ErrLine "관리자 권한을 얻지 못했습니다. 파일을 오른쪽 클릭 -> '관리자 권한으로 실행' 해보세요."
        return $false
    }
}

# --- 인터넷 연결 확인 (다운로드 전) ---
function Test-Internet {
    try {
        $req = [System.Net.WebRequest]::Create("https://www.docker.com/")
        $req.Method = "HEAD"; $req.Timeout = 6000
        $resp = $req.GetResponse(); $resp.Close()
        return $true
    } catch { return $false }
}

# --- Docker Desktop 설치 정보 조회 ---
#  반환: Installed, Version, ExePath, InstallerPath, UninstallString
function Get-DockerDesktopInfo {
    $result = [pscustomobject]@{
        Installed       = $false
        Version         = $null
        ExePath         = $null
        InstallerPath   = $null
        UninstallString = $null
    }
    $exe       = Join-Path $env:ProgramFiles "Docker\Docker\Docker Desktop.exe"
    $installer = Join-Path $env:ProgramFiles "Docker\Docker\Docker Desktop Installer.exe"
    if (Test-Path $exe)       { $result.Installed = $true; $result.ExePath = $exe }
    if (Test-Path $installer) { $result.InstallerPath = $installer }

    $keys = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    $app = Get-ItemProperty $keys -ErrorAction SilentlyContinue |
           Where-Object { $_.DisplayName -eq "Docker Desktop" } |
           Select-Object -First 1
    if ($app) {
        $result.Installed = $true
        if ($app.DisplayVersion)  { $result.Version = $app.DisplayVersion }
        if ($app.UninstallString) { $result.UninstallString = $app.UninstallString }
    }
    return $result
}

# --- docker 명령(CLI) 사용 가능 여부 ---
function Test-DockerCli {
    return [bool](Get-Command docker -ErrorAction SilentlyContinue)
}

# --- 엔진(서버) 작동 여부 ---
function Test-EngineRunning {
    if (-not (Test-DockerCli)) { return $false }
    # 빠른 사전 점검: 엔진 파이프가 없으면 즉시 '꺼짐' 판정 (느린 docker info 호출 회피 -> 메뉴 끊김 방지)
    try {
        $pipes = @(Get-ChildItem -Path '\\.\pipe\' -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
        if ($pipes.Count -gt 0) {
            $hasPipe = ($pipes -contains 'dockerDesktopLinuxEngine') -or ($pipes -contains 'docker_engine')
            if (-not $hasPipe) { return $false }
        }
    } catch {}
    try {
        $null = & docker info --format "{{.ServerVersion}}" 2>$null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}

# --- 엔진이 준비될 때까지 대기 (친절 버전) ---
function Wait-Engine([int]$TimeoutSec = 120) {
    Write-Info "Docker를 켜는 중입니다. 처음엔 30초~2분 걸려요."
    Write-Info "이 창을 닫지 말고 잠시만 기다려 주세요..."
    $elapsed = 0
    while ($elapsed -lt $TimeoutSec) {
        if (Test-EngineRunning) { Write-Host ""; return $true }
        Start-Sleep -Seconds 3
        $elapsed += 3
        $msg = if ($elapsed -ge 45) { "  ...거의 다 됐어요 (" + $elapsed + "초)" } else { "  ...준비 중 (" + $elapsed + "초)" }
        Write-Host $msg -ForegroundColor DarkGray
    }
    Write-Host ""
    return $false
}

# --- Docker Desktop 시작 ---
function Start-DockerDesktop {
    $info = Get-DockerDesktopInfo
    if (-not $info.ExePath) {
        Write-ErrLine "Docker Desktop 실행 파일을 찾을 수 없습니다. 먼저 INSTALL.bat 으로 설치하세요."
        return $false
    }
    if (Test-EngineRunning) { Write-Ok "이미 엔진이 작동 중입니다."; return $true }
    Write-Step "Docker Desktop을 시작합니다..."
    try { Start-Process $info.ExePath | Out-Null }
    catch { Write-ErrLine ("시작 실패: " + $_.Exception.Message); return $false }
    if (Wait-Engine 150) { Write-Ok "엔진이 준비되었습니다. 이제 도커 기능을 쓸 수 있어요." ; return $true }
    Write-WarnLine "시간 내에 준비되지 않았습니다. 작업 표시줄의 Docker(고래) 아이콘이 멈추면 잠시 더 기다려 보세요."
    Write-Tip "그래도 안 되면 컴퓨터를 다시 시작한 뒤 다시 시도하세요."
    return $false
}

# --- Docker Desktop 종료 ---
function Stop-DockerDesktop {
    Write-Step "Docker Desktop을 종료합니다..."
    Get-Process -Name "Docker Desktop" -ErrorAction SilentlyContinue | ForEach-Object {
        try { $_.CloseMainWindow() | Out-Null } catch {}
    }
    Start-Sleep -Seconds 2
    $procNames = @("Docker Desktop","com.docker.backend","com.docker.build",
                   "com.docker.dev-envs","Docker.Watchguard","vpnkit")
    foreach ($n in $procNames) {
        Get-Process -Name $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    Write-Ok "종료 처리했습니다."
}

# --- 예/아니오 확인 ---
function Confirm-YesNo($prompt) {
    $ans = Read-Host ($prompt + "   [ 예 = y 입력 / 아니오 = 그냥 Enter ]")
    if ($null -eq $ans) { return $false }
    return ($ans.Trim() -match '^(y|yes|예|네|ㅛ)$')
}

# --- 계속 진행(아무 키나 누르면 진행) ---
function Pause-Return {
    Write-Host ""
    Write-Host "  아무 키나 누르면 돌아갑니다..." -ForegroundColor DarkGray
    try {
        $Host.UI.RawUI.FlushInputBuffer()
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    } catch {
        Read-Host "Enter 키를 누르세요" | Out-Null
    }
}

# --- 입력 견고화: 공백 제거 + 동의어 처리 ---
function Read-Trim($prompt) {
    $raw = Read-Host $prompt
    if ($null -eq $raw) { return "" }
    return $raw.Trim()
}
# 메뉴 입력 전용: 대괄호/괄호/점/공백을 자동 제거 (예: "[1]" -> "1", "(a)" -> "a")
function Read-Menu($prompt) {
    $raw = Read-Host $prompt
    if ($null -eq $raw) { return "" }
    return $raw.Trim().Trim('[', ']', '(', ')', '.', ' ')
}
function Test-ExitWord($a) {
    if ($null -eq $a) { return $false }
    return ($a.Trim().ToLower() -in @('0','q','x','exit','quit','종료','나가기','끝','닫기'))
}

# --- 자주 발생하는 문제 친절 안내 ---
function Show-DockerHint {
    if (-not (Test-DockerCli)) {
        Write-WarnLine "docker 명령을 찾을 수 없어요. 아직 설치가 안 됐거나 컴퓨터 재시작이 필요합니다."
        return
    }
    if (-not (Test-EngineRunning)) {
        Write-WarnLine "Docker 엔진이 꺼져 있어요. 메뉴에서 'Docker 시작'을 먼저 누르세요."
    } else {
        Write-Tip "문제가 계속되면 '자가진단.bat' 을 실행해 상태를 확인하세요."
    }
}

# --- WSL 배포판 목록 (정리된 이름 배열) ---
function Get-WslDistros {
    try {
        $raw = wsl.exe -l -q 2>$null
        if (-not $raw) { return @() }
        $clean = ($raw -split "`r?`n") | ForEach-Object { ($_ -replace "`0","").Trim() } | Where-Object { $_ -ne "" }
        return @($clean)
    } catch { return @() }
}

# --- winget 사용 가능 여부 ---
function Test-Winget {
    return [bool](Get-Command winget -ErrorAction SilentlyContinue)
}

# --- 포트가 비어있는지 확인 (충돌 자동 회피용) ---
function Test-PortFree([int]$port) {
    try {
        $c = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
        if ($c) { return $false }
        return $true
    } catch {
        try {
            $l = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Any, $port)
            $l.Start(); $l.Stop(); return $true
        } catch { return $false }
    }
}

# --- 시작 포트부터 비어있는 포트 찾기 (없으면 0) ---
function Get-FreePort([int]$start) {
    $p = $start; $n = 0
    while ($n -lt 200) {
        if ($p -gt 65535) { return 0 }
        if (Test-PortFree $p) { return $p }
        $p++; $n++
    }
    return 0
}

# --- 동작 기록(로그) — 문제 생겼을 때 도움 요청용 ---
function Write-Log([string]$msg) {
    try {
        $dir = Join-Path (Split-Path $PSScriptRoot -Parent) 'logs'
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        $file  = Join-Path $dir ("kit-" + (Get-Date).ToString("yyyy-MM-dd") + ".log")
        $stamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        Add-Content -Path $file -Value ($stamp + "  " + $msg) -Encoding UTF8
    } catch {}
}

Initialize-Console
