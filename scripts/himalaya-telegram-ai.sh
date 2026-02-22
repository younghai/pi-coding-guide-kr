#!/bin/bash
# ============================================================
# himalaya-telegram-ai.sh
# 이메일 → Pi(Kimi K2.5) AI 분류 → Telegram 전송
# ============================================================
# 설치:
#   chmod +x himalaya-telegram-ai.sh
#   # crontab -e 에 추가:
#   # 0 8,10,12,14,16 * * 1-5 ~/himalaya-telegram-ai.sh
# ============================================================

set -euo pipefail

# 환경 설정
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1090
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh" 2>/dev/null

# 환경변수 로드
[ -f "$HOME/.openclaw/.env" ] && source "$HOME/.openclaw/.env"

LOG="$HOME/.openclaw/logs/himalaya-ai.log"
mkdir -p "$(dirname "$LOG")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOG"
}

log "=== 이메일 AI 요약 시작 ==="

# 이메일 가져오기
EMAILS=$(himalaya envelope list --account gmail --page-size 10 --output json 2>/dev/null || echo "[]")

if [ "$EMAILS" = "[]" ] || [ -z "$EMAILS" ]; then
    log "새 이메일 없음"
    exit 0
fi

EMAIL_COUNT=$(echo "$EMAILS" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
log "이메일 ${EMAIL_COUNT}개 발견"

# Pi + Kimi K2.5로 AI 분류
AI_SUMMARY=$(echo "$EMAILS" | pi --provider kimi-coding -p "
다음 이메일 목록을 분석해서 중요도 순으로 분류해줘.
각 이메일에 이모지로 카테고리 표시:
🔴 긴급 (즉시 처리 필요)
📋 일반 업무
💡 FYI (참고용)
⚡ 액션 필요 (기한 있음)

형식:
[이모지] 제목 (발신자)
→ 한줄 요약

상위 5개만 보여줘. 한글로 답변해줘." 2>/dev/null || echo "AI 분류 실패")

# Telegram 전송
TELEGRAM_MSG="📧 *이메일 AI 요약* (총 ${EMAIL_COUNT}개)

${AI_SUMMARY}

_$(date '+%m/%d %H:%M') 기준_"

# openclaw를 통해 Telegram 전송
openclaw message send --to "tg:YOUR_TELEGRAM_ID" --text "$TELEGRAM_MSG" 2>/dev/null \
  && log "Telegram 전송 완료" \
  || log "Telegram 전송 실패"

# 이메일 캐시 갱신 (pi 래퍼용)
echo "$EMAILS" > /tmp/pi-email-cache.json
log "캐시 갱신 완료"

log "=== 완료 ==="
