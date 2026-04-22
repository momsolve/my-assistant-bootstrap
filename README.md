# my-assistant-bootstrap

Claude Code AI 비서 맥 1줄 부트스트랩 스텁.

## 사용법 (맥 터미널)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/momsolve/my-assistant-bootstrap/main/bootstrap.sh)
```

## 동작

1. Homebrew + git + gh + node 설치
2. GitHub 로그인 (브라우저)
3. 비공개 `momsolve/my-assistant` 저장소 클론
4. 그 안의 `scripts/mac_bootstrap.sh` 실행 (CLAUDE.md, .claude/settings, slack 브릿지 등 본격 셋업)

## 왜 분리되어 있나

`my-assistant` 저장소는 메모리·핸드오프 등 개인 정보를 담아 비공개(private)입니다.
비공개 저장소의 raw 파일은 `curl` 로 직접 못 받기 때문에, 공개된 이 저장소가 인증·클론을 대신 처리합니다.
