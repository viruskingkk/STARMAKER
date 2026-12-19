extends SceneTree
const F=preload("res://tests/legacy_fixture.gd")
const Model=preload("res://scripts/studio.gd")
var total=0
var bad=0

func check(ok,label):
    total+=1
    if not ok:
        bad+=1
        push_error("FAIL "+str(label))

func advance_all(g,n=1):
    var target=g.s.day+n
    while g.s.day<target:
        if not g.s.meta.pending.is_empty():Production.resolve(g,1)
        g.advance()
    if not g.s.meta.pending.is_empty():Production.resolve(g,1)

const Production=preload("res://scripts/production.gd")

func _initialize():
    var g=F.researched(Model.new(),true)
    var faces={}
    var names={}
    var agencies={}
    var groups=[0,0,0,0]
    var tabs={}
    for a in g.s.people.values():
        faces[a.face]=true
        names[a.name]=true
        groups[a.kind]+=1
        if a.kind==2:agencies[a.agency]=true
        tabs["%s-%d-%d"%[a.region,a.role,a.kind]]=true
    check(faces.size()==147 and names.size()==147 and groups==[48,48,48,3],"face, identity & roster coverage")
    check(agencies.size()==22,"rival agencies")
    for region in g.catalog.regions:
        for role in 4:
            for k in 3:
                var key="%s-%d-%d"%[region,role,k]
                check(tabs.has(key),key)
    check(g.restore_data(JSON.stringify(g.s)),"fresh JSON round trip")
    var before=g.s.funds
    var fee=g.price(g.person("T001"))
    check(g.sign("T001").ok and g.s.funds==before-fee,"sign")
    check(not g.sign("T001").ok and g.own().size()==4,"reject duplicate")
    check(not g.sign("T002").ok,"collaboration only")
    check(g.offer_reason(g.person("T003"))=="","transfer can negotiate")
    check(not g.perform("S01",3,0,"T003").ok,"wrong type")
    var a=g.person("S01")
    var rival=g.person("T003")
    var p=g.price(rival)
    var prior_credits=int(rival.credits[0])
    var play=g.perform("S01",0,0,"T003")
    check(play.ok and play.fee==26000 and play.pay==play.gross-play.fee,"cost")
    check(rival.bond>=25 and g.s.deals==1,"bond")
    check(not g.train(a.id,1).ok and not g.rest(a.id).ok,"one action")
    check(g.offer_reason(rival)=="","low bond permits an offer")
    advance_all(g)
    check(not g.perform("S02",0,0,rival.id).ok,"cooldown")
    check(g.perform("S02",0,0,"T002").ok and g.person("T002").kind==1,"independent artist keeps contract")
    advance_all(g)
    check(g.perform(a.id,0,0,rival.id).ok and g.price(rival)<p,"second collaboration")
    check(g.sign(rival.id).ok and g.s.scouts==1 and rival.kind==3,"transfer")
    check(rival.credits[0]==prior_credits+2 and rival.works.size()==2 and rival.used==g.s.day and not g.perform(rival.id,0).ok,"joint history and daily transfer limit")
    var c=g.new_draft()
    c.name="雲映澄"
    c.stage="YUN"
    c.sub=2
    c.role=3
    c.stats[3]=65
    c.stats[5]=65
    c.stats[4]=40
    check(not g.custom(c).ok,"overspent points")
    c.stats[4]=35
    check(g.custom(c).ok and g.remaining(c)==0,"custom artist")
    var artist=g.person(c.id)
    for r in 4:
        advance_all(g,2)
        var res=g.perform(c.id,r)
        check(res.ok and artist.credits[r]==1 and artist.fame[r]>0 and artist.xp[r]==15,"role "+str(r))
    check(artist.works.size()==4,"acting and TV separated")
    var d=artist.duplicate(true)
    d.hair=0
    d.stats[0]=100
    check(g.custom(d).ok and g.person(c.id).stats[0]!=100 and g.person(c.id).works.size()==4,"edit preserves progress")
    check(g.upgrade(3).ok and g.s.rooms[3]==1,"invest")
    advance_all(g,2)
    check(g.train("S03",2).ok,"training")
    check(g.restore_data(JSON.stringify(g.s)) and g.s.scouts==1 and g.person("U1").works.size()==4,"midgame JSON round trip")
    g.reset()
    F.researched(g,true)
    rival=g.person("T003")
    p=g.price(rival)
    advance_all(g,rival.expiry-1)
    check(abs(p-g.price(rival)*2)<=100 and g.sign(rival.id).ok,"expiry")
    g.reset()
    F.researched(g,true)
    g.s.funds=0
    check(not g.sign("T001").ok and not g.upgrade(0).ok,"enforce budget")
    check(g.perform("S01",1).ok and g.s.funds>0,"recover with basic job")
    for i in 21:
        d=g.new_draft()
        d.name="自訂"+str(i)
        check(g.custom(d).ok,"roster add "+str(i))
    check(g.own().size()==24 and not g.sign("T004").ok,"capacity")
    for i in 100:
        for me in g.own():
            if me.fatigue>=80:g.rest(me.id)
            else:g.perform(me.id,i%4)
        advance_all(g)
    check(g.s.log.size()==150 and g.s.balance.size()==42 and g.person("S02").works.size()==64,"history caps")
    check(g.restore_data(JSON.stringify(g.s)) and g.own().size()==24 and g.s.day==101,"100-day full roster")
    var raw=FileAccess.get_file_as_string("res://tests/v2.json")
    var earlier=JSON.parse_string(raw)
    check(g.restore_data(raw),"v2 import")
    check(g.s.funds==earlier.funds and g.s.day==32 and g.own().size()==1 and g.s.rooms[3]==1,"v2 company")
    a=g.person("U1")
    check(a.role==1 and a.sub==3 and a.credits==[0,1,0,0] and a.stats[2]==earlier.artists[0].stats.acting and a.works[0].pay==earlier.artists[0].totalEarned,"v2 individual")
    check(g.restore_data(JSON.stringify(g.s)) and g.own().size()==1,"v2 to v3 round trip")
    var old=g.s.duplicate(true)
    earlier.artists[0].stats.acting=888
    check(not g.restore_data(JSON.stringify(earlier)) and old==g.s,"reject invalid v2 safely")
    var corrupt=g.s.duplicate(true)
    corrupt.people["U1"].face=999
    check(not g.restore_data(JSON.stringify(corrupt)) and old==g.s and not g.restore_data("[]"),"reject invalid v3 safely")
    print("STUDIO TESTS  %d / %d passed"%[total-bad,total])
    quit(1 if bad else 0)
