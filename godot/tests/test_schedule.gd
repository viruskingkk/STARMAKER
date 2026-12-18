extends SceneTree
const F=preload("res://tests/legacy_fixture.gd")
const G=preload("res://scripts/studio.gd")
const P=preload("res://scripts/production.gd")
const C=preload("res://scripts/schedule.gd")
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func step(g,n=1):
    for i in n:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
func _initialize():
    var g=F.researched(G.new(),true)
    var start=g.s.funds
    var r=g.book("S01",0,0,"T002")
    check(r.ok and g.s.funds==start-g.person("T002").price+C.Jobs.signing(0,true),"prepay guest")
    check(C.busy(g,"S01") and C.busy(g,"T002"),"participants reserved")
    check(not g.book("S02",0,0,"T002").ok and not g.train("S01",0).ok,"conflict")
    check(not g.rest("S01").ok,"no rest during work")
    check(g.book("S02",1,1).ok,"parallel booking")
    check(g.s.clock.active[1].end==18 and g.s.clock.active[1].venue==1,"six day film")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and copy.s.clock.active.size()==2,"in-flight save")
    step(copy,2)
    check(copy.s.clock.history.is_empty() and C.busy(copy,"S02"),"no premature payout")
    step(copy)
    check(copy.s.clock.history.size()==1 and C.busy(copy,"S02") and not C.busy(copy,"S01"),"single release")
    var done=copy.s.clock.history[0].result
    check(copy.s.funds==start+done.gross-done.fee+C.Jobs.signing(1),"prepay accounting")
    check(copy.s.log[0].money==done.settlement and done.settlement==done.royalty,"ledger royalty after prepay")
    check(not copy.book("S02",3,0).ok,"multi-day exclusive")
    step(copy,15)
    check(copy.s.clock.active.is_empty() and copy.s.clock.history.size()==2,"six day completion")
    check(copy.s.awards.works.size()==3,"all participants recorded")
    check(copy.book("S01",0,0).ok,"available after completion")
    var group=F.researched(G.new(),true)
    check(group.sign("T001").ok,"sign singer")
    check(P.create_group(group,"晨星",["S01","T001"]).ok,"create group")
    check(group.book_group(0).ok and not P.disband(group,0).ok,"group reservation")
    step(group,6)
    check(group.s.meta.groups[0].shows==1 and group.s.clock.history.size()==1,"group settles")
    check(P.disband(group,0).ok,"disband after show")
    var old=G.new().s.duplicate(true)
    old.v=5
    old.erase("awards")
    check(g.restore_data(JSON.stringify(old)) and g.s.v==8 and g.s.awards.works.is_empty(),"v5 migration")
    check(g.restore_data(JSON.stringify(g.s)),"v6 roundtrip")
    var broken=g.s.duplicate(true)
    broken.clock.tick=100
    check(not g.restore_data(JSON.stringify(broken)),"reject inconsistent clock")
    g=G.new()
    g.s.meta.pending={"index":0,"who":"S01","day":1}
    check(not g.advance_shift().ok and g.s.clock.tick==0,"event pauses")
    print("SCHEDULE TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
