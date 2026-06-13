# 🐳 Docker One-Click Kit (Windows)

![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11-0078D6)
![Shell](https://img.shields.io/badge/made%20with-.bat%20%2B%20PowerShell-5391FE)
![License](https://img.shields.io/badge/license-Apache--2.0-green)
![Beginner](https://img.shields.io/badge/level-beginner%20friendly-success)

**No terminal needed — just double-click** to **install · run · manage · fully uninstall** Docker (Docker Desktop),
and **launch 45 popular apps by picking a number**.

> 🌐 한국어 문서: **[README.md](./README.md)** (this English doc is kept in sync with it)

---

## 📑 Table of Contents

1. [What is this kit?](#1-what-is-this-kit)
2. [⚡ Quick Start (3 steps)](#2--quick-start-3-steps)
3. [📋 Prerequisites / Required programs](#3--prerequisites--required-programs)
4. [⬇️ How to download](#4-️-how-to-download)
5. [📁 Folder structure / File locations](#5--folder-structure--file-locations)
6. [🖱️ How to use each file](#6-️-how-to-use-each-file)
7. [🧭 Full RUN menu](#7--full-run-menu)
8. [⚙️ How it works / Workflow](#8-️-how-it-works--workflow)
9. [⌨️ Common commands (reference)](#9-️-common-commands-reference)
10. [🔐 Environment variables / passwords](#10--environment-variables--passwords)
11. [🩹 Troubleshooting](#11--troubleshooting)
12. [🛡️ Security & operation notes](#12-️-security--operation-notes)
13. [🚚 Distribution / sharing](#13--distribution--sharing)
14. [🧪 Verification / testing (for developers)](#14--verification--testing-for-developers)
15. [📜 License](#15--license)

---

## 1. What is this kit?

Docker runs programs inside **containers (boxes)** so you can use them without installing them the normal way.
Normally you must memorize commands, which is hard for first-time users.

This kit lets you do all of it with **double-clicks + picking numbers**.

- ✅ No terminal commands to memorize (just pick numbers)
- ✅ Install Docker → start → run apps → clean up → uninstall — all included
- ✅ **45 popular apps** (web servers, automation, notes, photos, budgeting, AI, etc.) — pick a number, runs instantly, browser opens automatically
- ✅ If a port is taken, it **auto-switches to a free port**
- ✅ Korean UI with step-by-step guidance; risky actions are guarded and re-confirmed

---

## 2. ⚡ Quick Start (3 steps)

> Even if it's your first time on a computer, just follow these.

1. **Double-click the top file `1. 시작하기 - 여기부터 더블클릭.bat`** ("Start here") in the folder
2. Choose **`1` (Install)** → after install, **restart your PC once**
3. Double-click the start file again → **`2` (Run/Manage)** → **`1` (Auto Course)**
   → it automatically starts Docker and verifies it works.

> That's it. After that, just double-click **`RUN.bat`** for daily use.

### 🟦 Don't panic if a blue window appears on first run

| Window | What to do |
|---|---|
| **"Windows protected your PC"** | Click `More info` → `Run anyway` |
| **"User Account Control (UAC)"** (install/uninstall) | Click `Yes` |

This kit uses **only the built-in Windows tool (PowerShell)** and **stores no passwords or tokens**.

---

## 3. 📋 Prerequisites / Required programs

| Item | Required? | Notes |
|---|---|---|
| **Windows 10 (21H2+) or Windows 11** | Yes | Docker Desktop requirement |
| **WSL2** (Windows Subsystem for Linux 2) | Yes | If missing, the installer guides you (`wsl --install`) |
| **Virtualization enabled** (BIOS VT-x/AMD-V + "Virtual Machine Platform") | Yes | Usually on by default. Self-check can verify |
| **Internet connection** | Yes (for install/app pull) | Downloads Docker and app images |
| **Administrator rights** | Yes (install/uninstall) | Click `Yes` on UAC (auto-requested) |
| Docker Desktop | Auto | Installed by this kit's `INSTALL.bat` |
| winget | Optional | If present, used; otherwise the official installer is downloaded automatically |

> Not sure if everything is ready? → Double-click **`자가진단.bat`** (self-check: PASS/FAIL per item + fixes).

---

## 4. ⬇️ How to download

**Option A — Download ZIP (easiest, recommended)**
1. On the GitHub page, click the green **`Code`** button → **`Download ZIP`**
2. **Extract** the ZIP (right-click → Extract All)
3. In the extracted folder, double-click `1. 시작하기 - 여기부터 더블클릭.bat`

**Option B — git clone (if you have git)**
```bash
git clone https://github.com/sodam-ai/Docker_One-Click-Kit.git
```

> ⚠️ The **`lib` folder must stay next to the `.bat` files**. (The `.bat` files are just launchers; the real logic lives inside `lib`.)

---

## 5. 📁 Folder structure / File locations

```
Docker_One-Click-Kit/
├─ 1. 시작하기 - 여기부터 더블클릭.bat   ← single entry point ("Start here")
├─ INSTALL.bat                          ← install
├─ RUN.bat                              ← run / manage (daily use)
├─ 자가진단.bat                          ← self-check
├─ UNINSTALL.bat                        ← full uninstall
├─ recipes.txt                          ← app list (editable in Notepad)
├─ README.md / README.en.md            ← user guide (KO / EN)
├─ DEVELOPMENT.md                       ← dev / maintenance notes
├─ LICENSE                             ← Apache-2.0
└─ lib/                                ← actual scripts (PowerShell)
   ├─ common.ps1     (shared functions)
   ├─ install.ps1    (install)
   ├─ menu.ps1       (run/manage menu · app launcher)
   ├─ uninstall.ps1  (full uninstall)
   ├─ selfcheck.ps1  (self-check)
   └─ welcome.ps1    (start-here hub)
```

- **Install needs**: `INSTALL.bat` + `lib\install.ps1` + `lib\common.ps1`
- **Run needs**: `RUN.bat` + `lib\menu.ps1` + `lib\common.ps1`
- **Uninstall needs**: `UNINSTALL.bat` + `lib\uninstall.ps1` + `lib\common.ps1`
- **App list**: `recipes.txt` (auto-created on first run if missing)
- **Logs**: `logs\` folder (auto-created, for troubleshooting)

---

## 6. 🖱️ How to use each file

| File | What happens when you double-click | Admin |
|---|---|---|
| **1. 시작하기 - 여기부터 더블클릭.bat** | The **hub**: choose install/run/self-check/uninstall/help in one place | No |
| **INSTALL.bat** | Install Docker Desktop (if present: skip/repair/upgrade) | **Yes** (auto-requested) |
| **RUN.bat** | Start/stop Docker, run apps, search, clean up — **all features** | No |
| **자가진단.bat** | Check PC & Docker status per item + "one thing to do now" | No |
| **UNINSTALL.bat** | Fully remove Docker (standard/full choice, 2-step confirm) | **Yes** (auto-requested) |

> INSTALL/UNINSTALL go **straight to the UAC (admin) window** when double-clicked. Just click `Yes` (no extra Enter needed).

---

## 7. 🧭 Full RUN menu

Double-clicking `RUN.bat` shows the **Simple menu** first. Type a number and Enter.

### Simple menu (first screen)
```
[1] Auto Course        (first time? this! start ~ verify, automatic)
[2] Start Docker   [3] Stop Docker
[4] Run apps           (pick a popular app & run + add new apps)
[5] Status details     [6] What is Docker? (easy explanation)
[7] All features       (search/pull/login/cleanup/security scan ...)
[0] Exit
```

### [4] Run apps — the key feature
- Pick a number from the **~45-app catalog** (web servers · docker mgmt · dev tools · automation/AI · notes · dashboards/media · daily/useful · DB) → ports/settings auto-filled → **browser opens automatically** → cleanup guided afterward.
- **[A] Add app**: pick from the catalog into your list (no typing). `[T]` = manual input (advanced).
- **[D] Delete app**: remove from your list.
- **[E] Change port**: change the host port to avoid conflicts.
- **[U] Ubuntu playground**: practice Linux commands (`exit` to leave).
- **[M] Manage running apps**: view/remove currently running apps.
- 💡 If a port conflicts, it **auto-switches to a free port** at run time.

### [7] All features (numbers 1–23)
- Start/stop: 1 start · 2 stop · 3 restart · 4 status details
- Version: 5 check · 6 update
- Account (Docker Hub): 7 login · 8 logout · 9 login status
- Images/containers: 10 list · 11 containers · 12 pull · 13 browse · 14 test run
- Cleanup/check: 15 disk usage · 16 prune · 17 security scan (scout)
- Build/docs: 18 Compose help · 19 docs · 20 official sites · 21 easy explanation · 22 run apps · **23 image search**

---

## 8. ⚙️ How it works / Workflow

**Overall flow**
```
Start-here.bat → (install) INSTALL.bat → (restart) → RUN.bat → [1] Auto Course / [4] Run apps → (if needed) UNINSTALL.bat
```

**Internals (why `.bat` and `lib` must stay together)**
- Each `.bat` is a thin double-click launcher → it runs the matching `lib\*.ps1` (PowerShell) in the same folder.
- To avoid broken Korean text, `.bat` files are ASCII-only and `lib\*.ps1` are saved as UTF-8 (BOM).
- The app list is read from **`recipes.txt`**, not hard-coded → add a line in Notepad or use `[A]` to grow the list.
- Running an app = the kit builds and runs a `docker run -d ...` line for you, then guides stop/remove afterward.

---

## 9. ⌨️ Common commands (reference)

> The menu does all of this, but here's a reference if you want to type them.

| Command | Meaning |
|---|---|
| `docker --version` | Show version |
| `docker run -d -p 8080:80 nginx` | Run nginx web server on port 8080 |
| `docker ps` / `docker ps -a` | Running / all containers |
| `docker images` | List downloaded images |
| `docker pull <image>` | Download an image |
| `docker stop <name>` / `docker start <name>` | Stop / start |
| `docker rm -f <name>` | Remove a container |
| `docker search <term>` | Search Docker Hub for images |
| `docker login` / `docker logout` | Docker Hub login / logout |
| `docker system df` / `docker system prune` | Usage / cleanup |

---

## 10. 🔐 Environment variables / passwords

- **This kit itself stores no passwords, tokens, or API keys.**
- Docker Hub login is handled by **Docker (`docker login`)**, not by the kit.
- Some catalog apps use **demo default passwords** (e.g., PostgreSQL/pgAdmin/code-server/Photoprism = `docker`).
  - These are **local trial defaults**, not credentials to any real external service.
  - **If you keep using an app for real, change the password** (in the app's settings, or edit the `설정`/Env field in `recipes.txt`).

---

## 11. 🩹 Troubleshooting

> Run **`자가진단.bat`** first — it usually tells you the cause and the fix.

| Symptom | Cause | Fix (step by step) |
|---|---|---|
| Blue "protected your PC" on first run | SmartScreen | `More info` → `Run anyway` |
| "docker command not found" | Just installed / no restart | **Restart the PC**, then run again |
| Docker won't start | WSL2/virtualization not set | Check self-check → restart PC → else official troubleshooting docs |
| App ran but browser page is blank | App still starting / port issue | Refresh (F5) after 10–20s / change port via `[E]` |
| "Port already in use" | Port conflict | The kit **auto-switches to a free port** (else use `[E]`) |
| Install fails midway | Internet/permission | Check internet + UAC `Yes` / right-click file → "Run as administrator" |
| Garbled Korean text | (rare) console encoding | Close the window and double-click again |

- Official troubleshooting: <https://docs.docker.com/desktop/troubleshoot/>
- Logs are saved in the `logs\` folder (handy to attach when asking for help).

---

## 12. 🛡️ Security & operation notes

- **Full uninstall** uses the official uninstaller and, before running, **shows what will be deleted and asks for 2-step confirmation**.
- In no case does it remove the **WSL feature itself or your Ubuntu (Linux) distro** — only Docker's own distros (`docker-desktop`, `docker-desktop-data`).
- Cleanup (prune) **does not delete volumes (stored data)**.
- Catalog apps use official/well-known images, but **change each app's default password before real use**.
- Apps with sensitive data such as **Vaultwarden (password vault)** are for trial; add backups/security for real use.
- On a company/organization PC, check **Docker Desktop's subscription license policy** (paid for large organizations).

---

## 13. 🚚 Distribution / sharing

- No build needed. **Copy the whole folder (including `lib`)** and it works on another PC as-is.
- To share: zip the folder, or share this GitHub repository link.
- To ship with a pre-filled app list, edit `recipes.txt` and include it.

---

## 14. 🧪 Verification / testing (for developers)

- Static: every `.bat` is ASCII (0 non-ASCII), every `.ps1` is UTF-8 BOM + valid PowerShell syntax (AST), 0 secrets.
- Runtime: `자가진단.bat` → in `RUN.bat`, verify with start / test run / run apps.
- See **[DEVELOPMENT.md](./DEVELOPMENT.md)** for internals and the verification method.

---

## 15. 📜 License

**Apache License 2.0** © 2026 **SoDam AI Studio** — see [LICENSE](./LICENSE).

---

> Made by SoDam AI Studio · The Korean [README.md](./README.md) is the source of truth; this English doc is kept in sync.
