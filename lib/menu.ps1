# =====================================================================
#  Docker One-Click Kit - 실행/관리 메뉴 (menu.ps1)
#  UTF-8 BOM 저장 필수
# =====================================================================
. (Join-Path $PSScriptRoot 'common.ps1')

# 엔진이 켜져 있는지 확인하고, 아니면 시작 제안
function Ensure-Engine {
    if (Test-EngineRunning) { return $true }
    Write-WarnLine "Docker가 아직 꺼져 있어요."
    if (Confirm-YesNo "지금 Docker를 켤까요?") { return (Start-DockerDesktop) }
    Write-Info "쉬운 메뉴에서 [2] Docker 켜기 를 누르면 켜집니다."
    return $false
}

# ======================= 화면: 쉬운 메뉴 =======================
function Show-SimpleMenu {
    Write-Header "실행 / 관리"

    # 상태 + '지금 할 한 가지'를 위해 한 번만 점검
    $cli = Test-DockerCli
    $engine = $false
    if ($cli) { $engine = Test-EngineRunning }

    if (-not $cli)   { Write-Host "  지금 상태: " -NoNewline; Write-Host "아직 설치 안 됨" -ForegroundColor Red }
    elseif ($engine) { Write-Host "  지금 상태: " -NoNewline; Write-Host "Docker 켜짐 (사용 가능)" -ForegroundColor Green }
    else             { Write-Host "  지금 상태: " -NoNewline; Write-Host "Docker 꺼짐" -ForegroundColor Yellow }

    # 지금 할 한 가지 (다음에 누를 번호를 콕 집어줌)
    if (-not $cli)        { Write-Host "  -> 먼저 INSTALL.bat 으로 설치하세요." -ForegroundColor Cyan }
    elseif (-not $engine) { Write-Host "  -> 지금은 [2] Docker 켜기 를 누르세요." -ForegroundColor Cyan }
    else                  { Write-Host "  -> 처음이면 [1] 자동 코스 를 누르세요." -ForegroundColor Cyan }

    Write-Host ""
    Write-Host "  아래에서 번호를 누르고 Enter 를 누르세요." -ForegroundColor Gray
    Write-Host ""
    Write-Host "  [1] 자동 코스   <- 처음이면 이것! (켜기부터 작동확인까지 자동)" -ForegroundColor White
    Write-Host "  [2] Docker 켜기          [3] Docker 끄기"
    Write-Host ""
    Write-Host "  -- 도커로 앱 써보기 --" -ForegroundColor Magenta
    Write-Host "  [4] 앱 실행하기 (인기 앱 골라서 실행 + 새 앱 추가)" -ForegroundColor White
    Write-Host ""
    Write-Host "  [5] 지금 상태 자세히     [6] Docker가 뭐예요? (쉬운 설명)"
    Write-Host "  [7] 전체 기능 보기  - 이미지 검색 / 받기 / 로그인 / 청소 / 보안검사 ..." -ForegroundColor DarkCyan
    Write-Host "  [0] 종료" -ForegroundColor DarkGray
    Write-Host ""
}

# ======================= 화면: 전체 기능 =======================
function Show-FullMenu {
    Write-Header "전체 기능"
    Write-Host "  현재 위치: 전체 기능   (쉬운 메뉴로 돌아가려면 0)" -ForegroundColor DarkGray
    if (Test-DockerCli) {
        if (Test-EngineRunning) { Write-Host "  지금 상태: " -NoNewline; Write-Host "Docker 켜짐" -ForegroundColor Green }
        else { Write-Host "  지금 상태: " -NoNewline; Write-Host "Docker 꺼짐 (1번으로 켜기)" -ForegroundColor Yellow }
    }
    Write-Host ""
    Write-Host "  [ 켜고 끄기 ]" -ForegroundColor Magenta
    Write-Host "    1) Docker 켜기   2) 끄기   3) 다시 켜기(재시작)   4) 상태 자세히"
    Write-Host "  [ 버전 ]" -ForegroundColor Magenta
    Write-Host "    5) 버전 확인     6) 버전 업데이트"
    Write-Host "  [ 계정 (Docker Hub) ]" -ForegroundColor Magenta
    Write-Host "    7) 로그인        8) 로그아웃   9) 로그인 상태 확인"
    Write-Host "  [ 프로그램 꾸러미(이미지) / 실행중인 것(컨테이너) ]" -ForegroundColor Magenta
    Write-Host "   10) 내려받은 목록  11) 실행중/멈춘 목록  12) 인터넷에서 내려받기(pull)"
    Write-Host "   13) 둘러보기       14) 작동 테스트       23) 이미지 검색(Docker Hub에서 찾기) <- NEW"
    Write-Host "  [ 청소 / 점검 ]" -ForegroundColor Magenta
    Write-Host "   15) 차지한 용량    16) 청소(안 쓰는 찌꺼기 정리)   17) 보안 검사(scout)"
    Write-Host "  [ 만들기 / 문서 ]" -ForegroundColor Magenta
    Write-Host "   18) Compose 도움말 19) 만들기 문서 열기   20) 공식 사이트 열기"
    Write-Host "   21) Docker가 뭐예요?(쉬운 설명)   22) 앱 실행하기 (레시피 런처) <- 추천!"
    Write-Host ""
    Write-Host "    0) 뒤로 가기 (쉬운 메뉴로)" -ForegroundColor DarkGray
    Write-Host ""
}

# ---------------- 자동 코스 (처음 사용자) ----------------
function Start-AutoCourse {
    Write-Header "자동 코스 (처음 사용자용)"
    Write-Host "  아래 순서대로 따라가기만 하면 됩니다. 멈추고 싶으면 창을 닫으세요." -ForegroundColor Gray

    Write-Section "1단계: Docker가 설치되어 있는지 확인"
    $info = Get-DockerDesktopInfo
    if (-not $info.Installed) {
        Write-ErrLine "아직 Docker가 설치되어 있지 않아요."
        Write-Info "이 창을 닫고, 폴더에서 'INSTALL.bat' 을 먼저 더블클릭해 설치해 주세요."
        Pause-Return; return
    }
    Write-Ok ("설치됨 (버전 " + $(if ($info.Version) { $info.Version } else { "확인" }) + ")")
    Start-Sleep -Milliseconds 1200

    Write-Section "2단계: Docker 켜기"
    Write-Safe "프로그램을 켜는 것뿐이라 안전합니다. 처음엔 1~2분 걸릴 수 있어요."
    if (-not (Start-DockerDesktop)) {
        Write-WarnLine "켜는 데 실패했어요. 컴퓨터를 다시 시작한 뒤 다시 해보세요."
        Pause-Return; return
    }
    Start-Sleep -Milliseconds 1200

    Write-Section "3단계: 제대로 되나 확인 (작동 테스트)"
    Write-Safe "아주 작은 테스트용 프로그램을 한 번 실행하고 바로 지웁니다. 안전합니다."
    & docker run --rm hello-world
    if ($LASTEXITCODE -eq 0) { Write-Ok "성공! Docker가 정상 작동합니다. 축하해요!"; Write-Log "auto-course hello-world OK" }
    else { Write-WarnLine "테스트가 실패했어요."; Show-DockerHint }
    Start-Sleep -Milliseconds 1200

    Write-Section "끝! 이제 할 수 있는 것들"
    Write-Host "  - 앱 실행하기(인기 앱)   : 쉬운 메뉴 [4]" -ForegroundColor Gray
    Write-Host "  - 검색·받기·로그인·청소 : 쉬운 메뉴 [7] 전체 기능" -ForegroundColor Gray
    Write-Tip "평소엔 RUN.bat 만 더블클릭하면 됩니다."
    Pause-Return
}

# ---------------- 동작 함수 (기능 보존) ----------------

function Do-Start   { Start-DockerDesktop | Out-Null }
function Do-Stop    { Stop-DockerDesktop }
function Do-Restart {
    Stop-DockerDesktop
    Start-Sleep -Seconds 3
    Start-DockerDesktop | Out-Null
}

function Do-Status {
    if (-not (Ensure-Engine)) { return }
    Write-Step "어떤 Docker에 연결됐는지 (context)"
    & docker context ls
    Write-Step "요약 정보"
    & docker info --format "서버버전: {{.ServerVersion}} / 실행중: {{.ContainersRunning}}개 / 전체 컨테이너: {{.Containers}}개 / 이미지: {{.Images}}개"
}

function Do-Versions {
    Write-Step "버전 정보"
    if (-not (Test-DockerCli)) { Write-ErrLine "docker 명령을 찾을 수 없습니다. 먼저 설치하세요."; Show-DockerHint; return }
    & docker --version
    & docker compose version
    try { & docker buildx version } catch {}
    try { & docker scout version } catch { Write-Info "(scout 미설치)" }
    $info = Get-DockerDesktopInfo
    if ($info.Version) { Write-Info ("Docker Desktop 앱 버전: " + $info.Version) }
}

function Do-Update {
    Write-Step "버전 업데이트"
    if (Test-Winget) {
        Write-Info "winget으로 업그레이드를 시도합니다... (관리자 권한 창이 뜰 수 있어요)"
        & winget upgrade -e --id Docker.DockerDesktop --accept-source-agreements --accept-package-agreements
        Write-Tip "권한 문제로 막히면 RUN을 닫고 INSTALL.bat -> '업그레이드'를 쓰세요."
    } else {
        Write-Info "이 PC에는 winget이 없어 자동 업데이트 대신 안내 페이지를 엽니다."
        $info = Get-DockerDesktopInfo
        if ($info.Version) { Write-Info ("현재 설치된 버전: " + $info.Version) }
        Write-Info "최신 버전을 받은 뒤 설치 프로그램을 실행하면 제자리 업데이트됩니다."
        Open-Url $global:DockerUrls.ReleaseNotes
        Open-Url $global:DockerUrls.Desktop
    }
}

function Do-Login {
    if (-not (Test-DockerCli)) { Write-ErrLine "docker 미설치"; return }
    Write-Step "Docker Hub 로그인"
    Write-Info "아이디(또는 이메일)와 비밀번호를 물어봅니다. (영어로 물어봐도 그대로 입력하면 됩니다)"
    Write-Safe "비밀번호 대신 액세스 토큰 사용을 권장합니다. 입력값은 이 키트가 저장하지 않습니다."
    & docker login
    if ($LASTEXITCODE -eq 0) { Write-Ok "로그인 성공"; Write-Log "docker login OK" } else { Write-WarnLine "로그인이 완료되지 않았습니다."; Show-DockerHint }
}

function Do-Logout {
    if (-not (Test-DockerCli)) { Write-ErrLine "docker 미설치"; return }
    Write-Step "Docker Hub 로그아웃"
    & docker logout
}

function Do-WhoAmI {
    if (-not (Ensure-Engine)) { return }
    Write-Step "로그인 상태 확인"
    $user = & docker info --format "{{.Username}}" 2>$null
    if ($user) { Write-Ok ("로그인됨: " + $user) }
    else { Write-Info "로그인되어 있지 않습니다. (전체 기능 7번으로 로그인)" }
}

function Do-Images { if (-not (Ensure-Engine)) { return }; Write-Step "내려받은 이미지(프로그램 꾸러미) 목록"; & docker images }
function Do-Ps     { if (-not (Ensure-Engine)) { return }; Write-Step "컨테이너(실행중/멈춘 것) 목록"; & docker ps -a }

function Do-Pull {
    if (-not (Ensure-Engine)) { return }
    $img = Read-Trim "받을 이미지 이름 (예: hello-world, ubuntu, nginx:latest / 취소는 그냥 Enter)"
    if ([string]::IsNullOrWhiteSpace($img)) { Write-Info "취소했습니다."; return }
    Write-Step ("인터넷에서 내려받습니다: " + $img)
    Write-Safe "내려받기만 합니다. 컴퓨터에 다른 변화는 없어요."
    & docker pull $img
    if ($LASTEXITCODE -ne 0) { Show-DockerHint }
}

function Do-Explore {
    if (-not (Ensure-Engine)) { return }
    Write-Section "둘러보기"
    Write-Host "    1) 이미지(내려받은 꾸러미)   2) 컨테이너(실행중/멈춘 것)"
    Write-Host "    3) 볼륨(저장 데이터)         4) 네트워크"
    Write-Host "    0) 뒤로"
    $s = Read-Menu "번호를 누르고 Enter"
    switch ($s) {
        '1' { & docker images }
        '2' { & docker ps -a }
        '3' { & docker volume ls }
        '4' { & docker network ls }
        default { Write-Info "뒤로 갑니다." }
    }
}

function Do-HelloWorld {
    if (-not (Ensure-Engine)) { return }
    Write-Step "작동 테스트 (제대로 되나 확인)"
    Write-Safe "작은 테스트 프로그램을 한 번 실행하고 바로 지웁니다. 안전합니다."
    & docker run --rm hello-world
    if ($LASTEXITCODE -eq 0) { Write-Ok "정상입니다! Docker가 잘 작동합니다." }
    else { Write-WarnLine "테스트가 실패했습니다."; Show-DockerHint }
}

function Do-DiskUsage { if (-not (Ensure-Engine)) { return }; Write-Step "Docker가 차지한 용량"; & docker system df }

function Do-Prune {
    if (-not (Ensure-Engine)) { return }
    Write-Section "청소 (안 쓰는 찌꺼기 정리)"
    Write-Host "    1) 기본 청소  - 멈춘 컨테이너, 떠도는 이미지, 안 쓰는 네트워크, 빌드 찌꺼기 삭제"
    Write-Host "    2) 강한 청소  - 위 + 사용하지 않는 모든 이미지까지 삭제"
    Write-Host "    0) 취소"
    Write-Safe "볼륨(저장된 데이터)은 안전을 위해 삭제하지 않습니다."
    $s = Read-Menu "번호를 누르고 Enter"
    switch ($s) {
        '1' { if (Confirm-YesNo "기본 청소를 진행할까요?") { & docker system prune -f; Write-Log "prune basic" } }
        '2' {
            Write-WarnLine "사용하지 않는 모든 이미지가 삭제됩니다. 다시 받아야 할 수 있어요."
            if (Confirm-YesNo "강한 청소를 진행할까요?") { & docker system prune -a -f; Write-Log "prune -a" }
        }
        default { Write-Info "취소" }
    }
}

function Do-Scout {
    if (-not (Ensure-Engine)) { return }
    Write-Step "보안 검사 (Docker Scout)"
    $null = & docker scout version 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-WarnLine "Docker Scout이 준비되지 않았습니다. 안내 페이지를 엽니다."
        Open-Url $global:DockerUrls.Scout
        return
    }
    $img = Read-Trim "검사할 이미지 이름 (예: nginx:latest / 취소는 그냥 Enter)"
    if ([string]::IsNullOrWhiteSpace($img)) { Write-Info "취소했습니다."; return }
    Write-Info ("실행: docker scout quickview " + $img)
    & docker scout quickview $img
    if (Confirm-YesNo "보안 약점(취약점)을 자세히 볼까요?") { & docker scout cves $img }
}

function Do-ComposeHelp {
    if (-not (Test-DockerCli)) { Write-ErrLine "docker 미설치"; return }
    Write-Step "Docker Compose 도움말"
    & docker compose version
    Write-Info "현재 폴더에서 compose 파일을 찾는 중..."
    $found = Get-ChildItem -Path (Get-Location) -File -ErrorAction SilentlyContinue |
             Where-Object { $_.Name -in @("docker-compose.yml","docker-compose.yaml","compose.yml","compose.yaml") }
    if ($found) {
        Write-Ok ("찾음: " + ($found.Name -join ", "))
        Write-Info "자주 쓰는 명령: docker compose up -d  /  docker compose ps  /  docker compose down"
    } else {
        Write-Info "이 폴더에는 compose 파일이 없습니다. 예제는 awesome-compose를 참고하세요."
        if (Confirm-YesNo "awesome-compose 예제 페이지를 열까요?") { Open-Url $global:DockerUrls.AwesomeCompose }
    }
}

function Do-OpenRefDocs {
    Write-Section "만들기 문서"
    Write-Host "    1) Dockerfile 작성법     2) Compose 파일 작성법"
    Write-Host "    0) 뒤로"
    $s = Read-Menu "번호를 누르고 Enter"
    switch ($s) {
        '1' { Open-Url $global:DockerUrls.Dockerfile }
        '2' { Open-Url $global:DockerUrls.ComposeFile }
        default { Write-Info "뒤로 갑니다." }
    }
}

function Do-OpenLinks {
    Write-Section "공식 사이트 / 문서 열기"
    Write-Host "    1) 공식 문서(docs)        2) Docker Hub"
    Write-Host "    3) 내 대시보드(app)       4) 시작 가이드(get-started)"
    Write-Host "    5) Docker Scout 문서      6) 서비스 상태(status)"
    Write-Host "    7) 요금제(pricing)        8) 문제 해결(troubleshoot)"
    Write-Host "    0) 뒤로"
    $s = Read-Menu "번호를 누르고 Enter"
    switch ($s) {
        '1' { Open-Url $global:DockerUrls.Docs }
        '2' { Open-Url $global:DockerUrls.Hub }
        '3' { Open-Url $global:DockerUrls.Dashboard }
        '4' { Open-Url $global:DockerUrls.GetStarted }
        '5' { Open-Url $global:DockerUrls.Scout }
        '6' { Open-Url $global:DockerUrls.Status }
        '7' { Open-Url $global:DockerUrls.Pricing }
        '8' { Open-Url $global:DockerUrls.Troubleshoot }
        default { Write-Info "뒤로 갑니다." }
    }
}

function Do-Explain {
    Write-Title "Docker가 뭐예요? 왜 써요? (왕초보용)"
    Write-Host "  한 줄: 프로그램을 '상자(컨테이너)'에 통째로 담아, 내 PC에 직접 설치하지 않고 바로 실행하는 도구." -ForegroundColor Gray
    Write-Host "  좋은 점: 복잡한 설치 없이 / 어디서나 똑같이 / 다 쓰면 상자만 버리면 깔끔." -ForegroundColor Gray
    Write-Host ""
    Write-Host "  [ 핵심 단어 ]" -ForegroundColor Magenta
    Write-Host "  - 이미지(image)      : 프로그램이 든 '설계도/꾸러미' (예: nginx 웹서버, mysql DB)" -ForegroundColor Gray
    Write-Host "  - 컨테이너(container) : 이미지를 '실제로 켠 것'. 켜고 끌 수 있어요." -ForegroundColor Gray
    Write-Host "  - Docker Hub         : 이미지를 받고 올리는 '인터넷 창고/앱 스토어'(hub.docker.com)." -ForegroundColor Gray
    Write-Host "                         로그인은 선택! 안 해도 받기는 됩니다." -ForegroundColor DarkGray
    Write-Host "  - Docker Desktop     : 위 모든 걸 Windows에서 쉽게 쓰게 해주는 프로그램." -ForegroundColor Gray
    Write-Host ""
    Write-Host "  [ 실제로 어떻게 써요? (개념만) ]" -ForegroundColor Magenta
    Write-Host "  1) 받기   docker pull nginx     (인터넷 창고에서 꾸러미 받기)" -ForegroundColor Gray
    Write-Host "  2) 켜기   docker run nginx      (꾸러미를 상자로 실행)" -ForegroundColor Gray
    Write-Host "  3) 보기   docker ps            (켜져 있는 상자 목록)" -ForegroundColor Gray
    Write-Host "  4) 끄고 지우기  docker stop / docker rm" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  >> 글로만 보면 어렵죠. 쉬운 메뉴 [4] 앱 실행하기로 진짜 앱(웹서버 등)을 바로 띄워보세요!" -ForegroundColor Cyan
}

# 공용 레시피 실행기: 올바른 옵션(-p/-v/-e)으로 대신 실행 + 브라우저 + 정리 안내
function Invoke-Recipe($title, $name, $image, $portMap, $volumes, $envPairs, $url, $note) {
    Write-Title ("앱 실행: " + $title)
    if ($note) { Write-Host ("  " + $note) -ForegroundColor Gray }
    Write-Safe "끝나고 멈춤/지우기까지 안내합니다."
    if (-not (Confirm-YesNo "지금 실행할까요?")) { Write-Info "취소했습니다."; return }

    & docker rm -f $name 2>$null | Out-Null   # 같은 이름이 남아있으면 정리

    # 포트 자동 감지: 바깥 포트가 이미 쓰이는 중이면 빈 포트로 자동 변경 (+ 주소도 같이 변경)
    if ($portMap -match '^(\d+):(\d+)$') {
        $hp = [int]$matches[1]; $cp = $matches[2]
        if (-not (Test-PortFree $hp)) {
            $np = Get-FreePort ($hp + 1)
            if ($np -gt 0) {
                Write-WarnLine ("포트 " + $hp + " 가 이미 사용 중이라 " + $np + " 로 자동 변경했어요.")
                $portMap = "" + $np + ":" + $cp
                if ($url) { $url = $url -replace (":" + $hp + "$"), (":" + $np) }
            } else {
                Write-WarnLine ("빈 포트를 못 찾았어요. 그래도 " + $hp + " 로 시도합니다.")
            }
        }
    }

    $dargs = @('run','-d','--name', $name)
    if ($portMap) { $dargs += @('-p', $portMap) }
    if ($volumes) { foreach ($v in $volumes) { $dargs += @('-v', $v) } }
    if ($envPairs) { foreach ($e in $envPairs) { $dargs += @('-e', $e) } }
    $dargs += $image

    Write-Step ("실행한 명령: docker " + ($dargs -join ' '))
    Write-Info "처음엔 이미지를 받느라 몇 초~몇 분 걸릴 수 있어요. 기다려 주세요..."
    & docker @dargs
    if ($LASTEXITCODE -ne 0) {
        Write-WarnLine "실행하지 못했어요. 포트가 이미 쓰이는 중이거나 받기에 실패했을 수 있어요."
        & docker rm -f $name 2>$null | Out-Null
        Show-DockerHint
        return
    }
    Start-Sleep -Seconds 2
    if ($url) {
        Write-Ok ("실행됐어요! 브라우저에서 열립니다: " + $url)
        Write-Info "화면이 바로 안 뜨면 10~20초 뒤 새로고침(F5) 하세요(앱이 켜지는 중)."
        Open-Url $url
    } else {
        Write-Ok "실행됐어요!"
    }
    Write-Host ""
    Write-Host ("  멈추기: docker stop " + $name + "    다시 켜기: docker start " + $name) -ForegroundColor DarkGray
    Write-Log ("recipe run " + $name)
    if (Confirm-YesNo "구경 다 했으면 지금 지울까요? (저장된 데이터도 함께 삭제)") {
        & docker rm -f $name | Out-Null
        Write-Ok "지웠습니다."
    } else {
        Write-Info ("그대로 둡니다. 나중에 지우려면: docker rm -f " + $name + "  (또는 앱 실행하기 -> 9번)")
    }
}

# 리눅스 놀이터 (대화형: 끝나면 자동 삭제)
function Start-UbuntuPlayground {
    Write-Title "Ubuntu 리눅스 놀이터"
    Write-Host "  리눅스 명령을 연습해보세요. 예) ls  /  pwd  /  echo hello  /  cat /etc/os-release" -ForegroundColor Gray
    Write-Host "  다 쓰면  exit  를 입력하면 상자가 자동으로 사라집니다(흔적 없음)." -ForegroundColor Gray
    Write-Safe "임시 상자라 끝나면 깔끔히 지워집니다."
    if (-not (Confirm-YesNo "리눅스 놀이터에 들어갈까요?")) { return }
    & docker run --rm -it ubuntu bash
    Write-Ok "놀이터를 나왔습니다(상자 삭제됨)."
}

# 지금 실행 중인 앱 보기/지우기
function Show-RunningApps {
    Write-Title "지금 실행 중인 앱(상자)"
    & docker ps
    Write-Host ""
    $n = Read-Trim "지울 앱 이름 입력 (안 지우면 그냥 Enter)"
    if (-not [string]::IsNullOrWhiteSpace($n)) {
        if (Confirm-YesNo ("'" + $n + "' 을(를) 지울까요?")) { & docker rm -f $n | Out-Null; Write-Ok "지웠습니다." }
    }
}

# 앱 레시피 런처 (인기 앱을 골라 바로 실행)
# ----- 앱 목록(레시피) 파일: recipes.txt (키트 폴더). 코드 없이 메모장/화면으로 편집 -----
function Get-RecipesPath { return (Join-Path (Split-Path $PSScriptRoot -Parent) 'recipes.txt') }

function Save-Recipes($list) {
    $path = Get-RecipesPath
    $sb = @()
    $sb += "# Docker 원클릭 키트 - 앱 목록 (레시피)"
    $sb += "# 형식:  이름 | 설명 | 이미지 | 포트 | 저장(여러개는 쉼표) | 설정(여러개는 쉼표) | 주소"
    $sb += "# 예:    nginx | 웹서버 | nginx | 8080:80 |  |  | http://localhost:8080"
    $sb += "# 안 쓰는 칸은 비워두세요. 줄 맨 앞 #은 설명(무시). 한 줄이 앱 하나."
    foreach ($r in $list) { $sb += (($r.Name, $r.Desc, $r.Image, $r.Port, $r.Vol, $r.Env, $r.Url) -join ' | ') }
    $text = ($sb -join "`r`n") + "`r`n"
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($true)))
}

function Initialize-Recipes {
    if (Test-Path (Get-RecipesPath)) { return }
    $defaults = @(
        [pscustomobject]@{ Name='nginx';        Desc='웹서버 맛보기 (가장 가벼움)';       Image='nginx';                          Port='8080:80';   Vol='';                                                              Env='';                       Url='http://localhost:8080' }
        [pscustomobject]@{ Name='Portainer';    Desc='도커를 마우스로 관리하는 웹 화면';  Image='portainer/portainer-ce:latest';  Port='9000:9000'; Vol='/var/run/docker.sock:/var/run/docker.sock,portainer_data:/data'; Env='';                       Url='http://localhost:9000' }
        [pscustomobject]@{ Name='n8n';          Desc='노코드 자동화 도구';                Image='n8nio/n8n';                      Port='5678:5678'; Vol='n8n_data:/home/node/.n8n';                                      Env='';                       Url='http://localhost:5678' }
        [pscustomobject]@{ Name='code-server';  Desc='브라우저 속 VS Code (비번 docker)'; Image='codercom/code-server:latest';    Port='8443:8080'; Vol='codeserver_data:/home/coder';                                   Env='PASSWORD=docker';        Url='http://localhost:8443' }
        [pscustomobject]@{ Name='PostgreSQL';   Desc='개발용 데이터베이스 (브라우저 없음)'; Image='postgres:16';                  Port='5432:5432'; Vol='pg_data:/var/lib/postgresql/data';                              Env='POSTGRES_PASSWORD=docker'; Url='' }
        [pscustomobject]@{ Name='Uptime Kuma';  Desc='사이트가 살아있나 감시';            Image='louislam/uptime-kuma:1';         Port='3001:3001'; Vol='uptimekuma_data:/app/data';                                     Env='';                       Url='http://localhost:3001' }
    )
    Save-Recipes $defaults
}

function Read-Recipes {
    $path = Get-RecipesPath
    $list = @()
    if (-not (Test-Path $path)) { return $list }
    $text = [System.IO.File]::ReadAllText($path)
    foreach ($line in ($text -split "`r?`n")) {
        $t = $line.Trim()
        if ($t -eq "" -or $t.StartsWith("#")) { continue }
        $p = @(($t -split '\|') | ForEach-Object { $_.Trim() })
        while ($p.Count -lt 7) { $p += "" }
        if ($p[0] -eq "" -or $p[2] -eq "") { continue }   # 이름/이미지 없으면 건너뜀
        $list += [pscustomobject]@{ Name=$p[0]; Desc=$p[1]; Image=$p[2]; Port=$p[3]; Vol=$p[4]; Env=$p[5]; Url=$p[6] }
    }
    return @($list)
}

# 미리 설정이 다 채워진 인기 앱 카탈로그 (타이핑 없이 골라 담기용)
function Get-AppCatalog {
    return @(
        # 웹서버
        [pscustomobject]@{ Cat='웹서버'; Name='nginx';         Desc='웹서버 맛보기 (가장 가벼움)';  Image='nginx'; Port='8080:80'; Vol=''; Env=''; Url='http://localhost:8080' }
        [pscustomobject]@{ Cat='웹서버'; Name='Apache(httpd)'; Desc='또 다른 웹서버';               Image='httpd'; Port='8081:80'; Vol=''; Env=''; Url='http://localhost:8081' }
        [pscustomobject]@{ Cat='웹서버'; Name='Caddy';         Desc='자동 HTTPS 웹서버';            Image='caddy'; Port='8088:80'; Vol=''; Env=''; Url='http://localhost:8088' }
        # 도커 관리/모니터
        [pscustomobject]@{ Cat='도커 관리'; Name='Portainer';   Desc='도커를 마우스로 관리하는 웹 화면'; Image='portainer/portainer-ce:latest'; Port='9000:9000'; Vol='/var/run/docker.sock:/var/run/docker.sock,portainer_data:/data'; Env=''; Url='http://localhost:9000' }
        [pscustomobject]@{ Cat='도커 관리'; Name='Dozzle';      Desc='도커 로그 실시간 보기';        Image='amir20/dozzle:latest'; Port='9999:8080'; Vol='/var/run/docker.sock:/var/run/docker.sock:ro'; Env=''; Url='http://localhost:9999' }
        [pscustomobject]@{ Cat='도커 관리'; Name='Uptime Kuma'; Desc='사이트가 살아있나 감시';       Image='louislam/uptime-kuma:1'; Port='3001:3001'; Vol='uptimekuma_data:/app/data'; Env=''; Url='http://localhost:3001' }
        [pscustomobject]@{ Cat='도커 관리'; Name='Netdata';     Desc='실시간 시스템 모니터';         Image='netdata/netdata:latest'; Port='19999:19999'; Vol=''; Env=''; Url='http://localhost:19999' }
        # 개발 도구
        [pscustomobject]@{ Cat='개발 도구'; Name='code-server'; Desc='브라우저 속 VS Code (비번 docker)'; Image='codercom/code-server:latest'; Port='8443:8080'; Vol='codeserver_data:/home/coder'; Env='PASSWORD=docker'; Url='http://localhost:8443' }
        [pscustomobject]@{ Cat='개발 도구'; Name='Gitea';       Desc='가벼운 Git 서버(코드 저장소)'; Image='gitea/gitea:latest'; Port='3000:3000'; Vol='gitea_data:/data'; Env=''; Url='http://localhost:3000' }
        [pscustomobject]@{ Cat='개발 도구'; Name='Adminer';     Desc='데이터베이스 관리 화면';       Image='adminer:latest'; Port='8086:8080'; Vol=''; Env=''; Url='http://localhost:8086' }
        [pscustomobject]@{ Cat='개발 도구'; Name='IT-Tools';    Desc='개발 잡도구 모음(변환/생성기)'; Image='corentinth/it-tools:latest'; Port='8084:80'; Vol=''; Env=''; Url='http://localhost:8084' }
        [pscustomobject]@{ Cat='개발 도구'; Name='CyberChef';   Desc='데이터 인코딩/변환 도구';      Image='mpepping/cyberchef:latest'; Port='8000:8000'; Vol=''; Env=''; Url='http://localhost:8000' }
        [pscustomobject]@{ Cat='개발 도구'; Name='draw.io';     Desc='다이어그램/순서도 그리기';     Image='jgraph/drawio:latest'; Port='8089:8080'; Vol=''; Env=''; Url='http://localhost:8089' }
        [pscustomobject]@{ Cat='개발 도구'; Name='Stirling-PDF'; Desc='브라우저에서 PDF 편집';       Image='stirlingtools/stirling-pdf:latest'; Port='8085:8080'; Vol=''; Env=''; Url='http://localhost:8085' }
        [pscustomobject]@{ Cat='개발 도구'; Name='pgAdmin';     Desc='PostgreSQL 관리 화면';         Image='dpage/pgadmin4:latest'; Port='8209:80'; Vol='pgadmin_data:/var/lib/pgadmin'; Env='PGADMIN_DEFAULT_EMAIL=admin@admin.com,PGADMIN_DEFAULT_PASSWORD=docker'; Url='http://localhost:8209' }
        [pscustomobject]@{ Cat='개발 도구'; Name='RedisInsight'; Desc='Redis 관리 화면';             Image='redis/redisinsight:latest'; Port='5540:5540'; Vol='redisinsight_data:/data'; Env=''; Url='http://localhost:5540' }
        # 자동화 / AI
        [pscustomobject]@{ Cat='자동화/AI'; Name='n8n';        Desc='노코드 자동화 도구';           Image='n8nio/n8n'; Port='5678:5678'; Vol='n8n_data:/home/node/.n8n'; Env=''; Url='http://localhost:5678' }
        [pscustomobject]@{ Cat='자동화/AI'; Name='Open WebUI'; Desc='AI 채팅 화면 (별도 AI엔진 필요)'; Image='ghcr.io/open-webui/open-webui:main'; Port='3005:8080'; Vol='openwebui_data:/app/backend/data'; Env=''; Url='http://localhost:3005' }
        [pscustomobject]@{ Cat='자동화/AI'; Name='Ollama';     Desc='로컬 AI 엔진 (무겁고 모델 별도 받음)'; Image='ollama/ollama:latest'; Port='11434:11434'; Vol='ollama_data:/root/.ollama'; Env=''; Url='' }
        [pscustomobject]@{ Cat='자동화/AI'; Name='LibreTranslate'; Desc='AI 번역 (처음엔 모델 받느라 느림)'; Image='libretranslate/libretranslate:latest'; Port='8213:5000'; Vol=''; Env=''; Url='http://localhost:8213' }
        [pscustomobject]@{ Cat='자동화/AI'; Name='SearXNG';    Desc='개인정보 보호 메타검색';       Image='searxng/searxng:latest'; Port='8214:8080'; Vol='searxng_data:/etc/searxng'; Env=''; Url='http://localhost:8214' }
        # 노트 / 문서 / 파일
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Memos';      Desc='가벼운 메모/노트';        Image='neosmemo/memos:stable'; Port='5230:5230'; Vol='memos_data:/var/opt/memos'; Env=''; Url='http://localhost:5230' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='FreshRSS';   Desc='RSS 뉴스 리더';           Image='freshrss/freshrss:latest'; Port='8092:80'; Vol='freshrss_data:/var/www/FreshRSS/data'; Env=''; Url='http://localhost:8092' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Filebrowser'; Desc='웹 파일 관리자 (기본 admin/admin)'; Image='filebrowser/filebrowser:latest'; Port='8091:80'; Vol='fb_data:/srv'; Env=''; Url='http://localhost:8091' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Syncthing'; Desc='기기 간 파일 동기화';      Image='syncthing/syncthing:latest'; Port='8384:8384'; Vol='syncthing_data:/var/syncthing'; Env=''; Url='http://localhost:8384' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Nextcloud'; Desc='내 개인 클라우드(파일 저장)'; Image='nextcloud:latest'; Port='8090:80'; Vol='nextcloud_data:/var/www/html'; Env=''; Url='http://localhost:8090' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Excalidraw'; Desc='손그림 화이트보드';       Image='excalidraw/excalidraw:latest'; Port='8083:80'; Vol=''; Env=''; Url='http://localhost:8083' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Trilium';    Desc='계층형 메모/개인 위키';   Image='zadam/trilium:latest'; Port='8200:8080'; Vol='trilium_data:/home/node/trilium-data'; Env=''; Url='http://localhost:8200' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Focalboard'; Desc='칸반 보드/할일 관리';     Image='mattermost/focalboard:latest'; Port='8202:8000'; Vol='focalboard_data:/data'; Env=''; Url='http://localhost:8202' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Shiori';     Desc='북마크 저장 (기본 admin/admin)'; Image='ghcr.io/go-shiori/shiori:latest'; Port='8210:8080'; Vol='shiori_data:/shiori'; Env=''; Url='http://localhost:8210' }
        [pscustomobject]@{ Cat='노트/문서/파일'; Name='Linkding';   Desc='북마크 관리';             Image='sissbruecker/linkding:latest'; Port='9091:9090'; Vol='linkding_data:/etc/linkding/data'; Env=''; Url='http://localhost:9091' }
        # 대시보드 / 미디어
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Grafana';  Desc='데이터 대시보드/그래프';   Image='grafana/grafana:latest'; Port='3002:3000'; Vol='grafana_data:/var/lib/grafana'; Env=''; Url='http://localhost:3002' }
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Metabase'; Desc='쉬운 데이터 분석/차트';    Image='metabase/metabase:latest'; Port='3004:3000'; Vol=''; Env=''; Url='http://localhost:3004' }
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Jellyfin'; Desc='내 미디어 서버 (영상/음악)'; Image='jellyfin/jellyfin:latest'; Port='8096:8096'; Vol='jellyfin_config:/config'; Env=''; Url='http://localhost:8096' }
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Heimdall';  Desc='앱 모아보는 시작 페이지';  Image='lscr.io/linuxserver/heimdall:latest'; Port='8205:80'; Vol='heimdall_config:/config'; Env=''; Url='http://localhost:8205' }
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Homarr';    Desc='예쁜 대시보드';            Image='ghcr.io/homarr-labs/homarr:latest'; Port='7575:7575'; Vol='homarr_data:/appdata'; Env=''; Url='http://localhost:7575' }
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Dashy';     Desc='커스텀 대시보드';          Image='lissy93/dashy:latest'; Port='8206:8080'; Vol='dashy_data:/app/user-data'; Env=''; Url='http://localhost:8206' }
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Navidrome'; Desc='내 음악 스트리밍 (음악폴더 추가설정)'; Image='deluan/navidrome:latest'; Port='4533:4533'; Vol='navidrome_data:/data'; Env=''; Url='http://localhost:4533' }
        [pscustomobject]@{ Cat='대시보드/미디어'; Name='Photoprism'; Desc='내 사진 관리/검색 (비번 docker)'; Image='photoprism/photoprism:latest'; Port='2342:2342'; Vol='photoprism_data:/photoprism/storage'; Env='PHOTOPRISM_ADMIN_PASSWORD=docker'; Url='http://localhost:2342' }
        # 생활 / 유용
        [pscustomobject]@{ Cat='생활/유용'; Name='Mealie';        Desc='요리 레시피 보관함';       Image='ghcr.io/mealie-recipes/mealie:latest'; Port='8211:9000'; Vol='mealie_data:/app/data'; Env=''; Url='http://localhost:8211' }
        [pscustomobject]@{ Cat='생활/유용'; Name='Actual Budget'; Desc='가계부 (개인 재정 관리)';  Image='actualbudget/actual-server:latest'; Port='5006:5006'; Vol='actual_data:/data'; Env=''; Url='http://localhost:5006' }
        [pscustomobject]@{ Cat='생활/유용'; Name='LibreSpeed';    Desc='인터넷 속도 측정';         Image='lscr.io/linuxserver/librespeed:latest'; Port='8212:80'; Vol='librespeed_config:/config'; Env=''; Url='http://localhost:8212' }
        # 데이터베이스 (브라우저 없음)
        [pscustomobject]@{ Cat='데이터베이스(브라우저 없음)'; Name='PostgreSQL'; Desc='DB / 비번 docker'; Image='postgres:16'; Port='5432:5432'; Vol='pg_data:/var/lib/postgresql/data'; Env='POSTGRES_PASSWORD=docker'; Url='' }
        [pscustomobject]@{ Cat='데이터베이스(브라우저 없음)'; Name='MariaDB';    Desc='MySQL 호환 DB / 비번 docker'; Image='mariadb:latest'; Port='3306:3306'; Vol='mariadb_data:/var/lib/mysql'; Env='MARIADB_ROOT_PASSWORD=docker'; Url='' }
        [pscustomobject]@{ Cat='데이터베이스(브라우저 없음)'; Name='Redis';      Desc='빠른 캐시/메모리 DB';   Image='redis:latest'; Port='6379:6379'; Vol='redis_data:/data'; Env=''; Url='' }
    )
}

# 직접 입력 추가 (고급: 이미지 이름을 아는 경우)
function Add-RecipeManual {
    Write-Title "직접 입력으로 추가 (고급)"
    Write-Host "  이미지 이름을 아는 경우에만 쓰세요. 모르면 뒤로 가서 목록에서 고르면 됩니다." -ForegroundColor Gray
    Write-Host "  (취소하려면 이름을 비우고 그냥 Enter)" -ForegroundColor DarkGray
    $name  = Read-Trim "앱 이름 (예: WordPress)"
    if ([string]::IsNullOrWhiteSpace($name)) { Write-Info "취소했습니다."; return }
    $image = Read-Trim "이미지 이름 (예: nginx, n8nio/n8n)"
    if ([string]::IsNullOrWhiteSpace($image)) { Write-Info "이미지가 없어 취소합니다."; return }
    $desc  = Read-Trim "한 줄 설명 (없으면 Enter)"
    $port  = Read-Trim "포트 (브라우저로 쓰면 입력, 예 8000:80 / 없으면 Enter)"
    $url   = Read-Trim "열 주소 (예 http://localhost:8000 / 없으면 Enter)"
    $vol   = Read-Trim "저장 폴더 (예 data:/var/www / 없으면 Enter)"
    $envv  = Read-Trim "설정 (예 PASSWORD=1234 / 없으면 Enter)"
    $recipes = Read-Recipes
    $recipes += [pscustomobject]@{ Name=$name; Desc=$desc; Image=$image; Port=$port; Vol=$vol; Env=$envv; Url=$url }
    Save-Recipes $recipes
    Write-Ok ("추가했어요: " + $name)
    Write-Log ("recipe added(manual) " + $name)
    Pause-Return
}

# 앱 추가하기 = 카탈로그에서 골라 담기 (타이핑 없음)
function Add-Recipe {
    while ($true) {
        $catalog = Get-AppCatalog
        Write-Header "앱 추가하기 (목록에서 골라 담기 - 타이핑 없음)"
        Write-Host "  번호를 고르면 '내 목록'에 추가됩니다. 포트/설정은 자동으로 채워져요." -ForegroundColor Gray
        Write-Host ""
        $lastCat = ""
        for ($i = 0; $i -lt $catalog.Count; $i++) {
            if ($catalog[$i].Cat -ne $lastCat) {
                Write-Host ("  - " + $catalog[$i].Cat + " -") -ForegroundColor Magenta
                $lastCat = $catalog[$i].Cat
            }
            Write-Host ("    [" + ($i + 1) + "] " + $catalog[$i].Name + "  - " + $catalog[$i].Desc)
        }
        Write-Host ""
        Write-Host "  [T] 직접 입력으로 추가 (고급, 이미지 이름 아는 경우)" -ForegroundColor DarkGray
        Write-Host "  [0] 뒤로"
        $s = (Read-Menu "번호 또는 T/0 을 누르고 Enter").ToUpper()
        if ($s -eq '0' -or $s -eq '') { return }
        if ($s -eq 'T') { Add-RecipeManual; continue }
        $n = 0
        if ([int]::TryParse($s, [ref]$n) -and $n -ge 1 -and $n -le $catalog.Count) {
            $c = $catalog[$n - 1]
            $recipes = Read-Recipes
            if (@($recipes | Where-Object { $_.Name -eq $c.Name }).Count -gt 0) {
                Write-Info ("'" + $c.Name + "' 은(는) 이미 내 목록에 있어요.")
            } else {
                $recipes += [pscustomobject]@{ Name=$c.Name; Desc=$c.Desc; Image=$c.Image; Port=$c.Port; Vol=$c.Vol; Env=$c.Env; Url=$c.Url }
                Save-Recipes $recipes
                Write-Ok ("내 목록에 추가했어요: " + $c.Name)
                Write-Log ("recipe added(catalog) " + $c.Name)
            }
            if (Confirm-YesNo "지금 바로 실행해볼까요?") {
                $vols = if ($c.Vol) { @(($c.Vol -split ',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }) } else { @() }
                $envs = if ($c.Env) { @(($c.Env -split ',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }) } else { @() }
                $cname = "kit-" + (($c.Name -replace '[^a-zA-Z0-9_.-]', '-')).ToLower()
                Invoke-Recipe $c.Name $cname $c.Image $c.Port $vols $envs $c.Url $c.Desc
            }
            Pause-Return
        } else {
            Write-WarnLine "목록의 번호나 T / 0 을 누르세요."; Pause-Return
        }
    }
}

function Remove-Recipe {
    $recipes = Read-Recipes
    if ($recipes.Count -eq 0) { Write-Info "목록에 지울 앱이 없어요."; Pause-Return; return }
    Write-Title "앱 삭제하기 (목록에서만 제거)"
    Write-Info "실제 실행 중인 앱을 지우려면 메인에서 [M] 실행 중인 앱 보기/지우기 를 쓰세요."
    for ($i = 0; $i -lt $recipes.Count; $i++) { Write-Host ("  [" + ($i + 1) + "] " + $recipes[$i].Name) }
    Write-Host "  [0] 취소"
    $s = Read-Menu "지울 번호"
    $n = 0
    if ([int]::TryParse($s, [ref]$n) -and $n -ge 1 -and $n -le $recipes.Count) {
        $nm = $recipes[$n - 1].Name
        if (Confirm-YesNo ("'" + $nm + "' 을(를) 목록에서 지울까요?")) {
            $kept = @()
            for ($i = 0; $i -lt $recipes.Count; $i++) { if ($i -ne ($n - 1)) { $kept += $recipes[$i] } }
            Save-Recipes $kept
            Write-Ok "목록에서 지웠습니다."
        }
    } else { Write-Info "취소했습니다." }
    Pause-Return
}

# 기존 앱의 바깥 포트 바꾸기 (충돌 방지용 수동 변경)
function Edit-RecipePort {
    $recipes = Read-Recipes
    if ($recipes.Count -eq 0) { Write-Info "목록에 앱이 없어요."; Pause-Return; return }
    Write-Title "포트 바꾸기 (충돌 방지)"
    Write-Host "  브라우저로 접속하는 앱의 '바깥 포트'를 바꿉니다." -ForegroundColor Gray
    for ($i = 0; $i -lt $recipes.Count; $i++) {
        $pp = if ($recipes[$i].Port) { $recipes[$i].Port } else { "(없음)" }
        Write-Host ("  [" + ($i + 1) + "] " + $recipes[$i].Name + "   현재 포트: " + $pp)
    }
    Write-Host "  [0] 취소"
    $s = Read-Menu "바꿀 번호"
    $n = 0
    if (-not ([int]::TryParse($s, [ref]$n) -and $n -ge 1 -and $n -le $recipes.Count)) { Write-Info "취소했습니다."; Pause-Return; return }
    $r = $recipes[$n - 1]
    if ($r.Port -notmatch '^(\d+):(\d+)$') { Write-WarnLine "이 앱은 바꿀 포트가 없어요(브라우저 없는 앱일 수 있어요)."; Pause-Return; return }
    $cur = $matches[1]; $cp = $matches[2]
    Write-Info ("현재 바깥 포트: " + $cur + "  (안쪽 포트: " + $cp + ")")
    $newh = Read-Trim "새 바깥 포트 번호 (예: 8090 / 취소는 그냥 Enter)"
    if ($newh -notmatch '^\d+$') { Write-Info "취소했습니다."; Pause-Return; return }
    if (-not (Test-PortFree ([int]$newh))) {
        if (-not (Confirm-YesNo ("포트 " + $newh + " 도 이미 쓰이는 중일 수 있어요. 그래도 저장할까요?"))) { Write-Info "취소했습니다."; Pause-Return; return }
    }
    $r.Port = "" + $newh + ":" + $cp
    if ($r.Url) { $r.Url = $r.Url -replace (":" + $cur + "$"), (":" + $newh) }
    Save-Recipes $recipes
    Write-Ok ("포트를 " + $newh + " 로 바꿨어요: " + $r.Name)
    Write-Log ("recipe port changed " + $r.Name + " -> " + $newh)
    Pause-Return
}

# 앱 레시피 런처 (recipes.txt 목록을 읽어 화면 구성)
function Do-AppLauncher {
    if (-not (Ensure-Engine)) { return }
    Initialize-Recipes
    while ($true) {
        $recipes = Read-Recipes
        Write-Header "앱 실행하기 (목록에서 고르기)"
        Write-Host "  번호를 고르면 올바른 설정으로 실행하고 브라우저까지 열어드려요." -ForegroundColor Gray
        Write-Host "  목록은 recipes.txt 파일이에요. [A]로 새 앱을 추가할 수 있어요." -ForegroundColor DarkGray
        Write-Host ""
        if ($recipes.Count -eq 0) {
            Write-WarnLine "목록이 비어 있어요. 아래 [A] 앱 추가 로 넣어보세요."
        } else {
            for ($i = 0; $i -lt $recipes.Count; $i++) {
                Write-Host ("  [" + ($i + 1) + "] " + $recipes[$i].Name + "  - " + $recipes[$i].Desc)
            }
        }
        Write-Host ""
        Write-Host "  [A] 앱 추가 (Add)       [D] 앱 삭제 (Delete)" -ForegroundColor White
        Write-Host "  [E] 포트 바꾸기 (충돌 방지)" -ForegroundColor White
        Write-Host "  [U] Ubuntu 놀이터      [M] 실행 중인 앱 관리 (Manage)"
        Write-Host "  [0] 뒤로" -ForegroundColor DarkGray
        Write-Host "  (참고: 포트가 겹치면 실행할 때 빈 포트로 자동 변경됩니다)" -ForegroundColor DarkGray
        $s = (Read-Menu "번호 또는 글자(A / D / E / U / M / 0)를 누르고 Enter").ToUpper()
        if ($s -eq '0' -or $s -eq '') { return }
        switch ($s) {
            'A' { Add-Recipe }
            'D' { Remove-Recipe }
            'E' { Edit-RecipePort }
            'U' { Start-UbuntuPlayground; Pause-Return }
            'M' { Show-RunningApps; Pause-Return }
            default {
                $n = 0
                if ([int]::TryParse($s, [ref]$n) -and $n -ge 1 -and $n -le $recipes.Count) {
                    $r = $recipes[$n - 1]
                    $vols = if ($r.Vol) { @(($r.Vol -split ',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }) } else { @() }
                    $envs = if ($r.Env) { @(($r.Env -split ',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }) } else { @() }
                    $cname = "kit-" + (($r.Name -replace '[^a-zA-Z0-9_.-]', '-')).ToLower()
                    Invoke-Recipe $r.Name $cname $r.Image $r.Port $vols $envs $r.Url $r.Desc
                    Pause-Return
                } else {
                    Write-WarnLine "목록의 번호나 글자(A, D, U, M, 0)를 누르세요."; Pause-Return
                }
            }
        }
    }
}

function Do-Search {
    Write-Title "이미지 검색 (Docker Hub에서 찾기)"
    Write-Host "  쓰고 싶은 프로그램 이름으로 검색하면, 받을 수 있는 이미지 목록이 나와요." -ForegroundColor Gray
    Write-Host "  예시: nginx(웹서버) · mysql/postgres(DB) · python · node · redis · wordpress · ubuntu" -ForegroundColor DarkGray
    $term = Read-Trim "검색어 (취소는 그냥 Enter)"
    if ([string]::IsNullOrWhiteSpace($term)) { Write-Info "취소했습니다."; return }
    if (-not (Ensure-Engine)) { return }

    Write-Step ("Docker Hub에서 검색합니다: docker search " + $term)
    & docker search --limit 15 $term
    if ($LASTEXITCODE -ne 0) { Show-DockerHint; return }

    Write-Host ""
    Write-Info "STARS(별)=인기 정도, OFFICIAL 칸의 [OK]=공식 이미지(가장 믿을 만함)."
    Write-Tip "마음에 드는 이름을 봤다면: 쉬운 메뉴 [4] 앱 실행하기로 골라 쓰거나, 전체 기능 12번 받기로 받으세요."

    if (Confirm-YesNo "Docker Hub 웹페이지로도 볼까요? (버전/태그/설명이 더 자세함)") {
        Open-Url ("https://hub.docker.com/search?q=" + [System.Uri]::EscapeDataString($term))
    }
    $img = Read-Trim "방금 본 것 중 하나를 지금 받아볼까요? 이름 입력 (안 받으면 그냥 Enter)"
    if (-not [string]::IsNullOrWhiteSpace($img)) {
        Write-Step ("내려받기: docker pull " + $img)
        Write-Safe "내려받기만 합니다. 컴퓨터에 다른 변화는 없어요."
        & docker pull $img
        if ($LASTEXITCODE -ne 0) { Show-DockerHint }
    }
}

# ---------------- 전체 기능 루프 ----------------
function Run-FullMenu {
    while ($true) {
        Show-FullMenu
        $c = Read-Menu "번호를 누르고 Enter (0=뒤로)"
        if ($c -eq '0') { return }
        switch ($c) {
            '1'  { Do-Start }      '2'  { Do-Stop }       '3'  { Do-Restart }
            '4'  { Do-Status }     '5'  { Do-Versions }   '6'  { Do-Update }
            '7'  { Do-Login }      '8'  { Do-Logout }     '9'  { Do-WhoAmI }
            '10' { Do-Images }     '11' { Do-Ps }         '12' { Do-Pull }
            '13' { Do-Explore }    '14' { Do-HelloWorld }
            '15' { Do-DiskUsage }  '16' { Do-Prune }      '17' { Do-Scout }
            '18' { Do-ComposeHelp }'19' { Do-OpenRefDocs }'20' { Do-OpenLinks }
            '21' { Do-Explain }    '22' { Do-AppLauncher }    '23' { Do-Search }
            default { Write-WarnLine "목록에 있는 번호(0~23)를 입력하고 Enter 를 누르세요." }
        }
        Pause-Return
    }
}

# ---------------- 메인 루프 (쉬운 메뉴) ----------------
function Main {
    while ($true) {
        Show-SimpleMenu
        $choice = Read-Menu "번호를 누르고 Enter"
        if (Test-ExitWord $choice) { Write-Info "종료합니다. 수고하셨어요!"; return }
        switch ($choice.ToUpper()) {
            '1' { Start-AutoCourse }
            '2' { Do-Start;   Pause-Return }
            '3' { Do-Stop;    Pause-Return }
            '4' { Do-AppLauncher; Pause-Return }
            '5' { Do-Status;  Pause-Return }
            '6' { Do-Explain; Pause-Return }
            '7' { Run-FullMenu }
            default { Write-WarnLine "화면에 있는 번호(0~7)를 입력하고 Enter 를 누르세요."; Pause-Return }
        }
    }
}

try { Main }
catch {
    Write-ErrLine ("예상치 못한 오류: " + $_.Exception.Message)
    Write-Tip "이 메시지를 캡처해 두면 도움 받을 때 좋아요. (logs 폴더에도 기록됩니다)"
    Write-Log ("menu error: " + $_.Exception.Message)
    Pause-Return
    exit 1
}
