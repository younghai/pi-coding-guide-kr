#!/bin/bash
# ============================================================
# Pi Email Wrapper - ~/.bashrc에 추가해서 사용
# 사용법: pi -p "이메일 중에 추천 2개 한글로 번역해줘"
# ============================================================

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
            # nvm 환경 로드 (서버 환경)
            [ -f "$HOME/.nvm/nvm.sh" ] && source "$HOME/.nvm/nvm.sh" 2>/dev/null
            himalaya envelope list --account gmail --page-size 20 \
              --output json > "$CACHE_FILE" 2>/dev/null
        else
            local FILE_MTIME
            FILE_MTIME=$(stat -c %Y "$CACHE_FILE" 2>/dev/null \
              || stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0)
            local FILE_AGE=$((NOW - FILE_MTIME))
            if [ $FILE_AGE -gt $CACHE_AGE ]; then
                # 백그라운드에서 캐시 갱신
                (
                    [ -f "$HOME/.nvm/nvm.sh" ] && source "$HOME/.nvm/nvm.sh" 2>/dev/null
                    himalaya envelope list --account gmail --page-size 20 \
                      --output json > "${CACHE_FILE}.tmp" 2>/dev/null \
                      && mv "${CACHE_FILE}.tmp" "$CACHE_FILE"
                ) &
            fi
        fi

        cat "$CACHE_FILE" | command pi "$@"
    else
        command pi "$@"
    fi
}

# 단축 alias
# pem "중요한 이메일 3개 요약"
alias pem='cat /tmp/pi-email-cache.json 2>/dev/null | command pi --provider kimi-coding -p'

# 설치 방법:
# 1. 이 파일을 다운로드
# 2. cat scripts/pi-email-wrapper.sh >> ~/.bashrc
# 3. source ~/.bashrc
