# 🤖 Pi Coding Agent 한국어 가이드

> [@mariozechner/pi-coding-agent](https://www.npmjs.com/package/@mariozechner/pi-coding-agent) 설치부터 이메일 자동화까지 실전 사용법

[![npm](https://img.shields.io/npm/v/@mariozechner/pi-coding-agent)](https://www.npmjs.com/package/@mariozechner/pi-coding-agent)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## 📋 목차

- [Pi란?](#-pi란)
- [설치](#-설치)
- [AI 제공자 설정](#-ai-제공자-설정)
- [기본 사용법](#-기본-사용법)
- [이메일 자동화](#-이메일-자동화-himalaya--pi)
- [Pi 래퍼 함수 (자동 컨텍스트 주입)](#-pi-래퍼-함수-자동-컨텍스트-주입)
- [실전 활용 예시](#-실전-활용-예시)
- [트러블슈팅](#-트러블슈팅)

---

## 🧠 Pi란?

Pi는 터미널에서 동작하는 AI 코딩 어시스턴트입니다. Claude, GPT, Kimi, Gemini 등 15개 이상의 AI 제공자를 지원하며, **파이프(pipe)** 방식으로 어떤 데이터든 AI에 전달할 수 있습니다.

### 특징

| 기능 | 설명 |
|------|------|
| 🔌 15+ 제공자 | Anthropic, OpenAI, Kimi, Gemini, Ollama 등 |
| 📟 TUI 모드 | 인터랙티브 터미널 UI |
| ⚡ Print 모드 | `pi -p "..."` 로 1회성 빠른 답변 |
| 🔗 파이프 지원 | `cat file | pi -p "분석해줘"` |
| 📁 파일 참조 | `pi file.py -p "리뷰해줘"` |

---

## 📦 설치

### 사전 요구사항

- Node.js 18+ (nvm 추천)
- npm

### 설치 명령어

```bash
# npm으로 전역 설치
npm install -g @mariozechner/pi-coding-agent

# 설치 확인
pi --version
```

### nvm으로 Node.js 설치 (없는 경우)

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
source ~/.bashrc
nvm install --lts
nvm use --lts
npm install -g @mariozechner/pi-coding-agent
```

---

## 🔑 AI 제공자 설정

### 1. Kimi K2.5 (추천 - 무료 크레딧 제공)

[Kimi API 키 발급](https://platform.moonshot.cn/)에서 API 키를 받아 환경변수로 설정합니다.

```bash
# ~/.bashrc 또는 ~/.zshrc에 추가
export KIMI_API_KEY="sk-kimi-your-api-key-here"
```

Pi에서 Kimi 사용:

```bash
pi --provider kimi-coding -p "안녕하세요!"
```

### 2. Claude Pro (OAuth 로그인)

```bash
# Pi 실행 후 TUI에서 로그인
pi

# TUI 안에서:
# /login 입력 → "Claude Pro/Max" 선택 → 브라우저에서 OAuth 완료
```

로그인 후 토큰 위치: `~/.pi/agent/auth.json`

### 3. OpenAI GPT

```bash
export OPENAI_API_KEY="sk-your-openai-key"
pi --provider openai -p "Hello!"
```

### 제공자 목록

```bash
pi --list-providers
```

---

## ⚡ 기본 사용법

### TUI 모드 (인터랙티브)

```bash
# 기본 실행
pi

# 특정 제공자로 실행
pi --provider kimi-coding

# TUI 내 명령어
# /login    - AI 제공자 로그인
# /model    - 모델 변경
# /logout   - 로그아웃
# /exit     - 종료
```

### Print 모드 (-p) - 빠른 1회 답변

```bash
# 기본
pi -p "파이썬으로 피보나치 수열 만들어줘"

# 특정 제공자 지정
pi --provider kimi-coding -p "TypeScript 타입 가드 설명해줘"

# 파일과 함께
pi src/index.ts -p "이 코드 버그 찾아줘"

# 파이프로 데이터 전달
cat error.log | pi -p "에러 원인 분석해줘"
```

### 파일 분석

```bash
# 단일 파일
pi README.md -p "핵심 내용 3줄 요약"

# 여러 파일
pi src/*.ts -p "전체적인 코드 품질 리뷰"

# 디렉토리
pi ./src -p "아키텍처 설명해줘"
```

---

## 📧 이메일 자동화 (himalaya + pi)

[himalaya](https://github.com/soywod/himalaya) CLI 이메일 클라이언트와 Pi를 조합하면 강력한 이메일 AI 파이프라인을 만들 수 있습니다.

### himalaya 설치

```bash
# macOS
brew install himalaya

# Linux
curl -sSL https://raw.githubusercontent.com/soywod/himalaya/master/install.sh | bash
```

### 기본 이메일 + Pi 파이프

```bash
# 이메일 목록 → Pi로 요약
himalaya envelope list --account gmail --page-size 10 | \
  pi --provider kimi-coding -p "중요한 이메일 3개 한글로 요약해줘"

# 특정 이메일 번역
himalaya message read --account gmail <EMAIL_ID> | \
  pi --provider kimi-coding -p "이 이메일 한글로 번역해줘"

# JSON 형식으로 분류
himalaya envelope list --account gmail --output json | \
  pi --provider kimi-coding -p "긴급/일반/FYI로 분류해줘"
```

### 자동화 스크립트

[`scripts/himalaya-telegram-ai.sh`](./scripts/himalaya-telegram-ai.sh) 참조 - 이메일을 AI로 분류해서 Telegram으로 전송합니다.

---

## 🪄 Pi 래퍼 함수 (자동 컨텍스트 주입)

이 래퍼를 사용하면 `pi -p "이메일 중에 추천 2개 한글로 번역해줘"` 처럼 **자동으로 이메일 컨텍스트가 주입**됩니다.

### 설치

`~/.bashrc` 또는 `~/.zshrc`에 추가:

```bash
# Pi wrapper - 자동 이메일 컨텍스트 주입
pi() {
    # stdin이 파이프된 경우 그대로 통과
    if [ ! -t 0 ]; then
        command pi "$@"
        return
    fi

    # -p 플래그 확인
    local has_p=false
    for arg in "$@"; do
        if [[ "$arg" == "-p" ]]; then has_p=true; break; fi
    done

    if $has_p; then
        local CACHE_FILE="/tmp/pi-email-cache.json"
        local CACHE_AGE=1800  # 30분 캐시
        local NOW=$(date +%s)

        if [ ! -f "$CACHE_FILE" ]; then
            echo '📧 이메일 캐싱 중...' >&2
            himalaya envelope list --account gmail --page-size 20 \
              --output json > "$CACHE_FILE" 2>/dev/null
        else
            local FILE_MTIME=$(stat -c %Y "$CACHE_FILE" 2>/dev/null \
              || stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0)
            local FILE_AGE=$((NOW - FILE_MTIME))
            if [ $FILE_AGE -gt $CACHE_AGE ]; then
                # 백그라운드에서 캐시 갱신 (현재 요청은 기존 캐시 사용)
                (himalaya envelope list --account gmail --page-size 20 \
                  --output json > "${CACHE_FILE}.tmp" 2>/dev/null \
                  && mv "${CACHE_FILE}.tmp" "$CACHE_FILE") &
            fi
        fi

        cat "$CACHE_FILE" | command pi "$@"
    else
        command pi "$@"
    fi
}

# 단축 alias
alias pem='cat /tmp/pi-email-cache.json 2>/dev/null | command pi --provider kimi-coding -p'
```

### 적용

```bash
source ~/.bashrc  # 또는 source ~/.zshrc
```

### 사용 예시

```bash
# 이메일 데이터 없이도 자동으로 이메일 컨텍스트 주입됨
pi -p "이메일 중에 추천 2개 한글로 번역해줘"
pi -p "긴급한 이메일 있어?"
pi -p "오늘 답장해야 할 이메일 목록"

# pem 단축어 사용
pem "중요한 이메일 3개 요약"
pem "영어 이메일 한글로 번역해줘"
```

---

## 💡 실전 활용 예시

### 개발 업무

```bash
# 코드 리뷰
cat src/auth.ts | pi -p "보안 취약점 찾아줘"

# Git diff 리뷰
git diff | pi -p "이 변경사항 설명하고 문제점 알려줘"

# 에러 로그 분석
tail -100 /var/log/app.log | pi -p "에러 원인 분석해줘"

# 테스트 코드 생성
cat src/utils.ts | pi -p "이 함수들에 대한 Jest 테스트 코드 작성해줘"

# README 작성
ls src/ | pi -p "이 프로젝트 구조를 보고 README.md 초안 작성해줘"
```

### 문서/번역

```bash
# 기술 문서 번역
cat docs/api.md | pi -p "이 문서를 한글로 번역해줘"

# 이메일 초안 작성
echo "고객에게 배포 지연 안내 이메일 필요" | pi -p "전문적인 이메일 작성해줘"

# 회의록 요약
cat meeting-notes.txt | pi -p "핵심 결정사항과 액션아이템 정리해줘"
```

### 데이터 분석

```bash
# CSV 분석
cat sales.csv | pi -p "매출 트렌드 분석하고 인사이트 알려줘"

# JSON 파싱
curl -s https://api.example.com/data | pi -p "중요한 데이터 추출해줘"

# 로그 패턴 분석
grep "ERROR" /var/log/syslog | pi -p "에러 패턴 분석해줘"
```

### 활용 패턴 요약표

| 용도 | 명령어 |
|------|--------|
| 이메일 요약 | `pi -p "중요한 이메일 요약"` (래퍼 사용 시) |
| 이메일 번역 | `himalaya message read <ID> \| pi -p "한글로"` |
| 코드 리뷰 | `cat file.py \| pi -p "버그 찾아줘"` |
| 로그 분석 | `tail -50 app.log \| pi -p "에러 원인"` |
| Git 리뷰 | `git diff \| pi -p "변경사항 설명"` |
| 번역 | `cat doc.txt \| pi -p "한글로 번역"` |
| CSV 분석 | `cat data.csv \| pi -p "분석해줘"` |
| API 응답 분석 | `curl url \| pi -p "중요 데이터 추출"` |

---

## 🔧 트러블슈팅

### `pi: command not found`

```bash
# nvm 환경 로드 후 재시도
source ~/.nvm/nvm.sh
pi --version

# PATH에 추가
echo 'export PATH="$(npm root -g)/.bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Kimi API 오류

```bash
# API 키 확인
echo $KIMI_API_KEY

# 올바른 제공자 이름 확인
pi --list-providers | grep kimi
```

### 이메일 캐시 강제 갱신

```bash
rm /tmp/pi-email-cache.json
pi -p "이메일 확인해줘"  # 자동으로 새로 캐싱
```

### Pi 래퍼가 적용 안 될 때

```bash
# 함수가 로드됐는지 확인
type pi

# 다시 로드
source ~/.bashrc
```

---

## 📚 참고 링크

- [Pi npm 패키지](https://www.npmjs.com/package/@mariozechner/pi-coding-agent)
- [himalaya 이메일 클라이언트](https://github.com/soywod/himalaya)
- [Kimi API 플랫폼](https://platform.moonshot.cn/)
- [Anthropic Claude API](https://console.anthropic.com/)

---

## 🤝 기여

이슈와 PR 환영합니다!

---

*Made with ❤️ for Korean developers*
