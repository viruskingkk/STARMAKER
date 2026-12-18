extends SceneTree
const G=preload("res://scripts/studio.gd")
const C=preload("res://scripts/scouting.gd")
const P=preload("res://scripts/production.gd")
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func days(g,n):
    var end=g.s.day+n
    var steps=0
    while g.s.day<end and steps<100:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
        steps+=1
func _initialize():
    var g=G.new()
    g.s.scouting.known["T001"]=1
    g.s.scouting.known["T006"]=1
    check(C.shortlist(g,"T001").ok and g.s.scouting.shortlist.has("T001"),"save candidate")
    check(not C.shortlist(g,"T099").ok and not C.shortlist(g,"S01").ok,"reject invalid")
    check(C.search(g,0,0).ok,"continue search while saved")
    var funds=g.s.funds
    check(not C.audition(g,"T001",0).ok,"R cannot audition")
    check(C.audition(g,"T001").ok and g.s.funds==funds-C.AUDITION_COST,"paid audition")
    check(not C.audition(g,"T001").ok and not C.assess(g,0,"T001").ok,"no duplicate")
    check(g.restore_data(JSON.stringify(g.s)) and g.s.scouting.shortlist.has("T001"),"pending audition save")
    days(g,2)
    check(C.stage(g,"T001")==3 and g.s.scouting.shortlist.has("T001"),"paid result retained")
    check(C.hire(g,1,0).ok,"hire S")
    funds=g.s.funds
    check(C.audition(g,"T006",1).ok and g.s.funds==funds and C.audition_agent(g)<0,"free S audition")
    check(g.restore_data(JSON.stringify(g.s)),"free audition save")
    days(g,1)
    check(C.stage(g,"T006")==3 and C.audition_agent(g)==1,"free audition completes")
    check(C.shortlist(g,"T001",false).ok and not g.s.scouting.shortlist.has("T001"),"remove candidate")
    check(C.shortlist(g,"T006").ok and P.enroll(g,"T006").ok and not g.s.scouting.shortlist.has("T006"),"enroll clears bank")
    check(g.restore_data(JSON.stringify(g.s)),"enrolled save")
    var old=g.s.duplicate(true)
    old.scouting.erase("shortlist")
    check(g.restore_data(JSON.stringify(old)) and g.s.scouting.shortlist.is_empty(),"v083 migration")
    var bad=g.s.duplicate(true)
    bad.scouting.shortlist["missing"]=1
    check(not g.restore_data(JSON.stringify(bad)),"reject corrupt bank")
    print("TALENT BANK TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
