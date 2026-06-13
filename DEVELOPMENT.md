# DEVELOPMENT — Docker One-Click Kit 개발 메모

사용자용 안내는 [`README.md`](./README.md). 이 문서는 개발/유지보수 내부 메모입니다.

## 아키텍처

얇은 ASCII `.bat` 런처 → `lib\*.ps1` (UTF-8 **BOM**, 한글 UI/로직).

```
INSTALL.bat   -> lib\install.ps1
RUN.bat       -> lib\menu.ps1
UNINSTALL.bat -> lib\uninstall.ps1
자가진단.bat   -> lib\selfcheck.ps1
1. 시작하기 - 여기부터 더블클릭.bat   -> lib\welcome.ps1   (단일 출입구, 맨 위로 정렬)
lib\common.ps1  (공용 함수 — 나머지가 dot-source)
```

각 `.bat`은 `@echo off` + `chcp 65001` + `powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\xxx.ps1"` 패턴.

**권한 승격(UAC)**: `INSTALL.bat`·`UNINSTALL.bat`은 self-elevating — `net session`으로 관리자 확인 → 아니면 `Start-Process -Verb RunAs`로 자신을 `elevated` 인자와 함께 재실행(인자로 무한 UAC 루프 차단). 더블클릭 → UAC [예] 한 번이면 끝(중간 Enter 없음). `.ps1` 내부의 `Request-Elevation`은 직접 실행 대비 폴백(Enter 없이 즉시 UAC). `RUN.bat`·`자가진단`·`시작하기`는 비관리자(일상 사용·읽기 점검).

## 인코딩 규칙 (중요)

- **`.bat` = ASCII 전용**. cmd.exe가 시스템 ANSI(CP949)로 읽으므로 한글을 직접 넣으면 깨지고 파싱까지 망가짐. 한글 0, BOM 없음(첫 바이트 `@`=0x40).
- **`.ps1` = UTF-8 BOM**. Windows PowerShell 5.1은 BOM 없는 UTF-8을 CP949로 오해 → 한글 깨짐. 그래서 작성 후 반드시 BOM으로 재인코딩.
- 한글 콘솔 출력은 `common.ps1`의 `Initialize-Console`이 `[Console]::OutputEncoding/InputEncoding = UTF8`로 보정.
- `.bat` 파일명 자체에 한글(자가진단/시작하기)은 OK — 파일명 인코딩은 본문 코드페이지와 무관.

## 설치 전략

1. `winget install -e --id Docker.DockerDesktop` (winget 있으면)
2. 없으면 공식 설치파일 직접 다운로드 → 실행:
   `https://desktop.docker.com/win/main/amd64/Docker Desktop Installer.exe` 를 `Invoke-WebRequest`로 파일 저장 후
   `Start-Process ... -ArgumentList install,--quiet,--accept-license -Verb RunAs -Wait`.
- 보안: `irm | iex` 류 원격 즉시실행 금지 — 항상 파일로 받아 실행.
- 사용한 방법은 `install-state.txt`에 기록(`.gitignore` 처리).

## 제거 전략 (안전 핵심)

- 공식 제거자(레지스트리 `UninstallString` = `"...\Docker Desktop Installer.exe" "uninstall"`)를 1차 메커니즘으로 사용.
- 표준: 제거자만. 완전: 제거자 + 잔여 폴더 삭제 + Docker 전용 WSL 배포판 unregister.
- **`wsl --unregister` 화이트리스트 = `docker-desktop`, `docker-desktop-data` 뿐** (`uninstall.ps1`의 `$DockerWslWhitelist`). 이 목록 밖 배포판(Ubuntu 등)은 절대 제거 금지.
- 삭제 전 대상 목록 출력 + 2단계 확인.

## RUN 메뉴 / 앱 런처 (menu.ps1)

- **2단 메뉴**: 쉬운 메뉴(1~7) + 전체 기능(`[7]` → 1~23). 검색·받기 등 개발자스러운 항목은 전체 기능에만 둬 첫 화면 혼란 제거.
- **앱 실행하기(`[4]`)** = `Do-AppLauncher`. 목록은 코드가 아니라 **`recipes.txt`**(키트 루트, UTF-8 BOM, `이름|설명|이미지|포트|저장|설정|주소`)에서 읽음(`Read-Recipes`). 없으면 `Initialize-Recipes`가 기본 6개 생성.
  - `[A]` = `Add-Recipe`: **카탈로그(`Get-AppCatalog`, 약 45개, Cat별 그룹)** 에서 골라 `recipes.txt`에 추가(타이핑 없음). `[T]`=수동 입력(`Add-RecipeManual`).
  - `[D]` = `Remove-Recipe`(목록에서 제거), `[E]` = `Edit-RecipePort`(바깥 포트 변경), `[U]` 우분투 놀이터, `[M]` 실행중 컨테이너 관리.
- **레시피 실행** = `Invoke-Recipe`: `docker run -d --name kit-<이름> [-p][-v][-e] <이미지>` → 브라우저 열기 → 멈춤/지우기 안내. `docker @dargs` 스플래팅. 볼륨/환경은 쉼표로 다중.
- **포트 자동 감지**: 실행 직전 `Test-PortFree`(common.ps1, `Get-NetTCPConnection` 기반 + TcpListener 폴백)로 점유 확인 → 점유 시 `Get-FreePort`로 빈 포트 자동 선택 + URL의 포트도 치환. (실측: 8123 점유→8124 자동)
- **이미지 검색(`23`)** = `Do-Search`: `docker search` + Hub 웹페이지 열기 + 받기.

## 검증

정적:
- 모든 `.bat`: 비ASCII 바이트 0개 + 첫 바이트 `@`.
- 모든 `.ps1`: UTF-8 BOM + PowerShell AST 파싱 무오류.
- 시크릿/토큰 0. `irm|iex` 0.
- `wsl --unregister` 호출이 화이트리스트 변수만 인자로 받는지 확인.

런타임(사용자 더블클릭, 이 PC는 Docker 이미 설치됨):
- 시작하기 → 자가진단(PASS) → RUN(시작/종료/버전/로그인/hello-world/이미지/df/문서) → UNINSTALL은 경고까지만 보고 취소.

미검증(객관적 한계):
- 신규 PC 설치 경로(winget/다운로드) — 개발 PC는 이미 설치 + winget 없음 → 정적 검토만.
- 실제 완전 제거 실행은 파괴적이라 미실행(코드 검토만).

## 개발 PC 실측(설계 근거, 2026-06-13)

- Docker Desktop 4.60.1 (`C:\Program Files\Docker\Docker\`), 엔진 29.2.0, Compose v5.0.2, context `desktop-linux`.
- WSL 배포판 = Ubuntu 하나, winget 없음.
