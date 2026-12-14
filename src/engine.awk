$1=="T" { name[++tiers]=$2; cap[tiers]=$3; power[tiers]=$4; rent[tiers]=$5
          chip[tiers]=$6; cost[tiers]=$7 }
$1=="U" { target[$2]=$3; pass[$2]=$4 }
$1=="X" { label[++nx]=$2; cutoff[nx]=(weight+=$3); sunlight[nx]=$4
          shock[nx]=$5; wear[nx]=$6; hazard[nx]=$7 }
$1=="W" {
    record=$0; game=$2; w=$3; P=$4/1000; E=$5/1000; H=$6/1000; hp=$7; drift=$8; tier=$9; grid=$10
    load=$11; tax=$12; guard=$13; sale=$14; rng=$15; status=$16
    px=$17; ex=$18; demand=$19; seed=$20; news=$21
    pHist[++n]=px; eHist[n]=ex; dHist[n]=demand*100; rHist[n]=drift; history[n]=news
}
function min(a,b)     { return (a<b ? a : b) }
function max(a,b)     { return (a>b ? a : b) }
function clip(x,a,b)  { return min(b,max(a,x)) }
function milli(x)     { return int(x*1000+(x<0 ? -0.5 : 0.5)) }
function round3(x)    { return milli(x)/1000 }
function quote(s)     { gsub(/\047/,"\047\047",s); return "\047" s "\047" }
function solar()      { return 68+22*grid }
function tank()       { return 180+35*grid }
# Park-Miller: the product stays below 2^53, exact in a binary64 mantissa.
function random01()   { rng=(rng*48271)%2147483647; return rng/2147483647 }

# Only post() moves inventories. Round each leg once, then add integer milli-units.
function post(item,p,e,h) {
    p=milli(p); e=milli(e); h=milli(h)
    if (previewing) { flow[item,1]=p/1000; flow[item,2]=e/1000; flow[item,3]=h/1000 }
    if (!p && !e && !h) return
    P=(milli(P)+p)/1000; E=(milli(E)+e)/1000; H=(milli(H)+h)/1000
    if (previewing) return
    rows=rows sprintf("INSERT INTO ledger VALUES(%d,%d,%s,%.0f,%.0f,%.0f);\n",
                      game,w,quote(item),p,e,h)
}
function log_event(s) {
    if (previewing) return
    rows=rows sprintf("INSERT INTO events VALUES(%d,%d,%s);\n",game,w,quote(s))
}
function commit_week() {
    print "BEGIN IMMEDIATE;"
    printf "INSERT INTO weeks VALUES(%d,%d,%.0f,%.0f,%.0f,%.3f,%.3f,",game,w,milli(P),milli(E),milli(H),hp,drift
    printf "%d,%d,%d,%d,%d,%d,%d,%s);\n",tier,grid,load,tax,guard,sale,rng,quote(status)
    printf "INSERT INTO prices VALUES(%d,%d,%.3f,%.3f,%.3f);\n",game,w,px,ex,demand
    printf "%sCOMMIT;\n",rows
}

# One discretionary order executes at the opening quotes, before the shock.
function quote_order() {
    fee=parts=trade=0; reason=""; job="Hold"
    if (order=="m") {
        if (hp>=100) { reason=tr("fullHp"); return }
        job=sprintf("Service +%.1f HP",min(26,100-hp)); fee=55
    }
    if (order=="f") {
        if (drift<=0) { reason=tr("noDrift"); return }
        job=sprintf("Purge -%.1f drift",min(35,drift)); fee=65
    }
    if (order=="u") {
        if (tier==tiers) { reason=tr("topTier"); return }
        job="Fit " name[tier+1]; fee=cost[tier+1]; parts=chip[tier+1]
    }
    if (order=="g") {
        if (grid==4) { reason=tr("topSolar"); return }
        job="Solar +22 MWh"; fee=390+170*grid; parts=35
    }
    if (order=="b") { trade=min(40,tank()-E); job="Buy MWh" }
    if (order=="s") { trade=-min(40,E); job="Sell MWh" }
    if (order=="b" || order=="s") {
        if (trade==0) { reason=tr("noSpace"); return }
        job=sprintf("%s (%.3f)",job,max(trade,-trade))
        fee=round3(trade*ex*(trade>0 ? 1.03 : 0.97))
    }
    if (fee>max(0,H) || parts>P) reason=tr("noFunds")
}
function execute_order() {
    post(job,-parts,trade,-fee)
    if (order=="m") hp=min(100,hp+26)
    if (order=="f") drift=max(0,drift-35)
    if (order=="u") tier++
    if (order=="g") grid++
}
function autopilot() {
    order="-"; load=(E>100 ? 100 : 80); tax=(demand<0.85 ? 25 : 15)
    guard=(drift>22 ? 2 : 1); sale=(P<185 ? 25 : 50)
    if (drift>=50 && H>=65) order="f"
    else if (hp<74 && H>=55) order="m"
    else if (grid<tier && H>=540+170*grid && P>=35) order="g"
    else if (tier<tiers && H>=cost[tier+1]+160 && P>=chip[tier+1]) order="u"
    else if (grid<4 && H>=570+170*grid && P>=35) order="g"
    else if (E<12 && H>=round3(40*ex*1.03)) order="b"
}
function trigger_event(    draw) {
    draw=random01()*weight
    for (ev=1; ev<nx && draw>=cutoff[ev]; ev++) {}
    log_event(label[ev])
}
function calc_market_tick(    fair,scarcity) {
    demand=round3(clip(0.74*demand+0.26*target[tax]+pass[tax]*shock[ev]-0.08*breach,0.45,1.6))
    fair=1.72*demand*2/(1+sold/105)
    scarcity=(40+drawMW+2*guard+max(trade,0))/(40+generated+max(-trade,0))
    px=round3(clip(0.65*px+0.35*fair,0.45,3.8))
    ex=round3(clip(0.60*ex+0.40*0.85*scarcity^0.85,0.28,3.2))
}
function tick(preview,    interest,wanted,gross,util,over,odds) {
    previewing=preview; if (preview) delete flow
    w++; rows=""
    interest=(H<0 ? H*debit : min(H,5000)*credit)
    execute_order()
    trigger_event()
    post("Reserve interest",0,0,interest)
    post("Storage decay",0,-0.035*E,0)
    generated=round3(solar()*sunlight[ev])
    post("Generation",0,generated,0)
    post("Plant and cluster",0,0,-rent[tier]-9-4*grid)
    post("Containment",0,-2*guard,-8*guard)
    wanted=cap[tier]*(load/100)*(0.55+0.0045*hp)
    gross=round3(min(wanted,E/power[tier]))
    drawMW=round3(min(E,gross*power[tier]))
    if (gross+0.001<wanted) log_event("Power throttled")
    post("Inference",gross,-drawMW,0)
    post("UBI transfer",-gross*tax/100,0,0)
    ubiOut=round3(gross*tax/100)
    if (E>tank()) post("Curtailment",0,tank()-E,0)

    util=gross/cap[tier]; over=max(0,util-0.85)
    hp=round3(max(0,hp-0.75-2.2*util^2-9*max(0,util-1)-wear[ev]))
    drift=max(0,drift+1+5*util^2+22*over+(100-hp)/28-5.4*guard+hazard[ev])
    odds=clip((drift-18)*0.005-0.012*guard,0,0.6)
    risk=100*odds; curtailed=max(0,wanted-gross)
    breach=(!preview && random01()<odds)
    if (breach) {
        log_event("Rogue breach")
        post("Rogue diversion",-P*0.24,0,-45)
        drift+=11; hp=max(0,hp-7)
    }
    drift=round3(min(100,drift)); hp=round3(hp)
    sold=round3(P*sale/100)
    post("Compute auction",-sold,0,px*sold/(1+0.001*sold))
    calc_market_tick()
    if (hp<=0) status="OFFLINE"
    else if (drift>=100) status="TAKEOVER"
    else if (H < -250) status="INSOLVENT"
    if (status!="ACTIVE") log_event(status)
    if (!preview) commit_week()
}
