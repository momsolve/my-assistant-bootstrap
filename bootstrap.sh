#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────
# bootstrap.sh -- Claude Code AI 비서 맥OS 1줄 부트스트랩 (공개 스텁)
#
# 사용법:
#   bash <(curl -fsSL https://raw.githubusercontent.com/momsolve/my-assistant-bootstrap/main/bootstrap.sh)
#
# 이 스텁의 역할:
#   1) Homebrew + git + gh + node 설치
#   2) GitHub 로그인 (브라우저 자동 열림)
#   3) 비공개 my-assistant 저장소 클론
#   4) 그 안의 mac_bootstrap.sh 실행 (실제 셋업)
# ─────────────────────────────────────────────────────────────────
set -euo pipefail

BLUE='\033[0;34m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
step() { printf "\n${BLUE}▶ %s${NC}\n" "$*"; }
ok()   { printf "${GREEN}✓ %s${NC}\n" "$*"; }
warn() { printf "${YELLOW}⚠ %s${NC}\n" "$*"; }
err()  { printf "${RED}✗ %s${NC}\n" "$*" >&2; }

if [[ "$(uname)" != "Darwin" ]]; then
  err "이 스크립트는 macOS 전용입니다."
  exit 1
fi

cat <<'EOF'

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 Claude Code AI 비서 - 맥 1줄 부트스트랩
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 진행 중 사장님이 직접 클릭/입력해야 하는 항목:

  1) Apple GUI 팝업 "Install Command Line Developer Tools"
     → "설치(Install)" 클릭 후 약 5~10분 다운로드 기다리기
     (완전 빈 맥일 때만 1회 발생)

  2) Homebrew 설치 중 sudo 비밀번호 입력 (맥 로그인 비번)

  3) GitHub 로그인 시
     - 터미널에 표시된 8자리 코드 복사
     - 자동 열린 브라우저에서 코드 붙여넣기 → Authorize 클릭

 진행 시작 (약 15~25분 소요)...
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

EOF
sleep 3

# 1. Homebrew
step "[1/5] Homebrew 확인"
if ! command -v brew >/dev/null 2>&1; then
  warn "Homebrew 설치 중 (5~10분 소요)..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# brew PATH 자동 (Apple Silicon + Intel)
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

if ! command -v brew >/dev/null 2>&1; then
  err "Homebrew PATH 등록 실패. 새 터미널에서 'brew --version' 으로 확인 후 재실행."
  exit 1
fi
ok "Homebrew $(brew --version | head -1)"

# 2. 기본 도구
step "[2/5] 기본 도구 설치 (git, gh, node)"
brew install git gh node 2>/dev/null || brew upgrade git gh node 2>/dev/null || true
ok "git $(git --version | awk '{print $3}'), gh $(gh --version | head -1 | awk '{print $3}'), node $(node -v)"

# 3. Git 사용자
step "[3/5] Git 전역 사용자 설정"
git config --global user.name "yoriz"
git config --global user.email "yorizzong@naver.com"
ok "git user.name=yoriz"

# 4. GitHub 로그인
step "[4/5] GitHub 로그인"
if gh auth status >/dev/null 2>&1; then
  ok "이미 로그인됨"
else
  warn "브라우저가 자동으로 열립니다. 표시되는 8자리 코드를 복사해서 붙여넣고 Authorize 클릭하세요."
  gh auth login --hostname github.com --git-protocol https --web --skip-ssh-key
  ok "로그인 완료"
fi

# 5. private repo 클론 + 본격 부트스트랩
step "[5/5] my-assistant 저장소 클론 + 본격 셋업 시작"
REPO_DIR="$HOME/my-assistant"
if [ -d "$REPO_DIR/.git" ]; then
  cd "$REPO_DIR" && git pull --rebase
  ok "기존 저장소 최신화"
else
  gh repo clone momsolve/my-assistant "$REPO_DIR"
  ok "저장소 복제 완료"
fi

# 본격 셋업 스크립트 실행 (CLAUDE.md, 설정, 슬랙 브릿지 등)
exec bash "$REPO_DIR/scripts/mac_bootstrap.sh"
