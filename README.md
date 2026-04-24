# my-assistant-bootstrap

Claude Code AI 비서 1줄 부트스트랩 스텁 (맥 + 윈도우).

## 사용법

### 맥 (Terminal)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/momsolve/my-assistant-bootstrap/main/bootstrap.sh)
```

### 윈도우 (PowerShell — 관리자로 실행 권장)

```powershell
irm https://raw.githubusercontent.com/momsolve/my-assistant-bootstrap/main/bootstrap.ps1 | iex
```

> PowerShell 을 **관리자 권한**으로 실행하면 winget UAC 팝업이 줄어 더 매끄럽습니다.
> 시작 메뉴 → "PowerShell" 검색 → 우클릭 → "관리자 권한으로 실행".

## 동작 (공통)

1. 패키지 관리자 + git + gh + node 설치
   - 맥: Homebrew → `brew install git gh node`
   - 윈도우: winget → `OpenJS.NodeJS.LTS`, `Git.Git`, `GitHub.cli`
2. GitHub 로그인 (브라우저 자동 열림, 8자리 코드 붙여넣기)
3. 비공개 `momsolve/my-assistant` 저장소 클론
4. 그 안의 본격 셋업 스크립트 실행
   - 맥: `scripts/mac_bootstrap.sh`
   - 윈도우: `scripts/win_bootstrap.ps1`
   (Claude Code 설치, CLAUDE.md, .claude/settings, Slack 브릿지 등)

## 부트스트랩 후 직접 해야 할 것

```
1) claude login   # Claude Code 로그인 (yorizzong@naver.com)
2) /plugin install slack@claude-plugins-official
   /plugin install notion@claude-plugins-official
   /plugin install vercel@claude-plugins-official
3) (선택) slack-claude-bridge/.env 를 주 PC 에서 복사
```

## 왜 분리되어 있나

`my-assistant` 저장소는 메모리·핸드오프 등 개인 정보를 담아 비공개(private)입니다.
비공개 저장소의 raw 파일은 `curl`/`iwr` 로 직접 못 받기 때문에, 공개된 이 저장소가
도구 설치 + GitHub 인증 + 클론을 대신 처리합니다.
