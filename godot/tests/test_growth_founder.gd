extends SceneTree
const G=preload("res://scripts/studio.gd")
const P=preload("res://scripts/production.gd")
var total=0
var bad=0
func check(ok,label):
    total+=1
    if not ok:
        bad+=1
        push_error("FAIL "+label)
func _initialize():
    var g=G.new()
    var a=g.person("S01")
    a.grades[0]=2
    var stat=a.stats[0]
    check(P.buy(g,"vocal").ok and P.use_item(g,"vocal","S01").ok,"use item")
    check(a.stats[0]==stat and a.skill_xp[0]==60,"item adds experience only")
    var r=g.gain_skill(a,0,45)
    check(a.stats[0]==stat+1 and a.skill_xp[0]==5 and r.levels==1,"level and overflow")
    a.grades[0]=6
    a.stats[0]=99
    a.skill_xp[0]=95
    r=g.gain_skill(a,0,60)
    check(a.stats[0]==100 and a.skill_xp[0]==0 and r.xp==5,"cap")
    check(g.gain_skill(a,0,60).xp==0,"no overflow at cap")
    check(g.restore_data(JSON.stringify(g.s)),"growth save")
    for role in 4:
        var h=G.new()
        check(h.found_company("林星澄","銀河經紀公司",role%2,role,"custom",[40,40,40,40,40,40,40,40],99+role%2).ok,"found custom "+str(role))
        check(h.person("BOSS").stats[0]==40 and h.s.founder.company=="銀河經紀公司" and h.own().size()==5,"founder data")
        var roles=[]
        for id in h.featured():roles.append(h.person(id).role)
        roles.sort()
        check(roles.size()==5 and roles.has(0) and roles.has(1) and roles.has(2) and roles.has(3),"four careers and founder")
        check(h.restore_data(JSON.stringify(h.s)) and h.person("BOSS").face==99+role%2,"founder save")
        check(not h.found_company("再來","另一公司",0,0,"custom",[40,40,40,40,40,40,40,40],99).ok,"no duplicate founder")
    var h=G.new()
    check(h.found_company("陳星辰","星光公司",1,1,"preset",[40,40,40,40,40,40,40,40],100).ok and h.person("BOSS").stats[2]==74,"preset")
    var invalid=G.new()
    check(not invalid.found_company("測試","測試公司",0,0,"custom",[45,40,40,40,40,40,40,40],99).ok,"budget")
    var old=G.new().s.duplicate(true)
    old.v=6
    old.erase("founder")
    for p in old.people.values():p.erase("skill_xp")
    check(invalid.restore_data(JSON.stringify(old)) and invalid.s.v==8 and invalid.person("S01").skill_xp.size()==8,"v6 migration")
    print("GROWTH FOUNDER TESTS %d / %d passed"%[total-bad,total])
    quit(1 if bad else 0)
