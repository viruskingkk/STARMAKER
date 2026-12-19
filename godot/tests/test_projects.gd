extends SceneTree
const G=preload("res://scripts/studio.gd")
const P=preload("res://scripts/projects.gd")
const E=preload("res://scripts/production.gd")
const C=preload("res://scripts/schedule.gd")
class Controlled extends "res://scripts/studio.gd":
    var mode=0
    func roll(bound):
        if mode==1 and bound==100:return 0
        if mode==2 and bound==100:return 99
        return super.roll(bound)
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func tick(g,n=1):
    for i in n:
        if not g.s.meta.pending.is_empty():E.resolve(g,1)
        g.advance_shift()
func _initialize():
    var g=Controlled.new()
    check(g.rest("S01").ok,"rest reserved")
    check(C.activity(g,"S01").label=="休息中" and C.activity(g,"S01").left!="","rest status")
    check(not g.train("S01",0).ok and not g.book("S01",0).ok,"rest blocks")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and C.activity(copy,"S01").type=="rest","rest save")
    tick(g,3)
    check(C.activity(g,"S01").type=="idle","rest completes")
    g=Controlled.new()
    g.mode=1
    g.next_full_day()
    check(g.s.clock.tick==1 and g.s.clock.advance_target==3 and not g.s.meta.pending.is_empty(),"early event pauses")
    E.resolve(g,1)
    g.resume_day()
    check(g.s.clock.tick==2 and g.s.meta.pending.shift==2,"middle event pauses")
    E.resolve(g,1)
    g.resume_day()
    check(g.s.clock.tick==3 and g.s.day==2 and g.s.clock.advance_target==0 and not g.s.meta.pending.is_empty(),"late event pauses")
    E.resolve(g,1)
    g=Controlled.new()
    g.mode=0
    check(g.s.projects.is_empty(),"fresh")
    var r=P.create(g,"S01",0,P.TITLES[0][0])
    check(r.ok,"create single")
    var id=r.id
    check(not P.publish(g,id).ok,"cannot publish incomplete")
    check(P.assign(g,id,0).ok,"self lyric")
    var p=P.find(g,id)
    check(p.steps[0].end-p.steps[0].start==4 and C.busy(g,"S01"),"self duration and reservation")
    check(not P.assign(g,id,1).ok and not g.train("S01",0).ok,"exclusive")
    tick(g,4)
    check(not P.ready(p,2),"recording dependency")
    g.person("T001").kind=3
    check(P.assign(g,id,1,"T001").ok,"collaborative composition")
    check(p.steps[1].end-p.steps[1].start==3,"collaborative duration")
    tick(g,3)
    check(P.assign(g,id,2).ok,"record after dependencies")
    tick(g,3)
    check(P.complete(p),"single complete")
    g.mode=2
    var funds=g.s.funds
    check(not P.publish(g,id).ok and p.steps[2].state=="open" and g.s.funds<funds,"failed release requires rework")
    check(not P.publish(g,id).ok,"no immediate retry")
    g.mode=0
    check(P.assign(g,id,2).ok,"rework")
    tick(g,3)
    g.mode=1
    check(P.publish(g,id).ok and p.status=="released","successful release")
    check(not P.create(g,"S01",0,P.TITLES[0][0]).ok,"released title unavailable")
    check(g.s.archive.size()>0 and g.s.awards.works.size()>0,"career and awards")
    check(copy.restore_data(JSON.stringify(g.s)),"project save round trip")
    var album=P.create(g,"S01",1,P.TITLES[1][0])
    check(album.ok and P.find(g,album.id).steps.size()==7,"album two tracks and mastering")
    for type in [2,3,4]:
        check(P.stages(type).size()==4,"screen and host stages")
    print("PROJECT TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
