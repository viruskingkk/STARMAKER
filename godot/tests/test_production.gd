extends SceneTree
const F=preload("res://tests/legacy_fixture.gd")
const Studio=preload("res://scripts/studio.gd")
const P=preload("res://scripts/production.gd")
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)

func day(g,n=1):
    var end=g.s.day+n
    while g.s.day<end:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance()
    if not g.s.meta.pending.is_empty():P.resolve(g,1)

func _initialize():
    var g=F.researched(Studio.new())
    check(P.TASKS.size()==16 and P.EVENTS.size()==51 and P.SHOP.size()==20,"content counts")
    check(P.task_state(g,P.TASKS[0])=="progress" and P.task_state(g,P.TASKS[6])=="locked","initial tasks")
    check(not P.claim(g,"t01").ok,"early reward blocked")
    var trainee=g.person("T001")
    var cash=g.s.funds
    var fee=P.trainee_fee(g,trainee)
    check(fee<g.price(trainee)*0.25 and P.enroll(g,trainee.id).ok and g.s.funds==cash-fee,"low-cost trainee")
    check(not g.perform(trainee.id,0).ok and not P.graduate(g,trainee.id).ok,"trainee restrictions")
    for i in 3:
        check(g.train(trainee.id,0).ok,"trainee training "+str(i))
        day(g)
    check(P.graduate(g,trainee.id).ok and not g.s.meta.trainees.has(trainee.id),"graduate")
    check(not P.graduate(g,trainee.id).ok,"no repeat graduation")
    var members=["S01",trainee.id]
    check(not P.create_group(g,"星光",["S01","S01"]).ok,"duplicate members")
    check(P.create_group(g,"星光組合",members).ok,"group creation")
    check(not P.create_group(g,"其他團",members).ok,"membership exclusivity")
    check(P.group_action(g,0,true).ok and g.s.meta.groups[0].cohesion==20,"schedule practice")
    check(not g.book("S01",0).ok and not P.group_action(g,0,false).ok,"practice locks members")
    day(g)
    check(g.s.meta.groups[0].cohesion==32,"practice completes")
    day(g)
    var show=P.group_action(g,0,false)
    check(show.ok and show.members.size()==2 and g.s.meta.groups[0].shows==1,"group show")
    check(g.person("S01").used==g.s.day and trainee.credits[0]==1,"group credit")
    check(P.task_state(g,P.TASKS[10])=="locked","stage gate")
    check(P.buy(g,"vocal").ok,"buy")
    var stat=g.person("S01").stats[0]
    var xp=g.person("S01").skill_xp[0]
    var predicted=g.person("S01").duplicate(true)
    var growth=g.gain_skill(predicted,0,60)
    check(P.use_item(g,"vocal","S01").ok and g.person("S01").stats[0]==predicted.stats[0] and g.person("S01").skill_xp[0]==predicted.skill_xp[0],"use item")
    check(not P.use_item(g,"vocal","S01").ok,"consumption")
    check(P.buy(g,"spa").ok and not P.use_item(g,"spa","S01").ok,"daily item limit")
    check(P.launch(g,"charity","S01").ok and not P.launch(g,"charity","S01").ok,"campaign duplicate")
    var fans=g.person("S01").fans
    day(g)
    check(g.person("S01").fans>=fans+400,"campaign daily effects")
    day(g,3)
    check(g.s.meta.campaigns.is_empty(),"campaign expiry")
    check(P.claim(g,"t02").ok and not P.claim(g,"t02").ok,"one-time rewards")
    check(P.claim(g,"t04").ok and P.claim(g,"t05").ok and P.task_state(g,P.TASKS[6])=="ready","tier unlock")
    check(P.claim(g,"s01").ok,"stage claim")
    check(g.restore_data(JSON.stringify(g.s)) and g.s.meta.groups.size()==1 and g.s.meta.claims.has("s01"),"v4 round trip")
    var bad=g.s.duplicate(true)
    bad.meta.groups[0].members.append("missing")
    check(not g.restore_data(JSON.stringify(bad)),"reject corrupt group")
    check(P.disband(g,0).ok and g.s.meta.groups.is_empty(),"disband")
    var old=g.s.duplicate(true)
    old.v=3
    old.erase("meta")
    check(g.restore_data(JSON.stringify(old)) and g.s.v==8 and g.s.meta.claims.is_empty(),"v3 migration")
    for e in P.EVENTS.size():
        for choice in 2:
            g.reset()
            g.s.meta.pending={"index":e,"who":"S01","day":g.s.day}
            check(not g.advance().ok and g.s.day==1,"event blocks advance "+str(e))
            var initial=g.s.funds
            var effect=P.EVENTS[e][2][choice]
            var r=P.resolve(g,choice)
            check(r.ok and g.s.funds==initial+effect[1] and g.s.meta.history.size()==1,"event choice "+str(e)+"/"+str(choice))
            check(g.restore_data(JSON.stringify(g.s)),"event save "+str(e)+"/"+str(choice))
    g.reset()
    var events=0
    for i in 120:
        g.advance(7)
        if not g.s.meta.pending.is_empty():
            events+=1
            P.resolve(g,1)
    check(events>30 and g.s.meta.history.size()<=100,"random events distribution")
    print("PRODUCTION TESTS %d / %d passed; %d events over 120 advances"%[total-failed,total,events])
    quit(1 if failed else 0)
