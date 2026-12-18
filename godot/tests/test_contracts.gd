extends SceneTree
const G=preload("res://scripts/studio.gd")
const C=preload("res://scripts/schedule.gd")
const J=preload("res://scripts/career_jobs.gd")
const P=preload("res://scripts/production.gd")
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func tick(g,n):
    for i in n:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
func _initialize():
    var g=G.new()
    var start=g.s.funds
    var xp=g.person("S01").skill_xp[0]
    check(g.train("S01",0).ok and g.s.funds==start-6000,"training reservation")
    check(C.activity(g,"S01").type=="training" and C.activity(g,"S01").left=="1 天 ","training status")
    check(not g.book("S01",0).ok and not g.rest("S01").ok and not g.train("S01",1).ok,"exclusive training")
    check(g.book("S02",1,1).ok,"other artist can work")
    check(C.activity(g,"S02").label=="正在電影拍攝中","work status")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and C.occupied(copy,"S01"),"training save")
    tick(copy,2)
    check(C.occupied(copy,"S01") and not copy.book("S01",0).ok,"no early release")
    tick(copy,1)
    check(not C.occupied(copy,"S01") and copy.person("S01").skill_xp[0]!=xp,"training completion")
    check(copy.book("S01",0).ok and not copy.train("S01",0).ok,"work lock after training")
    var h=G.new()
    var before=h.s.funds
    check(h.book("S01",0).ok and h.s.funds==before+J.signing(0),"signing paid")
    var stats=h.person("S01").skill_xp.duplicate()
    tick(h,3)
    var r=h.s.clock.history[0].result
    check(r.ok and r.gross==r.signing+r.royalty and h.s.funds==before+r.gross,"no double payment")
    check(r.metric_name=="串流播放" and r.metric_value>0 and r.royalty>0,"measured outcome")
    check(h.person("S01").skill_xp[0]!=stats[0] and r.skill_gain.has("歌唱"),"skill growth")
    for role in 4:
        for tier in 7:
            var low=J.outcome(role,tier,20,0)
            var high=J.outcome(role,tier,95,7)
            check(high.metric_value>low.metric_value and high.royalty>low.royalty,"performance changes revenue")
    check(J.metric_spec(1,0)[0]=="電影票房" and J.metric_spec(2,0)[0]=="影集收視率" and J.metric_spec(3,0)[0]=="節目收視率","career metrics")
    var release=G.new()
    tick(release,1)
    check(release.book("S01",0).ok,"midday booking")
    tick(release,3)
    check(release.book("S01",0).ok,"release on completion shift")
    var old=G.new().s.duplicate(true)
    old.clock.erase("training")
    check(h.restore_data(JSON.stringify(old)) and h.s.clock.training.is_empty(),"v08 migration")
    var broken=G.new()
    broken.train("S01",0)
    var bad=broken.s.duplicate(true)
    bad.clock.training[0].members.append("S01")
    check(not h.restore_data(JSON.stringify(bad)),"reject duplicate training")
    print("CONTRACT TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
