extends SceneTree
const G=preload("res://scripts/studio.gd")
const F=preload("res://scripts/finance.gd")
const A=preload("res://scripts/career_archive.gd")
const W=preload("res://scripts/awards.gd")
const P=preload("res://scripts/production.gd")
var checks=0
var failures=0
func check(ok,msg):
    checks+=1
    if not ok:
        failures+=1
        push_error("FAIL "+msg)
func _initialize():
    var g=G.new()
    var initial=g.s.funds
    g.logit("測試收入","作品分潤",12000)
    g.logit("測試支出","購買道具",-3500)
    var w=F.summary(g.s.finance,1,0)
    check(w.income==12000 and w.expense==3500 and w.net==8500,"income expense net")
    check(g.s.funds==initial+8500 and w.rows.size()==2,"cash and breakdown")
    check(F.summary(g.s.finance,8,0,-1).income==12000,"previous week")
    check(F.summary(g.s.finance,31,1,-1).expense==3500,"previous month")
    check(F.summary(g.s.finance,361,2,-1).income==12000,"previous year")
    check(F.summary(g.s.finance,31,1).first==31 and F.summary(g.s.finance,361,2).first==361,"period boundaries")
    var oldname=g.person("S01").name
    check(g.perform("S01",0).ok,"complete work")
    var rows=A.for_person(g,"S01")
    check(rows.size()==1 and rows[0].score>0 and rows[0].metric!="","archive score and metric")
    check(g.rename_artist("S01","林星光","星光糖").ok and g.person("S01").name!=oldname,"rename")
    check(A.for_person(g,"S01").size()==1,"rename preserves archive")
    var fans=g.person("S02").fans
    var fame=g.person("S02").fame[g.person("S02").role]
    check(P.buy(g,"buzz_small").ok and P.use_item(g,"buzz_small","S02").ok,"popularity item")
    check(g.person("S02").fans==fans+250 and g.person("S02").fame[g.person("S02").role]==fame+100,"popularity effects")
    check(P.buy(g,"buzz_small").ok and not P.use_item(g,"buzz_small","S02").ok,"daily item limit")
    check(W.market_label(W.SERIES[7]).begins_with("美國") and W.market_label(W.SERIES[8]).begins_with("美國") and W.market_label(W.SERIES[9])=="美國","US awards")
    var work={"region":"日本","role":1,"group":false,"recording":false,"debut":false}
    check(W.eligible(W.SERIES[8],W.SERIES[8][3][0],work),"international eligibility preserved")
    check(g.restore_data(JSON.stringify(g.s)),"save roundtrip")
    var legacy=g.s.duplicate(true)
    legacy.erase("finance")
    legacy.erase("archive")
    check(g.restore_data(JSON.stringify(legacy)) and g.s.finance.partial and A.for_person(g,"S01").size()==1,"legacy recovery")
    var corrupt=g.s.duplicate(true)
    corrupt.finance.days["1"].income+=1
    check(not g.restore_data(JSON.stringify(corrupt)),"reject invalid financial totals")
    print("REPORTS ARCHIVE TESTS %d / %d passed"%[checks-failures,checks])
    quit(1 if failures else 0)
