# Market wire. Rich interprets the style tokens, the plain terminal strips them.
function ink(style,s) { return "[" style "]" s "[/]" }
function delta(v,f)   { return ink(v>0?"up":v<0?"down":"muted",sprintf(f,v)) }
function box(c,t,b)   { print "@" c "|" t "|" b }
# Price signals, never inventory curves. Each series has its own scale.
function spark(a,    i,k,start,lo,hi,s) {
    start=max(1,n-19); lo=hi=a[start]; s=""
    for (i=start;i<=n;i++) { lo=min(lo,a[i]); hi=max(hi,a[i]) }
    for (i=start;i<=n;i++) {
        k=hi==lo ? 4 : int(7*(a[i]-lo)/(hi-lo)+0.00001)
        s=s substr("01234567",1+k,1)
    }
    return sprintf("%20s",s)
}

# The storage language is invariant. Localise only the human-facing output.
$1=="Z" {
    dictionary[$2]=$(col)
    if (second) other[$2]=$(second)
    if ($2=="native") for (language=3;language<=NF;language++) native[language-2]=$language
}
$1=="J" { item[++items]=$2; jp[items]=$3; je[items]=$4; jh[items]=$5 }
function tr(id) { return dictionary[id] }
# With LC_ALL=C, mawk counts bytes. Count the display cells of our alphabets.
function pad(s,width,    plain) {
    plain=s
    gsub(/\340\270[\261\264-\272]|\340\271[\207-\216]/,"",plain)
    gsub(/[\200-\277]/,"",plain)
    return s sprintf("%*s",max(0,width-length(plain)),"")
}
function setup(    i) {
    split("quiet bloom dust rush strike coolant fork",ids," ")
    for (i=1;i<=nx;i++) eventKey[label[i]]=ids[i]
    eventKey["Power throttled"]="throttle"; eventKey["Rogue breach"]="breach"
    eventKey["Charter issued"]="start"
    split("load ubi guard sale",axes," "); dictionary["ubi"]="UBI"
    split("40 60 80 100 120",loads," "); split("5 15 25 35",taxes," "); split("0 25 50 75 100",sales," ")
}
function translateEvents(s,    row,i,event,out) {
    split(s,row," / ")
    for (i=1;i<=length(row);i++) {
        event=row[i]
        out=out (i==1?"":" · ") tr(event in eventKey?eventKey[event]:event)
    }
    return out
}
function footer(main) {
    print "! [Enter] " tr(main?"settle":"back") "   [K] " tr("charts") "   [E] " tr("news") "   [J] " tr("journal") "   [?] " tr("help") "   [Q] " tr("exit")
    print "[I] " tr("language") " · " native[col-2] "   [P] " tr("parallel") " · " (second?native[second-2]:tr("none")) "   [D] " tr("compare")
}
function languages(    i) {
    box("sea",tr("language"),"GRIDFALL 2.0")
    for (i=1;i<=length(native);i++) print "[" i "] " ink(i==col-2?"up":"body",native[i]) (i==col-2?"  ◆":"")
    print ""; print tr("langHint"); print tr("parallelHint")
}
function help(    i) {
    box("sea",tr("ruleTitle"),"GRIDFALL 2.0")
    for (i=1;i<=13;i++) print ink(i==13?"down":i==11?"sky":"body",tr("rule" i))
    print tr("parallelHint"); print tr("compareHint")
}
function ledgerName(s,    orig,keys,i) {
    split("Opening grant|Reserve interest|Storage decay|Generation|Plant and cluster|Containment|Inference|UBI transfer|Curtailment|Compute auction|Rogue diversion",orig,"[|]")
    split("opening interest decay generation plant safety inference ubiEntry cut computeSale breach",keys," ")
    for (i=1;i<=11;i++) if (orig[i]==s) return tr(keys[i])
    if (s~/^Service /) return tr("repair")
    if (s~/^Purge /) return tr("purge")
    if (s~/^Buy MWh/) return tr("powerBuy")
    if (s~/^Sell MWh/) return tr("powerSell")
    if (s~/^Solar /) return tr("expand")
    if (s~/^Fit (Vector|Helix)$/) return tr("upgrade") " " substr(s,5)
    return "?"
}
function legs(itemName,a,b,c) {
    print pad(itemName,26) delta(a/1000,"%+13.3f") delta(b/1000,"%+13.3f") delta(c/1000,"%+13.3f")
}
function journal(    i,a,b,c) {
    box("sky",tr("journal"),tr("week") " " w)
    printf "%s%13s%13s%13s\n",pad(tr("record"),26),"PFh","MWh","HAC"
    for (i=1;i<=items;i++) {
        legs(ledgerName(item[i]),jp[i],je[i],jh[i]); a+=jp[i]; b+=je[i]; c+=jh[i]
    }
    print ""; legs(tr("change"),a,b,c)
}
function quoteLine(unit,a,future,c,    diff,f) {
    diff=(n>1 ? 100*(a[n]/a[n-1]-1) : 0)
    f=(c=="violet"?"%7.1f%%":"%8.3f")
    printf "%s %s %s  %s   %s %s\n",ink(c,pad(unit,11)),sprintf(f,a[n]),
        (n==1?"       -":delta(diff,"%+7.1f%%")),ink(c,"~" spark(a) "~"),sprintf(f,future),
        delta(100*(future/a[n]-1),"%+6.1f%%")
}
function holding(unit,old,now,id,prev,v,c,    k,bar) {
    k=clip(int(v/12.5+0.5),0,8)
    bar=substr("########",1,k) substr("........",1,8-k)
    printf "%-4s%11.2f%11.2f %s   %s %s %s%5.1f%%\n",unit,old,now,delta(now-old,"%+10.2f"),
        pad(tr(id),9),ink(c,"~" bar "~"),(prev<0?"    ":sprintf("%3d→",prev+0.5)),v
}
function bulletin(    key,tone,headline,impact,hint) {
    key=ids[ev]; headline=key "Title"; tone="gold"
    if (key=="quiet") {
        tone="sea"; headline="normalTitle"
        impact=sprintf("%s %.1f PFh   ·   UBI %.1f PFh   ·   %s %.1f MWh",tr("sale"),sold,ubiOut,tr("solar"),generated)
        if (curtailed>0.01) { tone="gold"; headline="lowEnergy" }
        else if (risk>8) { tone="down"; headline="riskTitle" }
        else if (hp<50) headline="wearTitle"
        else if (demand<0.85) headline="weakTitle"
        else if (px>pHist[n]*1.04) headline="riseTitle"
        else if (px<pHist[n]*0.96) headline="fallTitle"
        else if (E>=tank()) headline="fullTitle"
    } else if (key=="bloom" || key=="dust") {
        tone=key=="bloom"?"up":"gold"
        if (key=="bloom") hint=oldE>0?"surplusHint":"adjustLoad"
        else hint=(oldE>=tank()?"fullHint":curtailed>0.01?"shortHint":"enough")
        impact=sprintf("%s %+.0f%% → %.2f MWh   ·   %s",tr("solar"),100*(sunlight[ev]-1),generated,tr(hint))
    } else if (key=="rush" || key=="strike") {
        tone=key=="rush"?"up":"down"
        impact=sprintf("%s %+.0f %s   ·   [T] UBI %d%% → %+.1f %s",tr("shock"),shock[ev]*100,tr("points"),tax,shock[ev]*pass[tax]*100,tr("points"))
    } else if (key=="coolant") {
        tone="down"; impact=tr("health") " −12   ·   " tr("solar") " −12%   ·   " (oldHP<100?"[M] " tr("repair"):tr("adjustLoad"))
    } else {
        tone="down"; impact=tr("drift") " +18   ·   [C] " tr("guard") (oldD>0?"   ·   [F] " tr("purge"):"")
    }
    box(tone,sprintf("GRIDFALL  /  %s %d    %s %02d%s",tr("syndicate"),game,tr("week"),w,w<=52?"/52":" · " tr("openPlay")),
        sprintf("W%02d   %s",w-1,translateEvents(news)))
    print ink(tone,tr(headline))
    if (second) print ink("violet",other[headline])
    print impact
}

# Each alternative starts from the same saved row and the same random state.
function project(which,value,    a) {
    split(record,a,"\t")
    P=a[4]/1000; E=a[5]/1000; H=a[6]/1000; hp=a[7]; drift=a[8]; tier=a[9]; grid=a[10]
    w=a[3]; rng=a[15]; status=a[16]; px=a[17]; ex=a[18]; demand=a[19]
    load=(which==1?value:v[1]); tax=(which==2?value:v[2])
    guard=(which==3?value:v[3]); sale=(which==4?value:v[4])
    order=v[5]; quote_order(); issue=reason
    if (issue!="") { order="-"; quote_order() }
    tick(1)
}
function comparison(sideOnly,    i,q,selected,axis,countOptions,key) {
    axis=tr(axes[dimension]); key=substr("LTCV",dimension,1)
    if (!sideOnly) box("violet",tr("counter") "   /   [" key "] " axis,tr("sameShock"))
    if (!sideOnly) printf "%s%10s%11s%11s   %s %s %s\n",pad(axis,11),"Δ PFh","Δ MWh","Δ HAC",pad(tr("health"),9),pad(tr("drift"),9),tr("risk")
    countOptions=(dimension==3 || dimension==2) ? 4 : 5
    for (i=1;i<=countOptions;i++) {
        q=dimension==1?loads[i]:dimension==2?taxes[i]:dimension==3?i-1:sales[i]
        selected=(q==v[dimension]); project(dimension,q)
        if (op=="panel" && n<8 && width>=115)
            print selected+0,q (dimension==3?"/3":"%"),px,ex,drift > outlook
        if (sideOnly) continue
        printf "%s%s%s%s   %6.1f%%   %6.1f%%   %s\n",ink(selected?"focus":"body",sprintf("%s %3d%-6s",selected?">":" ",q,dimension==3?"/3":"%")),
            delta(P-oldP,"%+10.2f"),delta(E-oldE,"%+11.2f"),delta(H-oldH,"%+11.2f"),hp,drift,
            ink(risk>10?"down":"sea",sprintf("%6.1f%%",risk))
    }
    if (!sideOnly && countOptions==4) print ink("muted",tr(dimension==3?"rule5":"rule4"))
    project(0,0)
}
function flowcell(key,value) { return pad(tr(key),13) delta(value,"%+8.2f") }
function flows(    orderInfo) {
    orderInfo=sprintf("%s   %+.1f PFh   %+.1f MWh   %+.2f HAC",tr("order"),-parts,trade,-fee)
    box("gold",tr("flows"),fee || parts || trade ? orderInfo : tr("assume"))
    print "PFh   " flowcell("gross",flow["Inference",1]) "  " flowcell("ubi",flow["UBI transfer",1]) "  " flowcell("auction",flow["Compute auction",1])
    print "MWh   " flowcell("genShort",generated) "  " flowcell("draw",-drawMW-2*guard) "  " flowcell("waste",flow["Storage decay",2]+flow["Curtailment",2])
    print "HAC   " flowcell("revenue",flow["Compute auction",3]) "  " flowcell("running",flow["Plant and cluster",3]-8*guard) "  " flowcell("interest",flow["Reserve interest",3])
}
function wire(maxrows,    i,idx) {
    box("sea",tr("eventLog"),tr("vsLast"))
    print ink("muted",pad(tr("week"),10) " PFh       MWh      " pad(tr("drift"),10) " " tr("news"))
    for (i=n;i>=max(1,n-maxrows+1);i--) {
        idx=i-n+baseWeek
        printf "W%-4d %s %s  %6.1f%%   %s\n",idx,
            (i>1?delta(100*(pHist[i]/pHist[i-1]-1),"%+7.1f%%"):"       -"),
            (i>1?delta(100*(eHist[i]/eHist[i-1]-1),"%+7.1f%%"):"       -"),
            rHist[i],ink(history[i]~/breach/?"down":"body",translateEvents(history[i]))
    }
}
function chart(a,title,tone,    i,j,k,lo,hi,y,s,mark,span,h) {
    k=n-min(n-1,back); hi=lo=a[1]; span=max(1,min(3,int((width-18)/n)))
    h=max(5,min(36,height-12))
    for (i=1;i<=n;i++) { hi=max(hi,a[i]); lo=min(lo,a[i]) }
    box(tone,tr("chartTitle") "   /   " title,"[1] PFh  [2] MWh  [3] " tr("demand") "  [4] " tr("drift"))
    print ink("muted",sprintf("W%02d – W%02d    ·    %s %.3f    %s %.3f",w-n+1,w,tr("low"),lo,tr("high"),hi))
    for (j=h-1;j>=0;j--) {
        s=""
        for (i=1;i<=n;i++) {
            y=clip((hi==lo?h*4:1+int((h*8-1)*(a[i]-lo)/(hi-lo)+0.00001))-8*j,0,8)
            mark=y>0?"~" (y-1) "~":(i==k?"|":" ")
            mark=mark (span>=2?mark:"") (span>=3?mark:"")
            s=s (i==k ? "[focus]" mark "[/]" : mark)
        }
        printf "%8.3f  %s\n",lo+(hi-lo)*(j+1)/h,ink(tone,s)
    }
    printf "%8.3f  %s\n",lo,ink("gold",sprintf("%*s^",(k-1)*span,""))
    printf "W%02d   %s  %s    %s\n",w+k-n,ink(tone,sprintf("%.3f",a[k])),
        (k>1?delta(a[k]-a[k-1],"%+.3f"):""),translateEvents(history[k])
    print ink("muted",tr("scrub"))
}
function buttons(a,b,c,d) { print pad(a,19) pad(b,17) pad(c,17) d }
function panel(    selected,flag,info,room,showCost) {
    oldP=P; oldE=E; oldH=H; oldHP=hp; oldD=drift
    if (status!="ACTIVE") {
        box("down","GRIDFALL  /  " tr(status),tr("week") " " w)
        printf "%s   %.2f PFh   %.2f MWh   %.2f HAC\n",tr("end"),P,E,H
        print translateEvents(news); print tr("restart"); return
    }
    quote_order(); selected=tr("hold")
    if (order=="u") selected=tr("upgrade") " " name[tier+1]
    if (order=="m") selected=tr("repair")
    if (order=="f") selected=tr("purge")
    if (order=="g") selected=tr("expand")
    if (order=="b" || order=="s") selected=sprintf("%+.2f MWh",trade)
    if (fee) selected=selected sprintf("  %+.2f HAC",-fee)
    if (parts) selected=selected sprintf("  -%d PFh",parts)
    showCost=fee || parts
    project(0,0); bulletin()
    if (op=="compare") {
        comparison(); print ink("muted",tr("compareHint"))
        if (issue!="") print ink("down",tr("blocked") "   " issue)
        flows(); return
    }
    print axes[dimension],px,ex,drift > outlook
    box("sea",tr("market") "   /   " tr("unit"),"* " tr("assume"))
    print ink("muted","            " pad(tr("close"),12) " 1W      " pad(tr("history") " 20 W",23) pad(tr("plan") "*",10) tr("trend"))
    quoteLine("PFh",pHist,px,"sky"); quoteLine("MWh",eHist,ex,"gold"); quoteLine(tr("demand"),dHist,demand*100,"violet")
    info=sprintf("%s %d PFh/W  ·  %s %d  ·  %s %d MWh",name[tier],cap[tier],tr("solar"),solar(),tr("tank"),tank())
    box("sky",tr("ops") "   /   " info,"")
    print ink("muted","          " pad(tr("now"),11) pad(tr("plan") "*",11) pad(tr("change"),10) pad(tr("safety"),15) tr("now") "→" tr("plan") "*")
    holding("PFh",oldP,P,"health",oldHP,hp,hp<35?"down":"up")
    holding("MWh",oldE,E,"drift",oldD,drift,drift>50?"down":"gold")
    holding("HAC",oldH,H,"risk",-1,risk,risk>10?"down":"sea")
    buttons("[L] " tr("load") " " load "%","[T] UBI " tax "%","[C] " tr("guard") " " guard "/3","[V] " tr("sale") " " sale "%")
    buttons("[B] " tr("powerBuy"),"[S] " tr("powerSell"),"[M] " tr("repair"),"[F] " tr("purge"))
    buttons("[U] " tr("upgrade"),"[G] " tr("expand"),"[N] " tr("cancel"),"[A] " tr("auto"))
    flag=(curtailed>0.01?sprintf("%s -%.1f PFh",tr("throttle"),curtailed):"")
    if (status!="ACTIVE") flag=tr("alert") "   " tr(status)
    if (issue!="") print ink("down",tr("blocked") "   " issue "  " (showCost?selected:""))
    else print ink("gold",tr("plan") "   " selected) "    " ink("down",flag)
    room=height-24-(second>0)
    if (room>=8) { comparison(); room-=8 }
    else if (n<8 && width>=115) comparison(1)
    if (room>=5) { flows(); room-=5 }
    if (room>=4) wire(room-3)
}
