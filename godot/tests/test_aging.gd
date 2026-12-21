extends SceneTree
const G=preload("res://scripts/studio.gd")
const A=preload("res://scripts/aging.gd")
const UI=preload("res://scripts/main.gd")
var failures=0
func check(ok,label):
    if not ok:
        failures+=1
        push_error("FAIL "+label)
func _initialize():
    var g=G.new()
    var p=g.person("N049")
    check([A.stage(13),A.stage(16),A.stage(18),A.stage(23),A.stage(30)]==[0,1,2,3,4],"stage boundaries")
    var ui=UI.new()
    var paths=[]
    for age in [13,16,18,23,30]:
        var sample=p.duplicate()
        sample.age=age
        var tex=ui.portrait(sample)
        paths.append(tex.atlas.resource_path)
        check(tex.region==Rect2(3,3,250,250),"same portrait cell "+str(age))
    check(paths.duplicate().size()==5 and paths[0]!=paths[4] and paths[1]!=paths[2] and paths[2]!=paths[3],"distinct age art")
    p.next_birthday=g.s.day+1
    g.advance_day()
    check(p.age==14 and p.next_birthday==g.s.day+360,"birthday advances")
    p.age=15
    p.next_birthday=g.s.day+1
    g.advance_day()
    check(p.age==16 and A.stage(p.age)==1,"automatic stage change")
    g.s.clock=g.Schedule.fresh(g.s.day)
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and copy.person("N049").next_birthday==p.next_birthday,"birthday saved")
    var old=g.s.duplicate(true)
    for a in old.people.values():a.erase("next_birthday")
    check(copy.restore_data(JSON.stringify(old)) and copy.person("N049").next_birthday>copy.s.day,"legacy migration")
    ui.music.free()
    ui.sound.free()
    ui.replay_audio.free()
    ui.free()
    print("AGING TEST failures ",failures)
    quit(1 if failures else 0)
