# =====================================================================
#  Docker One-Click Kit - 시작하기 허브 (welcome.ps1)
#  UTF-8 BOM 저장 필수
# =====================================================================
. (Join-Path $PSScriptRoot 'common.ps1')

$script:Root = Split-Path $PSScriptRoot -Parent

function Launch-Bat($fileName) {
    $path = Join-Path $script:Root $fileName
    if (Test-Path $path) {
        Write-Info ("실행합니다: " + $fileName + " (새 창이 열립니다)")
        Start-Process -FilePath $path | Out-Null
    } else {
        Write-ErrLine ("파일을 찾을 수 없습니다: " + $fileName)
    }
}

function Show-Hub {
    Write-Header "시작하기"
    Write-Host "  터미널 없이 더블클릭만으로 Docker를 설치/실행/관리/제거할 수 있어요." -ForegroundColor Gray
    Write-Host ""

    $info = Get-DockerDesktopInfo
    if ($info.Installed) {
        Write-Host "  설치 상태: " -NoNewline; Write-Host ("설치됨 " + $(if ($info.Version) { "(v" + $info.Version + ")" } else { "" })) -ForegroundColor Green
        if (Test-EngineRunning) { Write-Host "  엔진 상태: " -NoNewline; Write-Host "켜짐 (사용 가능)" -ForegroundColor Green }
        else { Write-Host "  엔진 상태: " -NoNewline; Write-Host "꺼짐" -ForegroundColor Yellow }
    } else {
        Write-Host "  설치 상태: " -NoNewline; Write-Host "아직 설치 안 됨" -ForegroundColor Red
    }

    Write-Host ""
    if (-not $info.Installed) {
        Write-Host "  처음이세요? 순서: [1] 설치 -> [2] 실행 -> 자동 코스" -ForegroundColor Cyan
    } else {
        Write-Host "  평소엔 [2] 실행/관리 만 누르면 됩니다." -ForegroundColor Cyan
    }
    Write-Host ""
    Write-Host "    [1] 설치하기        (처음 한 번)"
    Write-Host "    [2] 실행 / 관리하기  (평소 사용)  << 추천" -ForegroundColor White
    Write-Host "    [3] 자가진단         (문제가 있는지 점검)"
    Write-Host "    [4] 완전 제거"
    Write-Host ""
    Write-Host "    [5] 도움말 (첫 실행이 막힐 때 / 권한 / 문제 해결)"
    Write-Host "    [6] 공식 사이트 / 문서 열기"
    Write-Host "    [7] Docker가 뭐예요? (쉬운 설명)"
    Write-Host "    [0] 닫기" -ForegroundColor DarkGray
    Write-Host ""
}

function Show-Help {
    Write-Header "도움말"
    Write-Section "첫 실행 때 파란 창 'Windows가 PC를 보호했습니다'가 뜨면"
    Write-Host "  1) 창에서  '추가 정보(More info)'  를 클릭" -ForegroundColor Gray
    Write-Host "  2) 아래에 생기는  '실행(Run anyway)'  을 클릭" -ForegroundColor Gray
    Write-Host "  => 이 키트는 Windows 기본 도구(PowerShell)만 쓰며, 외부 비밀번호를 저장하지 않습니다." -ForegroundColor Gray

    Write-Section "'관리자 권한(UAC)' 파란 창이 뜨면"
    Write-Host "  설치/제거에는 권한이 필요합니다.  [예]  를 눌러주세요." -ForegroundColor Gray

    Write-Section "Docker가 안 켜질 때"
    Write-Host "  1) [3] 자가진단 으로 상태 확인" -ForegroundColor Gray
    Write-Host "  2) 컴퓨터 다시 시작 후 재시도" -ForegroundColor Gray
    Write-Host "  3) 그래도 안 되면 공식 문제 해결 문서 열기:" -ForegroundColor Gray
    if (Confirm-YesNo "공식 문제 해결 문서를 지금 열까요?") { Open-Url $global:DockerUrls.Troubleshoot }
}

function Explain {
    Write-Title "Docker가 뭐예요? (왕초보용)"
    Write-Host "  Docker는 프로그램을 '컨테이너'라는 상자에 담아 어디서나 똑같이 실행하는 도구예요." -ForegroundColor Gray
    Write-Host "  - 이미지: 프로그램이 든 설계도 / 컨테이너: 그걸 실제로 실행한 것" -ForegroundColor Gray
    Write-Host "  - Docker Hub: 이미지를 받고 올리는 앱스토어 / Docker Desktop: Windows용 본체" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  추천 순서: [1] 설치 -> [2] 실행 -> 자동 코스 로 작동 확인" -ForegroundColor Cyan
}

function Links {
    Write-Host ""
    Write-Host "    1) 공식 홈페이지     2) 시작 가이드"
    Write-Host "    3) 공식 문서         4) Docker Hub"
    Write-Host "    0) 뒤로"
    $s = Read-Menu "번호를 누르고 Enter"
    switch ($s) {
        '1' { Open-Url $global:DockerUrls.Home }
        '2' { Open-Url $global:DockerUrls.GetStarted }
        '3' { Open-Url $global:DockerUrls.Docs }
        '4' { Open-Url $global:DockerUrls.Hub }
        default { Write-Info "취소" }
    }
}

function Main {
    while ($true) {
        Show-Hub
        $c = Read-Menu "번호를 누르고 Enter"
        if (Test-ExitWord $c) { Write-Info "닫습니다."; return }
        switch ($c) {
            '1' { Launch-Bat 'INSTALL.bat';   Pause-Return }
            '2' { Launch-Bat 'RUN.bat';       Pause-Return }
            '3' { Launch-Bat '자가진단.bat';  Pause-Return }
            '4' { Launch-Bat 'UNINSTALL.bat'; Pause-Return }
            '5' { Show-Help;  Pause-Return }
            '6' { Links;      Pause-Return }
            '7' { Explain;    Pause-Return }
            default { Write-WarnLine "화면에 있는 번호를 입력하세요."; Pause-Return }
        }
    }
}

try { Main }
catch {
    Write-ErrLine ("예상치 못한 오류: " + $_.Exception.Message)
    Write-Log ("welcome error: " + $_.Exception.Message)
    Pause-Return
    exit 1
}
