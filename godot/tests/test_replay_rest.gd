extends SceneTree
const G=preload("res://scripts/studio.gd")
const C=preload("res://scripts/schedule.gd")
class Controlled extends "res://scripts/studio.gd":
    func roll(bound):
        if bound==100:return 99
        return super.roll(bound)
var failed=0
var count=0
func check(ok,description):
    count+=1
    if not ok:
        failed+=1
        push_error("FAIL "+description)
func _initialize():
    for shift in 3:
        var g=Controlled.new()
        for j in shift:g.advance_shift()
        var a=g.person("S01")
        check(a.stats.size()==8 and a.skill_xp.size()==8 and a.carry.size()==8,"fresh ability fields")
        a.fatigue=75
        a.mood=40
        a.skill_xp=[31,42,53,64,25,36,47,58]
        var stats=a.stats.duplicate()
        var xp=a.skill_xp.duplicate()
        check(g.rest("S01").ok,"rest booked "+str(shift))
        check(C.activity(g,"S01").type=="rest" and not g.train("S01",0).ok,"rest blocks schedule")
        while not C.training(g,"S01").is_empty():g.advance_shift()
        check(a.stats==stats and a.skill_xp==xp,"rest preserves abilities and XP")
        check(a.fatigue==30 and a.mood==58,"rest recovers without busy fatigue")
        check(g.s.log[0].text.contains("能力與經驗保留"),"rest log")
        var copy=G.new()
        check(copy.restore_data(JSON.stringify(g.s)),"save roundtrip")
    var legacy=G.new().s.duplicate(true)
    for a in legacy.people.values():
        a.skill_xp.pop_back()
        a.carry.pop_back()
    var restored=G.new()
    check(restored.restore_data(JSON.stringify(legacy)) and restored.person("S01").skill_xp.size()==8,"repair seven-entry saves")
    print("REST TESTS %d / %d passed"%[count-failed,count])
    quit(1 if failed else 0)
