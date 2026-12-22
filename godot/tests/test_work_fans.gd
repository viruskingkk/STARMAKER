extends SceneTree
const G=preload("res://scripts/studio.gd")
const M=preload("res://scripts/music_catalog.gd")
const C=preload("res://scripts/work_categories.gd")
var fails=0
func check(ok,msg):
    if not ok:
        fails+=1
        push_error("FAIL "+msg)
func _initialize():
    var g=G.new()
    check(M.NAMES.size()==32,"32 tracks")
    for i in M.NAMES.size():
        check(M.index_for("《"+M.NAMES[i]+"》")==i and M.stream(i)!=null,"track "+str(i))
    for t in 5:
        var seen={}
        for genre in C.GENRES[t].size():
            for title in C.titles(t,g.Projects.titles(t),genre):seen[title]=true
        check(seen.size()==g.Projects.titles(t).size(),"category coverage "+str(t))
    var initial=g.total_fans()
    g.person("S01").fans+=500
    g.logit("測試","粉絲同步",0)
    check(g.Fans.series(g)[-1].value==initial+500,"live fan total")
    for i in 3:g.advance_shift()
    check(g.Fans.series(g).size()==2,"daily snapshot")
    var r={"day":g.s.day,"role":0,"msg":"《月光把我靜音》","score":80,"pay":123}
    g.Archive.record(g,"S01",r)
    check(g.s.archive[0].tracks==[0],"linked work")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)),"save round trip")
    check(copy.Fans.series(copy).size()==2 and int(copy.s.archive[0].tracks[0])==0,"persistent stats and tracks")
    print("WORK/FANS failures ",fails)
    quit(1 if fails else 0)
