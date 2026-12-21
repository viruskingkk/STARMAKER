extends SceneTree
const G=preload("res://scripts/studio.gd")
const T=preload("res://scripts/talent.gd")
const C=preload("res://scripts/scouting.gd")
const P=preload("res://scripts/production.gd")
var total=0
var bad=0
func check(ok,label):
    total+=1
    if not ok:
        bad+=1
        push_error("FAIL "+label)
func days(g,n):
    var until=g.s.day+n
    var steps=0
    while g.s.day<until and steps<100:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
        steps+=1
func _initialize():
    var g=G.new()
    check(g.catalog.artists.size()==163,"163 unique catalog artists")
    var faces={}
    for a in g.catalog.artists:faces[int(a.face)]=true
    check(faces.size()==163 and faces.has(165),"trainee portraits")
    check(C.stage(g,"T001")==0 and not g.sign("T001").ok,"undiscovered cannot sign")
    check(C.search(g,0,0,0).ok and not C.available(g,0) and not C.search(g,0,1).ok,"scout booking")
    check(g.restore_data(JSON.stringify(g.s)),"search save")
    days(g,3)
    check(g.s.scouting.known.size()==1,"search result")
    var id=g.s.scouting.known.keys()[0]
    check(C.stage(g,id)==1,"initial discovery")
    check(C.assess(g,0,id).ok,"R observation")
    days(g,1)
    check(C.stage(g,id)==2 and not C.assess(g,0,id).ok,"R cap")
    check(C.hire(g,2,0).ok and C.assess(g,1,id).ok,"SR evaluation")
    days(g,1)
    check(C.stage(g,id)==3 and C.assess(g,1,id).ok,"audition")
    days(g,2)
    check(C.stage(g,id)==4,"deep evaluation")
    # Exercise professional signing independently of the campus search result.
    # Campus searches now preferentially find minors, who use trainee contracts.
    id="T001"
    g.s.scouting.known[id]=4
    g.s.scouting.deadlines[id]=g.s.day+10
    g.s.rep=100
    check(g.sign(id,2).ok and C.stage(g,id)==5,"sign")
    var a=g.person(id)
    var oldid=a.id
    check(not g.rename_artist(id,"A","藝名").ok and g.rename_artist(id,"林映月","月光").ok and g.label(a)=="月光" and a.id==oldid,"rename")
    check(not g.update_profile(id,"另一人","新藝名",99,"歌唱","簡介").ok and a.name=="林映月","invalid profile atomic")
    check(g.update_profile(id,"林映月","月光",23,"爵士演唱","擅長現場演出").ok and a.age==23 and a.specialty=="爵士演唱","profile fields")
    check(g.restore_data(JSON.stringify(g.s)) and g.person(id).name=="林映月" and g.person(id).stage=="月光","rename persistence")
    a=g.person(id)
    a.grades[0]=2
    a.stats[0]=79
    a.skill_xp[0]=95
    a.carry[0]=0
    a.hidden_skill=7
    var gain=g.gain_skill(a,0,10)
    check(a.stats[0]==80 and a.skill_xp[0]==0 and gain.levels==1 and g.gain_skill(a,0,100).xp==0,"grade cap")
    a.training_count=3
    var funds=g.s.funds
    check(T.breakthrough(g,id,0).ok and a.grades[0]==3 and g.s.funds==funds-75000,"breakthrough")
    a.skill_xp[0]=0
    a.carry[0]=0
    check(g.gain_skill(a,0,10).xp==11,"grade multiplier")
    check(g.restore_data(JSON.stringify(g.s)),"talent save")
    var h=G.new()
    check(h.train("S01",0).ok and not h.book("S01",0).ok,"training locks work")
    days(h,1)
    check(h.book("S01",0).ok and not h.train("S01",0).ok,"work locks training")
    var legacy=G.new().s.duplicate(true)
    legacy.erase("scouting")
    for p in legacy.people.values():
        for key in ["grades","carry","professional_grade","professional","professional_xp","potential","hidden_skill","reputation","training_count"]:p.erase(key)
    check(h.restore_data(JSON.stringify(legacy)) and h.s.people.size()==163 and h.person("S01").grades.size()==8,"legacy migration")
    print("TALENT SCOUTING TESTS %d / %d passed"%[total-bad,total])
    quit(1 if bad else 0)
