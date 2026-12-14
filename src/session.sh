die() { printf 'gridfall: %s\n' "$*" >&2; exit 1; }
mode=resume plan='' slot='' turns='' seed='' tmp='' restore='' interactive=0 large=0 requested=''
cleanup() {
    if [[ -n ${PAINT_PID:-} ]]; then kill "$PAINT_PID" 2>/dev/null || :; fi
    if [[ -n $restore ]]; then printf '%s' "$restore" || :; fi
    if [[ -n $requested && "$(tput lines);$(tput cols)" == "$requested" ]]; then
        printf '\033[8;%st' "$original" || :
    fi
    if [[ -n $tmp ]]; then rm -rf -- "$tmp"; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 129' HUP
trap 'exit 143' TERM

parse_args() {
    local opt want_help=0
    while getopts ':nrwl:t:s:i:h-:' opt; do
        if [[ $opt == - ]]; then
            case $OPTARG in
                lang|lang=*)
                    if [[ $OPTARG == lang ]]; then
                        (( OPTIND <= $# )) || die "--lang $codes"
                        OPTARG=${!OPTIND}; ((OPTIND+=1))
                    else OPTARG=${OPTARG#*=}; fi; opt=i ;;
                large) opt=w ;; new) opt=n ;; reset) opt=r ;; help) opt=h ;;
                turns|seed|load)
                    opt=${OPTARG:0:1}
                    (( OPTIND <= $# )) || die "${msg[errNum]} --$OPTARG"
                    OPTARG=${!OPTIND}; ((OPTIND+=1)) ;;
                turns=*|seed=*|load=*) opt=${OPTARG:0:1}; OPTARG=${OPTARG#*=} ;;
                *) die "${msg[errArg]} --$OPTARG" ;;
            esac
        fi
        case $opt in
            n|r) [[ $mode == resume ]] || die "${msg[errConflict]} (--new/--reset)"
                 mode=$opt ;;
            l) [[ $OPTARG =~ ^[1-9][0-9]{0,9}$ ]] || die "${msg[errNum]} --load"
               slot=$OPTARG ;;
            t) [[ $OPTARG =~ ^(0|[1-9][0-9]{0,5})$ ]] || die "${msg[errArg]} --turns (0..999999)"
               turns=$OPTARG ;;
            s) [[ $OPTARG =~ ^[1-9][0-9]{0,9}$ ]] && ((OPTARG < 2147483647)) ||
                   die "${msg[errArg]} --seed (1..2147483646)"
               seed=$OPTARG ;;
            i) select_lang "$OPTARG" ;;
            w) large=1 ;;
            h) want_help=1 ;;
            :) die "${msg[errArg]} -$OPTARG" ;;
            *) die "${msg[errArg]} -$OPTARG" ;;
        esac
    done
    if ((want_help)); then usage; exit 0; fi
    shift "$((OPTIND - 1))"
    (( $# == 0 )) || die "${msg[errArg]} $1"
    [[ -z $slot || ( $mode == resume && -z $seed ) ]] || die "${msg[errConflict]} (--load/--new/--reset/--seed)"
    if [[ -z $turns && -t 0 && -t 1 && ${TERM:-dumb} != dumb ]]; then interactive=1; fi
    turns=${turns:-0}
}

dependencies() {
    local tool missing=''
    (( BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 3) )) ||
        die "Bash 4.3+"
    for tool in sqlite3 jq bc awk flock mktemp rm cat; do
        command -v "$tool" >/dev/null || missing+=" $tool"
    done
    if ((interactive)); then command -v tput >/dev/null || missing+=' tput'; fi
    [[ -z $missing ]] || die "${msg[errMissing]}$missing
Debian/Mint: sudo apt install sqlite3 jq bc mawk util-linux ncurses-bin coreutils"
    local major minor
    IFS=. read -r major minor _ <<<"$(sqlite3 -batch -init /dev/null :memory: 'SELECT sqlite_version();')"
    ((major > 3 || (major == 3 && minor >= 37))) || die "SQLite 3.37+ (STRICT)"
}

# Convert the immutable rules to tab-separated records once per session.
load_config() {
    jq -er '(.tiers[] | ["T", .name,.capacity,.power,.rent,.pfh,.hac]),
            (.policies[] | ["U", .tax,.target,.shock]),
            (.events[] | ["X", .name,.weight,.sun,.demand,.wear,.drift])
            | @tsv' > "$tmp/rules" <<'JSON'
@@rules.json@@
JSON
    # Effective weekly rates for a 4% reserve yield and a 30% credit line.
    bc -l <<< 'scale=15; e(l(1.04)/52)-1; e(l(1.30)/52)-1' > "$tmp/rates"
    mapfile -t rates < "$tmp/rates"
    [[ ${#rates[@]} == 2 && ${rates[0]} =~ ^0?\.[0-9]+$ && ${rates[1]} =~ ^0?\.[0-9]+$ ]] ||
        die "${msg[errState]} (bc -l)"
}

db() {
    sqlite3 -batch -bail -init /dev/null -noheader -separator $'\t' \
        -cmd '.timeout 3000' -cmd 'PRAGMA foreign_keys=ON; PRAGMA trusted_schema=OFF; PRAGMA synchronous=FULL;' \
        ./economy.db "$@"
}

db_init() {
    [[ -z $slot || -f economy.db ]] || die "${msg[errSlot]}"
    [[ ! -L economy.db && ( ! -e economy.db || -f economy.db ) ]] || die "${msg[errPath]}"
    exec 9>>./economy.db
    flock -n 9 || die "${msg[errLock]}"
    local signature
    signature=$(db 'PRAGMA application_id; PRAGMA user_version; SELECT count(*) FROM sqlite_schema;')
    if [[ $signature == $'0\n0\n0' ]]; then
        db <<'SQL'
@@schema.sql@@
SQL
        db 'PRAGMA journal_mode=WAL;' >/dev/null
    elif [[ $signature != $'1196574276\n1\n'* ]]; then
        die "${msg[errDb]}"
    fi
    if [[ -n $slot ]]; then
        [[ $(db "SELECT count(*) FROM campaigns WHERE id=$slot;") == 1 ]] || die "${msg[errSlot]} $slot"
        return
    fi
    local current erase=''
    current=$(db 'SELECT coalesce(max(id),0) FROM campaigns;')
    if [[ $current != 0 && $mode == resume ]]; then
        [[ -z $seed ]] || die "${msg[errSeed]}"
        return
    fi
    if [[ $mode == r ]]; then erase='DELETE FROM campaigns WHERE id=(SELECT max(id) FROM campaigns);'; fi
    seed=${seed:-$((1 + (RANDOM << 15) + RANDOM))}
    db <<SQL
BEGIN IMMEDIATE;
$erase
INSERT INTO campaigns(seed) VALUES($seed);
INSERT INTO weeks SELECT max(id),0,75000,90000,420000,100,8,1,0,80,15,1,75,$seed,'ACTIVE' FROM campaigns;
INSERT INTO prices VALUES((SELECT max(id) FROM campaigns),0,1.65,0.85,1);
INSERT INTO ledger SELECT game,week,'Opening grant',pfh_m,mwh_m,hac_m
  FROM weeks WHERE game=(SELECT max(id) FROM campaigns) AND week=0;
INSERT INTO events VALUES((SELECT max(id) FROM campaigns),0,'Charter issued');
COMMIT;
SQL
}

snapshot() {
    local active='(SELECT max(id) FROM campaigns)'
    if [[ -n $slot ]]; then active=$slot; fi
    db "SELECT * FROM (
        SELECT 'W',w.*,p.pfh,p.mwh,p.demand,c.seed,
          (SELECT group_concat(event,' / ') FROM events e WHERE e.game=w.game AND e.week=w.week)
        FROM weeks w JOIN prices p USING(game,week) JOIN campaigns c ON c.id=w.game
        WHERE w.game=$active ORDER BY w.week DESC LIMIT 52
    ) ORDER BY week;" > "$tmp/state"
    [[ -s $tmp/state ]] || die "${msg[errState]}"
}
