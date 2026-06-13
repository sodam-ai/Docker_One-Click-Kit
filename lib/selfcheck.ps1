# =====================================================================
#  Docker One-Click Kit - 자가진단 (selfcheck.ps1)
#  UTF-8 BOM 저장 필수
# =====================================================================
. (Join-Path $PSScriptRoot 'common.ps1')

$script:results = @()

function Check([string]$name, [bool]$ok, [string]$detail, [string]$hint) {
    $script:results += [pscustomobject]@{ Name=$name; Ok=$ok; Hint=$hint }
    if ($ok) {
        Write-Host ("  [PASS] " + $name) -ForegroundColor Green -NoNewline
        if ($detail) { Write-Host ("  - " + $detail) -ForegroundColor Gray } else { Write-Host "" }
    } else {
        Write-Host ("  [FAIL] " + $name) -ForegroundColor Red -NoNewline
        if ($detail) { Write-Host ("  - " + $detail) -ForegroundColor Gray } else { Write-Host "" }
        if ($hint) { Write-Host ("         해결: " + $hint) -ForegroundColor Yellow }
    }
}

function Invoke-Diagnostics {
    $script:results = @()
    Write-Header "자가진단"
    Write-Host "  컴퓨터와 Docker 상태를 하나씩 점검합니다." -ForegroundColor Gray
    Write-Host ""

    $v = [Environment]::OSVersion.Version
    $winOk = ($v.Build -ge 19044)
    $winLabel = if ($v.Build -ge 22000) { "Windows 11 (빌드 " + $v.Build + ")" } else { "Windows (빌드 " + $v.Build + ")" }
    Check "Windows 버전" $winOk $winLabel "Windows 10 21H2 이상 또는 Windows 11 권장"

    $virtOk = $false; $virtDetail = "확인 불가"
    try {
        $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
        if ($cs) { $virtOk = [bool]$cs.HypervisorPresent; $virtDetail = if ($virtOk) { "Hypervisor 활성" } else { "Hypervisor 비활성" } }
    } catch {}
    Check "가상화" $virtOk $virtDetail "BIOS/UEFI에서 가상화(VT-x/AMD-V)와 Windows '가상 머신 플랫폼' 기능을 켜세요"

    $wslCmd = [bool](Get-Command wsl -ErrorAction SilentlyContinue)
    $distros = if ($wslCmd) { Get-WslDistros } else { @() }
    Check "WSL 사용 가능" $wslCmd ("설치된 리눅스: " + $(if ($distros.Count) { $distros -join ", " } else { "없음" })) "관리자 창에서  wsl --install  실행"

    $info = Get-DockerDesktopInfo
    Check "Docker Desktop 설치" $info.Installed ("버전: " + $(if ($info.Version) { $info.Version } else { "미상" })) "INSTALL.bat 으로 설치"

    $cli = Test-DockerCli
    Check "docker 명령 사용 가능" $cli $(if ($cli) { (& docker --version) } else { "docker 명령 없음" }) "설치 후 컴퓨터 재시작"

    $engine = Test-EngineRunning
    Check "엔진(서버) 작동" $engine $(if ($engine) { "작동 중" } else { "꺼짐" }) "RUN.bat -> [2] Docker 켜기"

    if ($cli) {
        $composeOk = $false; $composeVer = ""
        try { $composeVer = (& docker compose version) 2>$null; $composeOk = ($LASTEXITCODE -eq 0) } catch {}
        Check "Docker Compose" $composeOk $composeVer "Docker Desktop에 기본 포함됨. 재설치로 복구"
    }
    if ($engine) {
        $ctx = (& docker context show 2>$null)
        Check "연결 대상(context)" ([bool]$ctx) ("현재: " + $ctx) ""
    }

    # 종합 요약 (필수 항목만 합격/불합격으로 셈)
    $total = $script:results.Count
    $pass  = @($script:results | Where-Object { $_.Ok }).Count
    Write-Section "종합 결과"
    if ($pass -eq $total) { Write-Ok ($total.ToString() + "개 항목 모두 정상입니다! 바로 사용해도 좋아요.") }
    else { Write-WarnLine ($total.ToString() + "개 중 " + $pass.ToString() + "개 정상. 아래 '지금 할 한 가지'를 따라 하세요.") }

    # Docker Hub 로그인 = 합격/불합격이 아니라 '정보'. 로그인은 선택이라 안 해도 정상.
    if ($engine) {
        $user = (& docker info --format "{{.Username}}" 2>$null)
        Write-Host ""
        if ($user) {
            Write-Host ("  [정보] Docker Hub 로그인됨: " + $user) -ForegroundColor Cyan
        } else {
            Write-Host "  [정보] Docker Hub 로그인 안 됨 - 괜찮아요(선택 사항, 실패 아님)." -ForegroundColor Gray
            Write-Host "         Docker Hub = 도커 이미지(프로그램 꾸러미)를 받고 올리는 인터넷 창고예요." -ForegroundColor DarkGray
            Write-Host "         로그인 안 해도 받기는 됩니다. 내 것을 올릴 때만 로그인(전체기능 7번)." -ForegroundColor DarkGray
        }
    }

    # 지금 할 한 가지 (가장 중요한 다음 행동)
    Write-Section "지금 할 한 가지"
    if (-not $info.Installed) {
        Write-Host "  => INSTALL.bat 을 더블클릭해 Docker를 설치하세요." -ForegroundColor Cyan
    } elseif (-not $cli) {
        Write-Host "  => 컴퓨터를 한 번 다시 시작한 뒤 자가진단을 다시 해보세요." -ForegroundColor Cyan
    } elseif (-not $engine) {
        Write-Host "  => Docker가 꺼져 있어요." -ForegroundColor Cyan
        if (Confirm-YesNo "지금 바로 Docker를 켜볼까요?") {
            if (Start-DockerDesktop) { Write-Ok "이제 Docker를 사용할 수 있어요. RUN.bat -> [1] 자동 코스 추천!" }
        } else {
            Write-Info "RUN.bat -> [2] Docker 켜기 로 언제든 켤 수 있습니다."
        }
    } else {
        Write-Host "  => 준비 끝! RUN.bat 을 열어 [1] 자동 코스를 해보세요." -ForegroundColor Cyan
    }

    if ($engine) { Write-Section "디스크 사용량"; & docker system df }

    Write-Log ("selfcheck pass=" + $pass + "/" + $total)
}

# ---- 진입점: 창이 갑자기 닫혀 당황하지 않게, 끝에서 명시적으로 선택 ----
try {
    do {
        Invoke-Diagnostics
        Write-Host ""
        Write-Tip "결과를 캡처해 두면 도움 받을 때 좋아요. (logs 폴더에도 자동 기록)"
        Write-Host ""
        Write-Host "  다시 검사하려면  R  누르고 Enter   /   창을 닫으려면 그냥  Enter" -ForegroundColor White
        $again = Read-Trim "선택"
    } while ($again -match '^[rR]$')
} catch {
    Write-ErrLine ("예상치 못한 오류: " + $_.Exception.Message)
    Write-Log ("selfcheck error: " + $_.Exception.Message)
    Read-Host "Enter 키를 누르면 닫힙니다" | Out-Null
    exit 1
}
