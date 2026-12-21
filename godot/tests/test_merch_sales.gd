extends SceneTree
const G=preload("res://scripts/studio.gd")
const B=preload("res://scripts/business.gd")
var failures=0
func check(ok,label):
    if not ok:
        failures+=1
        push_error("FAIL "+label)
func _initialize():
    var g=G.new()
    check(B.produce(g,1,"S01",-1,100,90).ok,"produce")
    var m=g.s.biz.merch[0]
    m.stock=1
    B.day(g)
    check(m.stock==0 and not m.active and m.sold==1,"sell out")
    var n=B.next_notice(g)
    check(n.id==m.id and n.members==["S01"] and n.sold==1,"notice contents")
    B.day(g)
    check(g.s.biz.notices.size()==1,"no duplicate notice")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and not B.next_notice(copy).is_empty(),"notice persists")
    B.acknowledge(copy)
    check(B.next_notice(copy).is_empty(),"acknowledge")
    var funds=copy.s.funds
    var finance=copy.s.finance.duplicate(true)
    var id=copy.s.biz.merch[0].id
    check(B.remove(copy,id).ok and copy.s.biz.merch.is_empty() and copy.s.funds==funds,"delete without changing funds")
    check(not finance.days.is_empty() and copy.s.finance==finance,"financial history preserved")
    check(not B.remove(copy,id).ok,"missing record")
    check(copy.restore_data(JSON.stringify(copy.s)),"save after deletion")
    check(B.produce(copy,2,"S02",-1,100,200).ok,"produce again")
    var active_id=copy.s.biz.merch[0].id
    check(B.remove(copy,active_id).ok and copy.s.biz.merch.is_empty(),"delete active listing")
    var old=copy.s.duplicate(true)
    old.biz.erase("notices")
    check(copy.restore_data(JSON.stringify(old)) and copy.s.biz.notices.is_empty(),"legacy migration")
    print("MERCH SALES failures ",failures)
    quit(1 if failures else 0)
