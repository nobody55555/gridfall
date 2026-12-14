# Terminal presentation. Cache capabilities and paint one buffered frame per key.
init_ui() {
    local normal show leave colors
    home=$(tput cup 0 0) || die "tput cup / --turns N"
    el=$(tput el); ed=$(tput ed); normal=$(tput sgr0 || :)
    show=$(tput cnorm || :); leave=$(tput rmcup || :)
    restore="$normal$show$leave"
    accent=''; colors=$(tput colors || :)
    if [[ -z ${NO_COLOR+x} ]] && (( ${colors:-0} >= 8 )); then
        accent="$(tput bold || :)$(tput setaf 6 || :)"
    fi
    reset_style=$normal
    tput smcup || :
    tput civis || :
    page=panel message='' asset=1 back=0 rich=0
    resized=0
    trap 'resized=1' WINCH
    if ((large)); then request_window; fi
    if [[ ${GRIDFALL_PLAIN:-0} != 1 ]] && command -v python3 >/dev/null; then
        start_painter
    fi
}

# XTWINOPS is optional. Read the actual size on each frame, even when ignored.
request_window() {
    local h w
    h=$(tput lines); w=$(tput cols); original="$h;$w"
    if ((h<43)); then h=43; fi
    if ((w<128)); then w=128; fi
    if [[ $original != "$h;$w" ]]; then
        requested="$h;$w"
        printf '\033[8;%st' "$requested"
    fi
}

# One optional Rich process owns only presentation. The shell keeps the screen,
# controls, database and game loop if Python or the renderer is unavailable.
start_painter() {
    cat > "$tmp/display.py" <<'PY'
@@plot.py@@
PY
    coproc PAINT { exec python3 -I "$tmp/display.py" "$tmp" 9>&- 2>"$tmp/paint.log"; }
    local ready
    paint_out=${PAINT[0]:-} paint_in=${PAINT[1]:-}
    [[ -n $paint_out ]] || return 0
    if IFS= read -r -t 3 -u "$paint_out" ready && [[ $ready == ready ]]; then rich=1; fi
    palette=off
    if [[ -n $accent ]]; then
        palette=standard
        if ((colors>=256)); then palette=256; fi
        if [[ ${COLORTERM:-} =~ ^(truecolor|24bit)$ ]]; then palette=truecolor; fi
    fi
}
read_plan() {
    local state
    state=$(awk -F '\t' 'END {print $2,$3,$16,$11,$12,$13,$14}' "$tmp/state")
    read -r game week status load tax guard sale <<< "$state"
    order=- back=0
}
plain_screen() {
    awk -F '[|]' -v a="$accent" -v z="$reset_style" '
        /^@/{heading=$2; sub(/^[^|]*[|]/,""); sub(/^[^|]*[|]/,"")
             w=heading $0; gsub(/[\200-\277]/,"",w)
             print a "+-- " heading ($0==""?"":(length(w)>71?"\n    ":" / ") $0) z; next}
        {gsub(/\[[a-z\/]+\]|^! /,"")
         count=split($0,v,"~"); out=""
         for(i=1;i<=count;i++)
            if(i%2) out=out v[i]
            else for(j=1;j<=length(v[i]);j++){
                b=substr(v[i],j,1); out=out (b~/[0-7]/?substr(".:-=+*#@",b+1,1):b)
            }
         print "  " out}' "$tmp/screen"
}
render_ui() {
    local cols lines body frame
    resized=0
    cols=$(tput cols); lines=$(tput lines)
    if ((cols < 80 || lines < 24)); then
        printf '%s%s%s' "$home" "${msg[resize]}" "$ed"
        small=1; return
    fi
    small=0
    plan="$load $tax $guard $sale $order"
    if [[ $status != ACTIVE ]]; then rm -f -- "$tmp/outlook"; fi
    if [[ $page == journal ]]; then
        db "SELECT 'J',item,pfh_m,mwh_m,hac_m FROM ledger
            WHERE game=$game AND week=$week ORDER BY rowid;" > "$tmp/entries"
    fi
    model "$page" > "$tmp/screen"
    if ((rich)); then
        if ! { printf '%s %s %s %s %s\n' "$page" "$((cols-1))" "$palette" "$lines" "$column" >&"$paint_in" &&
               IFS= read -r -d '' -t 3 -u "$paint_out" body; } 2>/dev/null; then rich=0; fi
    fi
    if ((!rich)); then body=$(plain_screen); fi
    frame=$body
    if [[ -n $message ]] && ((lines>=25 || !parallel)); then frame+=$'\n'"$accent  $message$reset_style"; fi
    printf '%s%s%s%s' "$home" "${frame//$'\n'/$el$'\n'}" "$el" "$ed"
}
cycle() {
    local -n setting=$1
    shift
    local first=$1 value prev=''
    for value in "$@"; do
        if [[ $prev == "$setting" ]]; then setting=$value; return; fi
        prev=$value
    done
    setting=$first
}

handle_input() {
    local key action rc
    # Idle terminals need no repaint. Redraw on SIGWINCH even without a key.
    while :; do
        if IFS= read -rsn1 -t 0.35 key; then break; else rc=$?; fi
        if ((resized)); then resized=0; return; fi
        if ((rc<=128)); then exit 0; fi
    done
    # Cursor keys scrub the chart. Never let an escape code settle a week.
    if [[ $key == $'\e' ]]; then
        if IFS= read -rsn1 -t 0.05 key && [[ $key == '[' || $key == O ]]; then
            while IFS= read -rsn1 -t 0.05 key && [[ ! $key =~ [@-~] ]]; do :; done
        fi
        case $key in D|A) key=, ;; C|B) key=. ;; *) return ;; esac
    fi
    key=${key,,}; message=''
    if [[ $key == q ]]; then exit 0; fi
    if ((small)); then return; fi
    case $key in
        '?') page=rules; return ;;
        i) if [[ $page != languages ]]; then previous=$page; fi; page=languages; return ;;
        p) cycle parallel 0 "${columns[@]}"
           if ((parallel==column)); then cycle parallel 0 "${columns[@]}"; fi
           return ;;
        d) if [[ $page == compare ]]; then cycle topic 1 2 3 4; fi
           page=compare; return ;;
        j) page=journal; return ;;
        k) page=chart; return ;;
        e) page=wire; return ;;
    esac
    if [[ $page == languages ]]; then
        if [[ $key =~ ^[1-9]$ ]] && ((key<=${#tongues[@]})); then select_lang "${tongues[key-1]}"; fi
        page=$previous
        return
    fi
    if [[ $page == chart ]]; then
        case $key in
            [1-4]) asset=$key; return ;;
            ,) if ((back<51 && back<week)); then ((back+=1)); fi; return ;;
            .) if ((back>0)); then back=$((back-1)); fi; return ;;
        esac
    fi
    if [[ $page != panel ]]; then
        if [[ $page != compare || $key != [ltcv] ]]; then page=panel; return; fi
    fi
    if [[ $status != ACTIVE ]]; then return; fi
    case $key in
        l) topic=1; cycle load 40 60 80 100 120 ;;
        t) topic=2; cycle tax 5 15 25 35 ;;
        c) topic=3; cycle guard 0 1 2 3 ;;
        v) topic=4; cycle sale 0 25 50 75 100 ;;
        m|f|u|g|b|s|n) order=$key ;;
        ''|' '|a)
            action=settle
            if [[ $key == a ]]; then action=auto; fi
            : > "$tmp/notice"
            model "$action" | db
            if [[ -s $tmp/notice ]]; then message="${msg[blocked]}   $(<"$tmp/notice")"; return; fi
            snapshot
            read_plan
            if [[ $week == 52 && $status == ACTIVE ]]; then message="${msg[won]}"; fi ;;
        *) message="${msg[unknown]}" ;;
    esac
}

main() {
    local code default=en
    case ${system_locale,,} in c|c.*|posix) default=de ;; esac
    for code in "${tongues[@]}"; do
        if [[ ${system_locale,,} == "$code"* ]]; then default=$code; fi
    done
    select_lang "${GRIDFALL_LANG:-$default}"
    parse_args "$@"
    dependencies
    tmp=$(mktemp -d /tmp/gridfall.XXXXXXXX)
    load_config
    build_engine
    db_init
    snapshot
    if ((interactive)); then
        init_ui
        read_plan
        while :; do render_ui; handle_input; done
    fi
    if ((turns > 0)); then
        model auto "$turns" | db
        snapshot
    fi
    model report
}
main "$@"
