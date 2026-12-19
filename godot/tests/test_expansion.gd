extends SceneTree
const G=preload("res://scripts/studio.gd")
const Music=preload("res://scripts/music_catalog.gd")
class Controlled extends "res://scripts/studio.gd":
    var accept=false
    func roll(n):
        if n==100:return 0 if accept else 99
        return n-1
var total=0
var failed=0
func check(ok,msg):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+msg)
func advance(g,n):
    for i in n:
        g.s.meta.pending={}
        g.advance_shift()
func _initialize():
    var g=Controlled.new()
    g.s.scouting.known["T003"]=4
    var rival=g.person("T003")
    check(g.offer_reason(rival)=="","low bond transfer opens")
    var price=g.Contracts.suggested(g,rival)
    var fee=g.Contracts.buyout(g,rival)
    var funds=g.s.funds
    check(not g.sign_offer("T003",price,3).ok and g.s.funds==funds,"rejection preserves funds")
    g.accept=true
    check(g.sign_offer("T003",price,3).ok,"negotiated transfer")
    check(g.s.funds==funds-price-fee and rival.deal.years==3 and rival.expiry==1081,"terms and charges")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and copy.person("T003").deal.years==3,"contract save")
    check(g.sign_offer("T003",price,2,true).ok and rival.deal.years==2,"renewal")
    rival.deal.end=g.s.day
    g.Contracts.tick(g)
    check(rival.kind==0 and not rival.has("deal"),"expired artist released")
    var h=Controlled.new()
    h.accept=true
    h.s.scouting.known["T001"]=4
    check(h.sign_offer("T001",h.price(h.person("T001")),1).ok,"sign singer")
    check(h.Production.create_group(h,"晨光",["S01","T001"]).ok,"group created")
    h.person("S01").fatigue=70
    h.person("T001").fatigue=70
    check(h.Production.group_rest(h,0).ok,"group rest")
    check(not h.train("S01",0).ok and not h.train("T001",0).ok,"group reserves everyone")
    advance(h,3)
    check(h.person("S01").fatigue==25 and h.person("T001").fatigue==25,"all members recover")
    check(h.Production.group_action(h,0,true,{"focus":1}).ok,"group training")
    advance(h,3)
    check(h.Business.chemistry(h.s.meta.groups[0]).dance>=32,"group chemistry")
    check(h.Business.book(h,4,"",0).ok,"group concert")
    advance(h,6)
    var result=h.s.clock.history[0].result
    check(result.has("merch") and result.merch.sold>0 and result.merch.net>0,"concert merchandise")
    check(h.s.log.any(func(l):return l.type=="演唱會周邊收入" and l.money>0),"merch ledger income")
    check(h.preview_queue.size()>0,"completed work queued")
    var d=Controlled.new()
    check(d.Delegation.start(d,"S01",0,3).ok,"delegation start")
    check(d.Schedule.occupied(d,"S01") and not d.book("S01",0).ok,"delegation reserves")
    check(d.restore_data(JSON.stringify(d.s)),"delegation save")
    var xp=d.person("S01").skill_xp[0]+d.person("S01").stats[0]*100
    advance(d,9)
    check(d.person("S01").skill_xp[0]+d.person("S01").stats[0]*100>xp,"delegation gains")
    check(not d.s.delegations.has("S01"),"delegation ends")
    check(Music.NAMES.size()==32,"32 titles")
    for i in Music.NAMES.size():
        check(ResourceLoader.exists("res://audio/songs/song_%02d.ogg"%i),"audio "+str(i))
    print("EXPANSION TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
