#!/bin/bash
# SPDX-FileCopyrightText: 2026 Taslimul Hasan Toufique
# SPDX-License-Identifier: GPL-2.0-only

[ -n "$TG_TOKEN" ] && [ -n "$TG_CHAT" ] || exit 0
api="https://api.telegram.org/bot$TG_TOKEN"
idf="$RUNNER_TEMP/tg.id"
stf="$RUNNER_TEMP/tg.state"
runf="$RUNNER_TEMP/tg.run"

esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

fmt() {
	local s=$1
	if [ $s -ge 3600 ]; then printf '%dh %dm' $((s / 3600)) $((s % 3600 / 60)); else printf '%dm %ds' $((s / 60)) $((s % 60)); fi
}

secs() {
	echo $(( $(date +%s) - ${START:-$(date +%s)} ))
}

dur() {
	fmt "$(secs)"
}

title() {
	printf '🌸 <b>Sora build #%s · %s</b>\n<code>%s</code> %s\n' "$GITHUB_RUN_NUMBER" "$VARIANT" "${GITHUB_SHA:0:12}" "$(printf '%s' "${HEAD_MSG%%$'\n'*}" | esc)"
}

bar() {
	local p=${1:-0} f i out=
	[ "$p" -gt 100 ] && p=100
	f=$(( p * 12 / 100 ))
	for i in $(seq 1 12); do [ $i -le $f ] && out="$out▰" || out="$out▱"; done
	printf '%s %d%%' "$out" "$p"
}

body() {
	local e t
	e=$(secs)
	t="⏱ Elapsed $(fmt "$e")"
	if [ -n "$2" ] && [ "$2" -ge 5 ] && [ "$2" -lt 100 ]; then
		t="$t · ⏳ ~$(fmt $(( e * (100 - $2) / $2 ))) left"
	fi
	if [ -n "$2" ]; then
		printf '%s\n%s\n%s\n%s' "$(title)" "$1" "$(bar "$2")" "$t"
	else
		printf '%s\n%s\n%s' "$(title)" "$1" "$t"
	fi
}

wait429() {
	local w
	w=$(printf '%s' "$1" | jq -r '.parameters.retry_after // empty' 2>/dev/null)
	[ -n "$w" ] || return 1
	[ "$w" -gt 30 ] && w=30
	sleep "$w"
}

send() {
	local r n=${2:-1}
	while [ "$n" -gt 0 ]; do
		r=$(curl -s --max-time 20 "$api/editMessageText" --data-urlencode "chat_id=$TG_CHAT" --data-urlencode "message_id=$(cat "$idf")" \
			--data-urlencode "parse_mode=HTML" --data-urlencode "text=$1")
		wait429 "$r" || return 0
		n=$((n - 1))
	done
}

state() {
	printf '%s\n%s\n' "$1" "$2" > "$stf.tmp" && mv "$stf.tmp" "$stf"
}

stop() {
	[ -f "$runf" ] || return 0
	kill "$(cat "$runf")" 2>/dev/null
	rm -f "$runf"
}

case "$1" in
start)
	curl -sf "$api/sendMessage" --data-urlencode "chat_id=$TG_CHAT" --data-urlencode "parse_mode=HTML" \
		--data-urlencode "text=$(body "$2" "$3")" | jq -r '.result.message_id' > "$idf" || true
	[ -s "$idf" ] || exit 0
	state "$2" "$3"
	nohup "$0" tick > /dev/null 2>&1 &
	echo $! > "$runf"
	;;
tick)
	last=
	while :; do
		{ IFS= read -r m; IFS= read -r p; } < "$stf"
		t=$(body "$m" "$p")
		[ "$t" != "$last" ] && send "$t"
		last=$t
		sleep 2
	done
	;;
set)
	[ -f "$runf" ] || exit 0
	state "$2" "$3"
	;;
done)
	[ -s "$idf" ] || exit 0
	stop
	send "$(body "$2" "$3")" 4
	;;
fail)
	[ -s "$idf" ] || exit 0
	stop
	m="❌ Failed"
	[ -s "$2" ] && m="$m
<code>$(esc < "$2")</code>"
	send "$(body "$m
Logs: $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID")" 4
	;;
doc)
	for n in 1 2 3 4; do
		r=$(curl -s --max-time 120 "$api/sendDocument" -F "chat_id=$TG_CHAT" -F "parse_mode=HTML" -F "document=@$2" \
			--form-string "caption=$3")
		[ "$(printf '%s' "$r" | jq -r .ok 2>/dev/null)" = true ] && exit 0
		wait429 "$r" || break
	done
	echo "telegram upload failed" >&2
	;;
dur)
	dur
	;;
esac
