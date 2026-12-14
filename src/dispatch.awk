END {
    if (!n || !nx || !tiers || !(tax in target)) { print tr("errState") > "/dev/stderr"; exit 2 }
    if (plan!="") {
        split(plan,v," "); load=v[1]; tax=v[2]; guard=v[3]; sale=v[4]; order=v[5]
    }
    if (op!="auto" && op!="settle" && op!="report") {
        setup(); baseWeek=w
        if (op=="panel" || op=="compare") panel()
        if (op=="wire") wire(max(1,height-7))
        if (op=="journal") journal()
        if (op=="rules") help()
        if (op=="languages") languages()
        if (op=="chart") {
            if (asset==1) chart(pHist,"HAC / PFh","sky")
            if (asset==2) chart(eHist,"HAC / MWh","gold")
            if (asset==3) chart(dHist,tr("demand") " (%)","violet")
            if (asset==4) chart(rHist,tr("drift") " (%)","down")
        }
        footer(op=="panel")
    }
    if (op=="report") {
        printf "game=%d seed=%d week=%d status=%s PFh=%.3f MWh=%.3f HAC=%.3f ",game,seed,w,status,P,E,H
        printf "health=%.3f drift=%.3f tier=%s grid=%d HAC_per_PFh=%.3f HAC_per_MWh=%.3f\n",hp,drift,name[tier],grid,px,ex
    }
    if (op=="auto" || op=="settle") {
        for (turn=0;turn<count && status=="ACTIVE";turn++) {
            if (op=="auto") autopilot()
            quote_order()
            if (reason!="") {
                if (op=="auto") { print reason > "/dev/stderr"; exit 3 }
                print reason > notice
                break
            }
            tick()
        }
    }
}
