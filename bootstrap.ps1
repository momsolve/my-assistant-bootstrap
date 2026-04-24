#Requires -Version 5.1
# ─────────────────────────────────────────────────────────────────
# bootstrap.ps1 -- Claude Code AI 비서 윈도우 1줄 부트스트랩 (공개 스텁)
#
# 사용법 (PowerShell 관리자로 실행):
#   irm https://raw.githubusercontent.com/momsolve/my-assistant-bootstrap/main/bootstrap.ps1 | iex
#
# 이 스텁의 역할:
#   1) winget + git + gh + node 확인/설치
#   2) GitHub 로그인 (브라우저 자동)
#   3) 비공개 my-assistant 저장소 클론
#   4) 그 안의 scripts/win_bootstrap.ps1 실행 (실제 셋업)
# ─────────────────────────────────────────────────────────────────
$ErrorActionPreference = 'Stop'

# 한글 출력이 깨지지 않도록 콘솔을 UTF-8 로 전환
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
    chcp 65001 > $null
} catch {}

function Step($m) { Write-Host "`n▶ $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "✓ $m"  -ForegroundColor Green }
function Warn($m) { Write-Host "⚠ $m"  -ForegroundColor Yellow }
function Fail($m) { Write-Host "✗ $m"  -ForegroundColor Red; exit 1 }

# PATH 갱신 (방금 설치한 도구를 즉시 쓸 수 있게)
function Refresh-Path {
    $machine = [System.Environment]::GetEnvironmentVariable('PATH', 'Machine')
    $user    = [System.Environment]::GetEnvironmentVariable('PATH', 'User')
    $env:PATH = "$machine;$user"
}

# 0. 관리자 권한 확인 (winget 일부 패키지용)
$isAdmin = ([Security.Principal.WindowsPrincipal] `
            [Security.Principal.WindowsIdentity]::GetCurrent()
          ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Warn "관리자 권한이 아닙니다. 일부 설치에서 UAC 팝업이 뜰 수 있어요. 계속 진행..."
}

Write-Host @"

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 Claude Code AI 비서 - 윈도우 1줄 부트스트랩
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 진행 중 직접 클릭/입력할 것:

  1) winget 설치 팝업 (UAC) → "예" 클릭
  2) GitHub 로그인 시 브라우저에서 8자리 코드 붙여넣고 Authorize
  3) 완료 후 Claude Code 로그인은 별도 (claude login)

 예상 소요: 10~20분 (네트워크 속도에 따라)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

"@ -ForegroundColor White
Start-Sleep 3

# 1. winget 확인
Step "[1/6] winget (윈도우 패키지 관리자) 확인"
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Fail "winget이 없습니다. Microsoft Store에서 'App Installer'를 먼저 설치하세요. (Windows 10 1809+/11 기본 포함)"
}
Ok "winget 준비 완료"

# 2. Node.js LTS
Step "[2/6] Node.js LTS 설치 (winget)"
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    winget install -e --id OpenJS.NodeJS.LTS --silent `
        --accept-source-agreements --accept-package-agreements | Out-Null
    Refresh-Path
}
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Fail "Node.js 설치 실패. PowerShell 재시작 후 'node -v' 확인."
}
Ok "Node $(node -v)"

# 3. Git for Windows
Step "[3/6] Git 설치 (winget)"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    winget install -e --id Git.Git --silent `
        --accept-source-agreements --accept-package-agreements | Out-Null
    Refresh-Path
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Fail "Git 설치 실패. PowerShell 재시작 후 'git --version' 확인."
}
Ok "Git $((git --version).Split(' ')[2])"

# 4. GitHub CLI
Step "[4/6] GitHub CLI (gh) 설치 (winget)"
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    winget install -e --id GitHub.cli --silent `
        --accept-source-agreements --accept-package-agreements | Out-Null
    Refresh-Path
}
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Fail "gh 설치 실패. PowerShell 재시작 후 'gh --version' 확인."
}
Ok "gh $((gh --version | Select-Object -First 1).Split(' ')[2])"

# 5. Git 사용자 + GitHub 로그인
Step "[5/6] Git 사용자 설정 + GitHub 로그인"
git config --global user.name "yoriz"  | Out-Null
git config --global user.email "yorizzong@naver.com" | Out-Null
Ok "git user.name=yoriz, user.email=yorizzong@naver.com"

$ghStatus = gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    Warn "GitHub 로그인이 필요합니다. 브라우저가 자동으로 열리고 8자리 코드는 클립보드에 복사돼요."
    Warn "브라우저에서 Ctrl+V로 붙여넣고 Authorize 클릭하세요."
    gh auth login --hostname github.com --git-protocol https --web --skip-ssh-key
    if ($LASTEXITCODE -ne 0) { Fail "GitHub 로그인 실패." }
}
Ok "GitHub 로그인 완료 (momsolve/yoriz 계정)"

# 6. private repo 클론 + 본격 부트스트랩
Step "[6/6] my-assistant 저장소 클론 + 본격 셋업 시작"
$repoDir = "$env:USERPROFILE\my-assistant"
if (Test-Path "$repoDir\.git") {
    Push-Location $repoDir
    git pull --rebase | Out-Null
    Pop-Location
    Ok "기존 저장소 최신화"
} else {
    gh repo clone momsolve/my-assistant $repoDir
    if ($LASTEXITCODE -ne 0) { Fail "저장소 클론 실패. gh auth status 확인." }
    Ok "저장소 복제 완료: $repoDir"
}

# 본격 셋업 스크립트 실행 (CLAUDE.md, .claude/settings, Claude Code, Slack 브릿지 등)
$winBootstrap = "$repoDir\scripts\win_bootstrap.ps1"
if (-not (Test-Path $winBootstrap)) {
    Fail "scripts\win_bootstrap.ps1 을 찾을 수 없습니다. my-assistant 저장소를 다시 pull 하세요."
}
Write-Host ""
& powershell -NoProfile -ExecutionPolicy Bypass -File $winBootstrap
