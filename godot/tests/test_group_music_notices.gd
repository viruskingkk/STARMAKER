extends SceneTree
const G=preload("res://scripts/studio.gd")
const J=preload("res://scripts/career_jobs.gd")
class Controlled extends "res://scripts/studio.gd":
    var force_success=false
    func roll(bound):
        if force_success and bound==100:return 0
        return super.roll(bound)
var fails=0
func check(ok,label):
    if not ok:
        fails+=1
        push_error("FAIL "+label)
func _initialize():
    var g=Controlled.new()
    check(J.ABILITY[2]<J.ABILITY[3],"local before national")
    check(J.ABILITY.slice(2).all(func(v):return v>=J.ABILITY[2]),"progressive")
    var ids=g.Production.candidates(g).map(func(a):return a.id)
    if ids.size()<2:
        for a in g.s.people.values():
            if a.kind!=3 and a.role==0:
                a.kind=3
                a.agency=g.s.founder.company
                break
        ids=g.Production.candidates(g).map(func(a):return a.id)
    check(ids.size()>=2,"two singers")
    if ids.size()<2:
        quit(1)
        return
    check(g.Production.create_group(g,"星光測試",ids.slice(0,2)).ok,"group")
    var r=g.Projects.create_group(g,0,0,g.Projects.TITLES[0][0])
    check(r.ok,"group project")
    var p=g.Projects.find(g,r.id)
    check(p.members.size()==2 and p.group=="星光測試","credits")
    check(not g.Production.disband(g,0).ok,"draft protected")
    for step in [0,1,2]:
        check(g.Projects.assign(g,r.id,step).ok,"assign "+str(step))
        var t=p.steps[step]
        if step==2:
            for id in p.members:check(g.Projects.busy(g,id),"recording reserves "+str(id))
        while int(g.s.clock.tick)<int(t.end):
            if not g.s.meta.pending.is_empty():g.Production.resolve(g,1)
            g.advance_shift()
    check(g.Projects.complete(p),"complete")
    g.force_success=true
    check(g.Projects.publish(g,r.id).ok,"group release")
    check(g.s.awards.works.any(func(w):return w.group and w.title=="《"+p.title+"》"),"group award entry")
    for id in p.members:check(g.Archive.for_person(g,id).any(func(w):return w.title=="《"+p.title+"》"),"member credit")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)),"group save")
    var first=int(g.Awards.SERIES[0][2])
    g.s.day=first+2
    g.Awards.tick(g)
    g.Showbiz.tick(g)
    var n=g.Showbiz.next_notice(g)
    check(not n.is_empty() and int(n.due)+5==int(g.s.day)+3,"notice three days ahead")
    g.Showbiz.acknowledge(g,n.series,n.due)
    g.Showbiz.tick(g)
    check(g.Showbiz.next_notice(g).is_empty(),"no duplicate")
    print("GROUP/NOTICE failures ",fails)
    quit(1 if fails else 0)
