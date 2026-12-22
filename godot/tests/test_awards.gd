extends SceneTree
const G=preload("res://scripts/studio.gd")
const P=preload("res://scripts/production.gd")
const A=preload("res://scripts/awards.gd")
const C=preload("res://scripts/schedule.gd")
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func step(g,n):
    for i in n:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
func _initialize():
    var g=G.new()
    check(A.SERIES.size()==12,"series count")
    for role in 4:
        for tier in 3:
            check(C.duration(role,tier)>=3 and C.duration(role,tier)%3==0,"duration")
    check(g.book("S01",0,1).ok,"album booking")
    step(g,12)
    check(g.s.awards.works.size()==1 and g.s.awards.works[0].recording,"album released")
    var w=g.s.awards.works[0]
    check(A.eligible(A.SERIES[0],A.SERIES[0][3][0],w),"music eligibility")
    check(not A.eligible(A.SERIES[1],A.SERIES[1][3][0],w),"film exclusion")
    w.score=100
    step(g,30)
    check(g.s.day==15 and g.s.awards.rounds.size()==A.SERIES[0][3].size(),"nomination date")
    var found=false
    for n in g.s.awards.rounds[0].nominees:
        if n.key==w.key:found=true
    check(found,"high score nominated")
    check(g.restore_data(JSON.stringify(g.s)),"save nominees")
    step(g,9)
    check(g.s.day==18 and g.s.awards.honors.size()==A.SERIES[0][3].size(),"ceremony date")
    check(g.s.awards.honors[0].winner.has("artist"),"winner recorded")
    var forced={"series":0,"category":0,"due":12,"nominees":[{"key":"own","artist":"語晴","title":"作品","score":100,"members":["S01"]},{"key":"other","artist":"對手","title":"作品","score":40,"members":["T001"]}],"winner":""}
    var rep=g.s.rep
    A.ceremony(g,forced)
    check(forced.winner=="own" and g.s.rep==rep+8 and g.s.awards.honors[0].ours,"award benefits")
    check(g.restore_data(JSON.stringify(g.s)),"save honors")
    var bad=g.s.duplicate(true)
    bad.awards.rounds[0].series=100
    check(not g.restore_data(JSON.stringify(bad)),"reject invalid award")
    step(g,540)
    check(g.s.awards.honors.size()>50 and g.s.awards.honors.size()<=150,"recurring seasons")
    check(g.restore_data(JSON.stringify(g.s)),"long run roundtrip")
    print("AWARDS TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
