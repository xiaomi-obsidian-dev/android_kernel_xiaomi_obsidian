#!/bin/bash
# SPDX-FileCopyrightText: 2026 Taslimul Hasan Toufique
# SPDX-License-Identifier: GPL-2.0-only

[ -n "$TG_TOKEN" ] && [ -n "$TG_CHAT" ] || exit 0
api="https://api.telegram.org/bot$TG_TOKEN"
idf="$RUNNER_TEMP/tg.id"

esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

dur() {
	local s=$(( $(date +%s) - ${START:-$(date +%s)} ))
	if [ $s -ge 3600 ]; then printf '%dh %dm' $((s / 3600)) $((s % 3600 / 60)); else printf '%dm %ds' $((s / 60)) $((s % 60)); fi
}

title() {
	printf '🌸 <b>Sora build #%s · %s</b>\n<code>%s</code> %s\n' "$GITHUB_RUN_NUMBER" "$VARIANT" "${GITHUB_SHA:0:12}" "$(printf '%s' "${HEAD_MSG%%$'\n'*}" | esc)"
}

body() {
	printf '%s\n%s\n⏱ %s' "$(title)" "$1" "$(dur)"
}

case "$1" in
start)
	curl -sf "$api/sendMessage" --data-urlencode "chat_id=$TG_CHAT" --data-urlencode "parse_mode=HTML" \
		--data-urlencode "text=$(body "$2")" | jq -r '.result.message_id' > "$idf" || true
	;;
edit)
	[ -s "$idf" ] || exit 0
	curl -sf "$api/editMessageText" --data-urlencode "chat_id=$TG_CHAT" --data-urlencode "message_id=$(cat "$idf")" \
		--data-urlencode "parse_mode=HTML" --data-urlencode "text=$(body "$2")" > /dev/null || true
	;;
doc)
	curl -sf "$api/sendDocument" -F "chat_id=$TG_CHAT" -F "parse_mode=HTML" -F "document=@$2" \
		--form-string "caption=$3" > /dev/null || echo "telegram upload failed" >&2
	;;
fail)
	m="❌ Failed"
	[ -s "$2" ] && m="$m
<code>$(esc < "$2")</code>"
	"$0" edit "$m
Logs: $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
	;;
dur)
	dur
	;;
esac
