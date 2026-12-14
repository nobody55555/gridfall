#!/usr/bin/env bash
# GRIDFALL 2.0.0 | Standalone build. Edit src/ and locales/ then run make.
set -euo pipefail
system_locale=${LC_ALL:-${LC_MESSAGES:-${LANG:-C}}}
export LC_ALL=C
umask 077
declare -A msg
@@languages@@
parallel=0 topic=1
catalogue() {
    printf '%s\n' "$catalog"
}
IFS= read -r -d '' catalog <<'WORDS' || :
@@catalog@@
WORDS
catalog=${catalog%$'\n'}
select_lang() {
    local -a row
    local i
    column=0
    for i in "${!tongues[@]}"; do
        if [[ ${tongues[i]} == "$1" ]]; then column=$((i+3)); break; fi
    done
    (( column )) || die "--lang $codes"
    if ((column==parallel)); then parallel=0; fi
    while IFS=$'\t' read -r -a row; do
        msg[${row[1]}]=${row[column-1]}
    done <<< "$catalog"
}
usage() {
    printf '%s\n' "GRIDFALL 2.0.0   ·   ${msg[usage]}   ./${0##*/} [${msg[options]}]"
    printf '  %-22s %s\n' '-n, --new' "${msg[cliNew]}" '-r, --reset' "${msg[cliReset]}" \
        '-l, --load ID' "${msg[cliLoad]}" '-s, --seed N' "${msg[cliSeed]}" \
        '-t, --turns N' "${msg[cliTurns]}" "-i, --lang $codes" "${msg[cliLang]}" '-w, --large' "${msg[cliLarge]}" \
        '-h, --help' "${msg[help]}"
    printf '\n%s\n%s\n' "${msg[cliIntro]}" "${msg[cliMode]}"
}
@@session.sh@@

build_engine() {
    catalogue > "$tmp/dictionary"
    cat > "$tmp/engine.awk" <<'AWK'
@@engine.awk@@
@@views.awk@@
@@dispatch.awk@@
AWK
    : > "$tmp/entries"
}

model() {
    awk -F '\t' -v width="${cols:-80}" -v height="${lines:-24}" -v asset="${asset:-1}" \
        -v back="${back:-0}" -v op="$1" -v count="${2:-1}" -v plan="${plan:-}" \
        -v credit="${rates[0]}" -v debit="${rates[1]}" -v outlook="$tmp/outlook" \
        -v notice="$tmp/notice" -v col="$column" -v second="$parallel" -v dimension="$topic" \
        -f "$tmp/engine.awk" "$tmp/dictionary" "$tmp/rules" "$tmp/state" "$tmp/entries"
}

@@main.sh@@
