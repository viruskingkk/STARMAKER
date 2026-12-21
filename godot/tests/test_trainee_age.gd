extends SceneTree
const G=preload("res://scripts/studio.gd")
var fails=0
func check(ok,label):
    if not ok:
        fails+=1
        push_error("FAIL "+label)
func _initialize():
    var g=G.new()
    var a=g.person("N049")
    check(a.age==13 and a.kind==0,"13-year-old candidate")
    g.s.scouting.known[a.id]=3
    check(g.Contracts.reason(g,a)!="","direct contract blocked")
    check(g.Production.enroll(g,a.id).ok,"trainee enrollment")
    check(g.s.meta.trainees.has(a.id) and not g.book(a.id,a.role).ok,"training status")
    var d=g.new_draft()
    d.name="林星澄"
    d.age=12
    check(not g.custom(d).ok,"under 13 rejected")
    d.age=13
    check(g.custom(d).ok and g.s.meta.trainees.has(d.id),"custom minor is trainee")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and copy.person(a.id).age==13,"save round trip")
    check(not g.update_profile("S01","測試藝人","",13,"歌唱","").ok,"protect debuted artist")
    print("TRAINEE AGE failures ",fails)
    quit(1 if fails else 0)
