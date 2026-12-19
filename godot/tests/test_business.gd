extends SceneTree
const G=preload("res://scripts/studio.gd")
const B=preload("res://scripts/business.gd")
const P=preload("res://scripts/production.gd")
const C=preload("res://scripts/schedule.gd")
const S=preload("res://scripts/scouting.gd")
var total=0
var failed=0
func check(ok,label):
    total+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func tick(g,n):
    for i in n:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
func _initialize():
    var g=G.new()
    g.s.scouting.known["T001"]=1
    check(S.shortlist(g,"T001").ok,"save candidate")
    g.person("T001").kind=2
    check(S.shortlist(g,"T001",false).ok and not g.s.scouting.shortlist.has("T001"),"remove transferred candidate")
    check(not S.shortlist(g,"T001",false).ok,"missing candidate")
    g.person("S02").role=0
    g.person("S02").sub=-1
    g.person("S03").role=3
    g.person("S03").sub=-1
    check(P.create_group(g,"晨星",["S01","S02"]).ok,"group creation")
    check(P.group_action(g,0,true,{"focus":1}).ok,"dance training")
    check(C.occupied(g,"S01") and C.occupied(g,"S02"),"training locks group")
    tick(g,3)
    var chem=B.chemistry(g.s.meta.groups[0])
    check(chem.dance==32 and chem.vocal==20,"separate chemistry")
    check(not B.book(g,3,"",0,"S01").ok,"host must differ")
    var r=B.book(g,3,"",0,"S03")
    check(r.ok and C.occupied(g,"S01") and C.occupied(g,"S02") and C.occupied(g,"S03"),"internal program locks everyone")
    check(not g.train("S03",3).ok and not P.disband(g,0).ok,"no double booking or disband")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)),"program save")
    var funds=copy.s.funds
    tick(copy,6)
    check(copy.s.biz.history.size()==1 and copy.s.funds>funds,"program settled")
    check(B.chemistry(copy.s.meta.groups[0]).team==24,"team chemistry")
    check(copy.person("S03").credits[3]>0,"host credit")
    check(B.book(copy,0,"S01").ok,"solo fan meet")
    tick(copy,3)
    check(B.book(copy,1,"",0).ok,"group fan meet")
    tick(copy,6)
    for id in ["S01","S02"]:check(copy.rest(id).ok,"group recovery")
    tick(copy,3)
    check(B.book(copy,5,"",0).ok,"group variety")
    tick(copy,6)
    check(B.produce(copy,0,"S01",-1,100,250).ok,"merch production")
    check(B.price(copy,1,300).ok,"change price")
    check(copy.restore_data(JSON.stringify(copy.s)),"merch save")
    tick(copy,3)
    var merch=copy.s.biz.merch[0]
    check(merch.sold>0 and merch.stock<100 and merch.revenue==merch.sold*300,"daily merch sales")
    check(B.stop(copy,1).ok,"stop sales")
    var sold=merch.sold
    tick(copy,3)
    check(merch.sold==sold,"stopped inventory")
    check(copy.restore_data(JSON.stringify(copy.s)),"final save")
    print("BUSINESS TESTS %d / %d passed"%[total-failed,total])
    quit(1 if failed else 0)
