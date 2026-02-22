#!/bin/bash
# Pi 사용 예시 모음

# ===== 기본 사용 =====
# 인터랙티브 TUI
pi

# 빠른 1회 답변
pi -p "Hello, world!"

# Kimi K2.5로 한글 답변
pi --provider kimi-coding -p "파이썬 퀵소트 구현해줘"

# ===== 파이프 활용 =====
# 파일 분석
cat main.py | pi -p "이 코드 설명해줘"

# Git diff 리뷰
git diff | pi -p "변경사항 요약하고 문제점 알려줘"

# 에러 로그 분석
tail -100 /var/log/syslog | pi -p "에러 패턴 분석해줘"

# API 응답 분석
curl -s https://api.github.com/repos/nodejs/node | pi -p "중요 정보 추출해줘"

# ===== 이메일 활용 (himalaya) =====
# 이메일 목록 요약
himalaya envelope list --account gmail | pi -p "중요한 이메일 3개 알려줘"

# 특정 이메일 번역
himalaya message read --account gmail 12345 | pi -p "한글로 번역해줘"

# JSON 형식으로 AI 분류
himalaya envelope list --account gmail --output json | pi -p "긴급/일반/FYI 분류해줘"

# ===== 래퍼 함수 사용 시 (pi-email-wrapper.sh 설치 후) =====
# 자동으로 이메일 컨텍스트 주입됨
pi -p "이메일 중에 추천 2개 한글로 번역해줘"
pi -p "긴급한 이메일 있어?"
pi -p "오늘 답장해야 할 이메일"

# pem 단축어
pem "중요한 이메일 3개 요약"
pem "영어 이메일 한글로"

# ===== 개발 업무 =====
# 코드 리뷰
cat src/auth.ts | pi -p "보안 취약점 분석해줘"

# 테스트 생성
cat src/utils.js | pi -p "Jest 테스트 코드 작성해줘"

# 문서화
cat src/api.py | pi -p "docstring 추가해줘"

# SQL 쿼리 최적화
echo "SELECT * FROM users WHERE ..." | pi -p "이 쿼리 최적화해줘"
