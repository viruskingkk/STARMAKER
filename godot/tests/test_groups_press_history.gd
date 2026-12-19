extends SceneTree
const G=preload("res://scripts/studio.gd")
const P=preload("res://scripts/production.gd")
const E=preload("res://scripts/press.gd")
const C=preload("res://scripts/schedule.gd")
const A=preload("res://scripts/career_archive.gd")
var failed=0
var total=0
func check(ok,msg):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+msg)
func _initialize():
    var g=G.new()
    var ids=[]
    for i in 11:
        var a=g.new_draft()
        a.name="測試歌手"+str(i)
        a.role=0
        a.sub=-1
        check(g.custom(a).ok,"create artist")
        ids.append(a.id)
    check(not P.create_group(g,"超額團",ids).ok,"reject 11")
    check(P.create_group(g,"十人星團",ids.slice(0,10)).ok,"create ten")
    check(g.s.press[0].kind==1 and g.s.press[0].status=="open","debut offer")
    check(P.update_group(g,0,ids.slice(1,11)).ok and g.s.meta.groups[0].members.size()==10,"replace member")
    check(g.s.press[0].members==ids.slice(1,11),"refresh debut participants")
    check(not P.update_group(g,0,ids.slice(0,1)).ok,"minimum two")
    check(E.book(g,0).ok and C.occupied(g,ids[1]),"book press")
    check(not g.train(ids[1],0).ok and not P.update_group(g,0,ids.slice(0,10)).ok,"press locks schedule")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)),"press save roundtrip")
    for i in 3:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
    check(g.s.press[0].status=="done" and g.s.press[0].fans>0 and not C.occupied(g,ids[1]),"press settlement")
    check(g.book_group(0).ok,"ten person group show")
    check(copy.restore_data(JSON.stringify(g.s)),"ten person booking save")
    check(not P.update_group(g,0,ids.slice(0,10)).ok,"group work locks roster")
    var t=G.new()
    var target=""
    for a in t.s.people.values():
        if a.kind==2:target=a.id;break
    check(target!="","rival exists")
    var old=t.person(target).prior_works.duplicate(true)
    t.s.scouting.known[target]=4
    t.s.funds=10000000
    var signed=t.Contracts.submit(t,target,500000,2,false,true)
    check(signed.ok and t.person(target).prior_works==old,"transfer history retained")
    check(A.for_person(t,target).size()>=2 and A.for_person(t,target)[0].prior,"prior visible")
    check(t.s.press[0].kind==2 and t.s.press[0].members.has(target),"signing press offer")
    check(copy.restore_data(JSON.stringify(t.s)),"transfer save roundtrip")
    check(E.skip(t,0).ok and t.s.press[0].status=="skipped","decline press")
    print("GROUP PRESS HISTORY %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
