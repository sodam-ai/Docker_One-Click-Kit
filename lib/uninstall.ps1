# =====================================================================
#  Docker One-Click Kit - 완전 제거 (uninstall.ps1)
#  안전 규칙(절대 불변):
#   - WSL 기능 자체를 끄지 않는다.
#   - 사용자의 일반 배포판(Ubuntu 등)은 절대 건드리지 않는다.
#   - wsl --unregister 대상은 아래 화이트리스트 2개로만 한정한다.
#  UTF-8 BOM 저장 필수
# =====================================================================
# 공용 파일 로드 (실패 시 창이 닫히지 않게 안내)
try { . (Join-Path $PSScriptRoot 'common.ps1') }
catch {
    Write-Host "[X] 공용 파일(common.ps1)을 불러오지 못했습니다: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "lib 폴더가 같이 있는지 확인하세요." -ForegroundColor Yellow
    Read-Host "Enter 키를 누르면 닫힙니다" | Out-Null
    exit 1
}

# 제거해도 되는 Docker 전용 WSL 배포판 (이 목록 외에는 절대 제거 금지)
$script:DockerWslWhitelist = @('docker-desktop','docker-desktop-data')

function Show-CurrentData {
    Write-Section "현재 도커 데이터"
    if (Test-EngineRunning) {
        $img = @(& docker images -q 2>$null).Count
        $con = @(& docker ps -aq 2>$null).Count
        $vol = @(& docker volume ls -q 2>$null).Count
        Write-Info ("이미지: " + $img + " 개 / 컨테이너: " + $con + " 개 / 볼륨(데이터): " + $vol + " 개")
        if ($vol -gt 0) { Write-WarnLine "볼륨에 중요한 데이터가 있다면, 완전 제거 전에 백업하세요." }
    } else {
        Write-Info "엔진이 꺼져 있어 정확한 개수는 확인할 수 없습니다."
        Write-Info "완전 제거를 고르면 도커가 보관한 모든 데이터(이미지/볼륨)가 사라집니다."
    }
}

function Get-OfficialUninstaller {
    $info = Get-DockerDesktopInfo
    if ($info.InstallerPath -and (Test-Path $info.InstallerPath)) { return $info.InstallerPath }
    if ($info.UninstallString) {
        $m = [regex]::Match($info.UninstallString, '"([^"]+\.exe)"')
        if ($m.Success -and (Test-Path $m.Groups[1].Value)) { return $m.Groups[1].Value }
    }
    return $null
}

function Invoke-OfficialUninstall {
    $exe = Get-OfficialUninstaller
    if (-not $exe) {
        Write-WarnLine "공식 제거 프로그램을 찾지 못했습니다. (이미 제거되었을 수 있습니다)"
        return $false
    }
    Write-Step "공식 제거 프로그램을 실행합니다..."
    Write-Info ("실행: `"" + $exe + "`" uninstall")
    try {
        $p = Start-Process -FilePath $exe -ArgumentList 'uninstall' -Wait -PassThru
        if ($p.ExitCode -eq 0) { Write-Ok "Docker Desktop 제거 완료"; return $true }
        Write-WarnLine ("제거 프로그램이 코드 " + $p.ExitCode + " 로 종료되었습니다.")
        return $false
    } catch {
        Write-ErrLine ("제거 실행 실패: " + $_.Exception.Message)
        return $false
    }
}

function Remove-LeftoverDirs {
    Write-Step "남은 설정/데이터 폴더를 정리합니다..."
    $targets = @(
        (Join-Path $env:APPDATA      'Docker'),
        (Join-Path $env:LOCALAPPDATA 'Docker'),
        (Join-Path $env:ProgramData  'Docker'),
        (Join-Path $env:ProgramData  'DockerDesktop'),
        (Join-Path $env:USERPROFILE  '.docker')
    )
    foreach ($t in $targets) {
        if (Test-Path $t) {
            try { Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction Stop; Write-Ok ("삭제: " + $t) }
            catch { Write-WarnLine ("삭제 실패(사용 중일 수 있음): " + $t) }
        }
    }
}

function Remove-DockerWslDistros {
    Write-Step "Docker 전용 WSL 배포판을 정리합니다... (사용자 배포판은 절대 건드리지 않음)"
    $distros = Get-WslDistros
    if ($distros.Count -eq 0) { Write-Info "WSL 배포판이 없습니다."; return }
    foreach ($d in $distros) {
        if ($script:DockerWslWhitelist -contains $d) {
            Write-Info ("제거 대상(화이트리스트): " + $d)
            try { & wsl.exe --unregister $d 2>$null; Write-Ok ("배포판 제거: " + $d) }
            catch { Write-WarnLine ("배포판 제거 실패: " + $d) }
        } else {
            Write-Info ("보존(건드리지 않음): " + $d)
        }
    }
}

function Main {
    Write-Header "완전 제거"

    $info = Get-DockerDesktopInfo
    if (-not $info.Installed) {
        Write-Ok "Docker Desktop이 설치되어 있지 않습니다. 제거할 것이 없습니다."
        Pause-Return; return
    }
    $ver = if ($info.Version) { $info.Version } else { "(버전 미상)" }
    Write-Info ("설치된 Docker Desktop 버전: " + $ver)

    Show-CurrentData

    Write-Section "제거 방식 선택"
    Write-Host "    1) 표준 제거  - Docker Desktop 프로그램만 제거. 내 설정/데이터 폴더는 보존(재설치 시 복원 가능)"
    Write-Host "    2) 완전 제거  - 프로그램 + 모든 설정/데이터 폴더 + Docker 전용 WSL 배포판까지 삭제"
    Write-Host "    0) 취소"
    Write-Host ""
    Write-Safe "어느 쪽이든 WSL의 Ubuntu(및 사용자 리눅스)는 절대 건드리지 않습니다."
    $mode = Read-Menu "번호를 누르고 Enter"

    if ($mode -ne '1' -and $mode -ne '2') { Write-Info "취소했습니다. 아무것도 바뀌지 않았습니다."; Pause-Return; return }

    Write-Section "다음 작업을 진행합니다"
    Write-Host "  - 공식 제거 프로그램으로 Docker Desktop 제거"
    if ($mode -eq '2') {
        Write-Host "  - 설정/데이터 폴더 삭제: %APPDATA%\Docker, %LOCALAPPDATA%\Docker, %ProgramData%\Docker(Desktop), %USERPROFILE%\.docker"
        Write-Host "  - Docker 전용 WSL 배포판만 제거: docker-desktop, docker-desktop-data"
        Write-WarnLine "이 작업은 되돌릴 수 없습니다. 도커가 보관한 이미지/볼륨이 모두 사라집니다."
    } else {
        Write-Host "  - 설정/데이터 폴더는 보존합니다."
    }
    Write-Host ""

    $word = if ($mode -eq '2') { '완전제거' } else { '제거' }
    $ans = Read-Trim ("계속하려면  " + $word + "  라고 입력하세요 (또는 yes / 취소하려면 그냥 Enter)")
    if (-not ($ans -eq $word -or $ans -match '^(yes|y)$')) { Write-Info "취소했습니다. 아무것도 바뀌지 않았습니다."; Pause-Return; return }

    Write-Log ("uninstall start mode=" + $mode)
    Stop-DockerDesktop
    Start-Sleep -Seconds 2

    $okUninstall = Invoke-OfficialUninstall

    if ($mode -eq '2') {
        Remove-DockerWslDistros
        Remove-LeftoverDirs
    }

    Write-Host ""
    Write-Section "마무리"
    if ($okUninstall) { Write-Ok "제거가 끝났습니다." } else { Write-WarnLine "일부 단계가 완전히 끝나지 않았을 수 있습니다. 컴퓨터 재시작 후 다시 확인하세요." }
    Write-Safe "WSL과 Ubuntu는 그대로 남아 있습니다."
    if ($mode -eq '1') { Write-Info "표준 제거라서 설정/데이터 폴더는 보존되었습니다." }
    Write-Log ("uninstall done mode=" + $mode + " ok=" + $okUninstall)
    Pause-Return
}

# ---------------- 진입점 (관리자 권한 확보 -> 본작업, 새 창 오류 안전망) ----------------
try {
    if (-not (Test-Admin)) {
        Write-Header "완전 제거"
        if (Request-Elevation $PSCommandPath) { exit 0 } else { Pause-Return; exit 1 }
    }
    Main
}
catch {
    Write-ErrLine ("예상치 못한 오류: " + $_.Exception.Message)
    Write-Log ("uninstall error: " + $_.Exception.Message)
    Pause-Return
    exit 1
}
