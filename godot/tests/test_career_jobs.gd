extends SceneTree
const G=preload("res://scripts/studio.gd")
const J=preload("res://scripts/career_jobs.gd")
const C=preload("res://scripts/schedule.gd")
const P=preload("res://scripts/production.gd")
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func _initialize():
    var g=G.new()
    var a=g.person("S01")
    for i in 8:
        a.stats[i]=90
        a.grades[i]=6
    for role in 4:
        for tier in 7:
            check(J.NAMES[role][tier]!="" and J.DESCRIPTIONS[role][tier]!="" and C.duration(role,tier)==J.DAYS[role][tier]*3,"catalog")
            a.fans=0
            a.fame[role]=maxi(0,J.FAME[tier]-1)
            if J.FAME[tier]>0:
                check(g.work_reason(a,role,tier)=="職涯知名度不足","fame gate")
            a.fame[role]=J.FAME[tier]
            check(g.work_reason(a,role,tier)=="","unlocked")
    a.fame=[30000,30000,30000,30000]
    check(g.book("S01",0,6).ok and g.s.clock.active[0].end==120,"world tour")
    check(not g.book("S01",1,0).ok,"exclusive")
    var h=G.new()
    check(h.restore_data(JSON.stringify(g.s)) and C.busy(h,"S01"),"long booking save")
    while not h.s.clock.active.is_empty():
        if not h.s.meta.pending.is_empty():P.resolve(h,1)
        h.advance_shift()
    check(h.s.clock.history.size()==1 and h.s.clock.history[0].result.ok,"long completion")
    check(h.person("S01").fame[0]>30000,"fame reward")
    var old=G.new()
    old.found_company("林星澄","星途公司",0,0,"custom",[40,40,40,40,40,40,40,40],99)
    var v=old.s.duplicate(true)
    v.v=7
    v.people.erase("S04")
    v.people.S01.kind=0
    v.people.S01.price=75000
    var upgraded=G.new()
    check(upgraded.restore_data(JSON.stringify(v)) and upgraded.s.v==8 and upgraded.featured().size()==5,"v7 migration")
    print("CAREER JOB TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
