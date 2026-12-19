extends SceneTree
const G=preload("res://scripts/studio.gd")
const S=preload("res://scripts/showbiz.gd")
const A=preload("res://scripts/awards.gd")
const C=preload("res://scripts/schedule.gd")
const P=preload("res://scripts/production.gd")
const J=preload("res://scripts/project_catalog.gd")
var count=0
var failed=0
func check(ok,label):
    count+=1
    if not ok:
        failed+=1
        push_error("FAIL "+label)
func step(g,n):
    for i in n:
        if not g.s.meta.pending.is_empty():P.resolve(g,1)
        g.advance_shift()
func _initialize():
    var g=G.new()
    for role in 4:
        for tier in 7:
            var opts=J.options(role,tier)
            check(opts.size()>4 and opts[0].title!=opts[1].title,"catalog choices")
    check(not g.book("S01",0,0,"",999).ok,"bad project rejected")
    check(g.book("S01",0,0,"",0).ok,"lyric project booked")
    check(C.activity(g,"S01").label=="正在作詞中","specific activity")
    step(g,3)
    check(g.s.clock.history[0].result.metric_name=="詞曲評價","writing result")
    check(not g.s.awards.works[0].recording,"writing not recording")
    check(g.restore_data(JSON.stringify(g.s)),"project save")
    var h=G.new()
    h.person("S02").fans=100000
    h.person("S02").region="韓國"
    h.person("S02").sub=3
    h.person("S01").fans=100000
    var n={"key":"our","artist":"語晴","title":"作品","score":100,"members":["S01"]}
    h.s.day=15
    h.s.clock.tick=42
    h.s.awards.rounds=[{"series":0,"category":0,"due":12,"nominees":[n],"winner":""}]
    S.tick(h)
    var nom=S.find(h,S.offer_key(0,12,"S01","nominee"))
    check(not nom.is_empty(),"nominee invitation")
    var guest=S.find(h,S.offer_key(0,12,"S02","guest"))
    # Global fame enables cross-market invitations.
    check(not guest.is_empty(),"non nominee invitation")
    check(not S.find(h,S.offer_key(0,12,"S02","host")).is_empty(),"host invitation")
    check(S.accept(h,nom.id).ok,"book ceremony")
    check(not S.accept(h,nom.id).ok,"no duplicate")
    check(not h.book("S01",0,1).ok,"long work conflicts with ceremony")
    check(h.train("S01",0).ok,"training before ceremony allowed")
    check(h.restore_data(JSON.stringify(h.s)),"booked save")
    step(h,6)
    check(S.current(h,"S01").is_empty()==false,"ceremony active on date")
    check(C.activity(h,"S01").type=="ceremony","ceremony status")
    step(h,3)
    check(S.find(h,nom.id).status=="done" and h.s.showbiz.counts.events==1,"ceremony settlement")
    S.sync(h)
    check("nom" in h.s.showbiz.unlocked and "invite" in h.s.showbiz.unlocked,"achievements")
    check(S.set_title(h,"invite").ok and S.title_name(h)=="紅毯新秀","equip title")
    check(h.restore_data(JSON.stringify(h.s)) and S.title_name(h)=="紅毯新秀","title save")
    check(not S.set_title(h,"missing").ok,"locked title")
    var bad=h.s.duplicate(true)
    bad.showbiz.offers[0].series=99
    check(not h.restore_data(JSON.stringify(bad)),"reject invalid offer")
    print("SHOWBIZ TESTS %d / %d passed"%[count-failed,count])
    quit(1 if failed else 0)
