# =====================================================================
#  Docker One-Click Kit - 설치 (install.ps1)
#  UTF-8 BOM 저장 필수
#  -Action 인자: 관리자 권한 재실행 시 곧장 작업 수행 (install/repair/upgrade)
# =====================================================================
param([string]$Action = "")
# 공용 파일 로드 (실패 시 창이 닫히지 않게 안내)
try { . (Join-Path $PSScriptRoot 'common.ps1') }
catch {
    Write-Host "[X] 공용 파일(common.ps1)을 불러오지 못했습니다: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "lib 폴더가 같이 있는지 확인하세요." -ForegroundColor Yellow
    Read-Host "Enter 키를 누르면 닫힙니다" | Out-Null
    exit 1
}

function Invoke-PreChecks {
    Write-Section "설치 전 점검"

    $v = [Environment]::OSVersion.Version
    if ($v.Build -ge 22000) { Write-Ok ("Windows 11 (빌드 " + $v.Build + ") - 지원됩니다.") }
    elseif ($v.Build -ge 19044) { Write-Ok ("Windows 10 21H2+ (빌드 " + $v.Build + ") - 지원됩니다.") }
    else { Write-WarnLine ("Windows 빌드 " + $v.Build + " - 권장 최소 버전보다 낮을 수 있습니다.") }

    try {
        $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
        if ($cs -and $cs.HypervisorPresent) { Write-Ok "가상화(Hypervisor) 활성 상태입니다." }
        else { Write-WarnLine "가상화가 감지되지 않았습니다. BIOS에서 가상화(VT-x/SVM)를 켜야 할 수 있습니다." }
    } catch { Write-Info "가상화 상태를 확인하지 못했습니다 (건너뜀)." }

    if (Get-Command wsl -ErrorAction SilentlyContinue) {
        $distros = Get-WslDistros
        if ($distros.Count -gt 0) { Write-Ok ("WSL 사용 가능. 설치된 리눅스: " + ($distros -join ", ")) }
        else { Write-Ok "WSL 사용 가능 (Docker Desktop이 필요한 부분을 자동 구성합니다)." }
    } else {
        Write-WarnLine "WSL이 감지되지 않았습니다. Docker Desktop은 WSL2 백엔드가 필요합니다."
        Write-Info "관리자 명령창에서  wsl --install  을 먼저 실행하거나, 별도 WSL 키트를 사용하세요."
    }

    if (Test-Internet) { Write-Ok "인터넷 연결 정상." }
    else { Write-WarnLine "인터넷 연결이 확인되지 않습니다. 설치 파일을 받으려면 인터넷이 필요해요." }
    Write-Host ""
}

function Save-InstallState($method) {
    try {
        $statePath = Join-Path (Split-Path $PSScriptRoot -Parent) 'install-state.txt'
        Set-Content -Path $statePath -Value ("method=" + $method) -Encoding ASCII
    } catch {}
}

function Install-ViaWinget {
    Write-Step "winget으로 Docker Desktop을 설치합니다..."
    Write-Info "실행: winget install -e --id Docker.DockerDesktop"
    & winget install -e --id Docker.DockerDesktop --accept-source-agreements --accept-package-agreements
    return ($LASTEXITCODE -eq 0)
}

function Install-ViaDownload {
    Write-Step "공식 설치파일을 직접 내려받아 설치합니다..."
    Write-Info "용량이 큽니다(보통 500MB 이상). Wi-Fi 또는 유선 환경을 권장해요. 몇 분 걸릴 수 있습니다."
    $dest = Join-Path $env:TEMP 'DockerDesktopInstaller.exe'
    Write-Info ("받는 위치: " + $dest)
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $global:DockerInstallerUrl -OutFile $dest -UseBasicParsing
    } catch {
        Write-ErrLine ("다운로드 실패: " + $_.Exception.Message)
        Write-Info "인터넷 연결을 확인하거나, 아래 페이지에서 직접 받아 설치하세요."
        Open-Url $global:DockerUrls.WinInstall
        return $false
    }
    if (-not (Test-Path $dest)) { Write-ErrLine "설치파일을 찾을 수 없습니다."; return $false }

    Write-Step "설치 프로그램을 실행합니다. 화면 안내를 따라가면 됩니다."
    try {
        $p = Start-Process -FilePath $dest -ArgumentList 'install','--quiet','--accept-license' -Wait -PassThru
        if ($p.ExitCode -eq 0) { return $true }
        Write-WarnLine ("설치 프로그램이 코드 " + $p.ExitCode + " 로 종료되었습니다.")
        return $false
    } catch {
        Write-ErrLine ("설치 실행 실패: " + $_.Exception.Message)
        return $false
    } finally {
        Remove-Item $dest -ErrorAction SilentlyContinue
    }
}

function Start-Install {
    Write-Section "Docker Desktop 설치"
    if (-not (Test-Internet)) {
        Write-ErrLine "인터넷 연결이 없어 설치를 진행할 수 없습니다."
        Write-Info "Wi-Fi/유선 연결을 확인한 뒤 다시 시도해 주세요."
        return $false
    }
    if (Test-Winget) {
        if (Install-ViaWinget) { Save-InstallState 'winget'; return $true }
        Write-WarnLine "winget 설치가 실패했습니다. 직접 다운로드 방식으로 다시 시도합니다."
    } else {
        Write-Info "winget이 없어 공식 설치파일 다운로드 방식을 사용합니다."
    }
    if (Install-ViaDownload) { Save-InstallState 'download'; return $true }
    return $false
}

function Do-Upgrade {
    Write-Section "Docker Desktop 업그레이드"
    if (Test-Winget) {
        Write-Step "winget으로 업그레이드합니다..."
        & winget upgrade -e --id Docker.DockerDesktop --accept-source-agreements --accept-package-agreements
    } else {
        Write-Info "winget이 없어 최신 버전 안내 페이지를 엽니다. 받은 설치 프로그램을 실행하면 제자리 업데이트됩니다."
        Open-Url $global:DockerUrls.ReleaseNotes
        Open-Url $global:DockerUrls.Desktop
    }
}

function Verify-Install {
    Write-Host ""
    Write-Section "설치 확인"
    Start-Sleep -Seconds 2
    if (Test-DockerCli) {
        & docker --version
        Write-Ok "docker 명령을 사용할 수 있습니다."
        Write-Tip "처음 설치한 경우 컴퓨터를 한 번 다시 시작하면 가장 안정적입니다."
        Write-Info "다음 단계: RUN.bat 을 더블클릭 -> [1] 자동 코스 로 시작해 보세요."
        Write-Log "install verified OK"
    } else {
        Write-WarnLine "아직 docker 명령이 잡히지 않습니다. 컴퓨터를 재시작한 뒤 다시 확인하세요."
    }
}

# 관리자 권한 확보(없으면 관리자 창으로 재실행). 반환 true면 이 창에서 계속 진행 가능.
function Ensure-AdminOrRelaunch([string]$action) {
    if (Test-Admin) { return $true }
    if (Request-Elevation $PSCommandPath @("-Action", $action)) { exit 0 }
    Pause-Return
    exit 1
}

# ---------------- 관리자 재실행으로 들어온 직접 작업 모드 ----------------
function Invoke-ActionMode {
    Write-Header "설치"
    switch ($Action.ToLower()) {
        'install' { Invoke-PreChecks; if (Start-Install) { Verify-Install } else { Write-ErrLine "설치를 완료하지 못했습니다." } }
        'repair'  { if (Start-Install) { Verify-Install } else { Write-ErrLine "복구/재설치를 완료하지 못했습니다." } }
        'upgrade' { Do-Upgrade; Verify-Install }
        default   { Write-WarnLine ("알 수 없는 작업: " + $Action) }
    }
    Pause-Return
}

# ---------------- 일반(대화형) 모드 ----------------
function Main {
    Write-Header "설치"

    $info = Get-DockerDesktopInfo
    if ($info.Installed) {
        $ver = if ($info.Version) { $info.Version } else { "(버전 확인 불가)" }
        Write-Ok ("이미 Docker Desktop이 설치되어 있습니다. 버전: " + $ver)
        Write-Host ""
        Write-Host "  무엇을 할까요?"
        Write-Host "    1) 그대로 두기 (아무것도 안 함)"
        Write-Host "    2) 복구 / 다시 설치"
        Write-Host "    3) 업그레이드 (winget 있으면 자동 / 없으면 다운로드 페이지)"
        Write-Host "    0) 종료"
        Write-Host ""
        $sel = Read-Menu "번호를 누르고 Enter"
        switch ($sel) {
            '1' { Write-Ok "변경 없이 마칩니다."; Pause-Return; return }
            '2' { if (Ensure-AdminOrRelaunch 'repair')  { if (Start-Install) { Verify-Install } } }
            '3' { if (Ensure-AdminOrRelaunch 'upgrade') { Do-Upgrade; Verify-Install } }
            default { Write-Info "종료합니다."; return }
        }
    } else {
        Write-Info "Docker Desktop이 설치되어 있지 않습니다. 설치를 진행합니다."
        Invoke-PreChecks
        if (-not (Confirm-YesNo "지금 Docker Desktop을 설치할까요?")) {
            Write-Info "설치를 취소했습니다."; Pause-Return; return
        }
        if (Ensure-AdminOrRelaunch 'install') {
            if (Start-Install) { Verify-Install }
            else { Write-ErrLine "설치를 완료하지 못했습니다. 위 메시지를 확인하세요."; Pause-Return; exit 1 }
        }
    }
    Pause-Return
}

# ---------------- 진입점 (관리자 새 창에서도 오류 시 창이 닫히지 않게) ----------------
try {
    if ($Action -ne "") { Invoke-ActionMode } else { Main }
}
catch {
    Write-ErrLine ("예상치 못한 오류: " + $_.Exception.Message)
    Write-Log ("install error: " + $_.Exception.Message)
    Pause-Return
    exit 1
}
