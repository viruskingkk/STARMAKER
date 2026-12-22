extends SceneTree
const G=preload("res://scripts/studio.gd")
const P=preload("res://scripts/projects.gd")
const A=preload("res://scripts/awards.gd")
var failed=0
var checks=0
class Controlled extends "res://scripts/studio.gd":
    func roll(bound):
        if bound==100:return 0
        return super.roll(bound)
func check(ok,msg):
    checks+=1
    if not ok:
        failed+=1
        push_error("FAIL "+msg)
func finish_stage(g,id,i,helper=""):
    for a in g.own():
        a.fatigue=0
        a.used=0
    var result=P.assign(g,id,i,helper)
    check(result.ok,"assign "+str(i))
    if not result.ok:return
    g.s.clock.tick=int(P.find(g,id).steps[i].end)
    P.tick(g)
func _initialize():
    var g=Controlled.new()
    g.person("S01").role=0
    g.person("S02").role=0
    g.person("S01").region="台灣"
    g.person("S02").region="台灣"
    var album=P.create(g,"S01",1,P.EXTRA_TITLES[1][0])
    check(album.ok and not P.publish(g,album.id).ok,"incomplete album blocked")
    finish_stage(g,album.id,0)
    finish_stage(g,album.id,1,"S02")
    finish_stage(g,album.id,2)
    finish_stage(g,album.id,3)
    finish_stage(g,album.id,4,"S02")
    finish_stage(g,album.id,5)
    finish_stage(g,album.id,6)
    check(P.publish(g,album.id).ok,"album released")
    var lyrics=g.s.awards.works.filter(func(w):return w.get("craft","")=="lyrics")
    var music=g.s.awards.works.filter(func(w):return w.get("craft","")=="composition")
    check(lyrics.size()==1 and lyrics[0].members==["S01"],"lyric credit deduplicated")
    check(music.size()==1 and music[0].members==["S02"],"composer credited")
    check(A.eligible(A.SERIES[0],["最佳作詞",-3],lyrics[0]) and not A.eligible(A.SERIES[0],["最佳歌手",0],lyrics[0]),"craft eligibility")
    music[0].score=100
    A.nominate(g,0,1)
    var composer_round=g.s.awards.rounds.filter(func(r):return r.series==0 and r.category==4)[0]
    check(composer_round.nominees.any(func(n):return n.members.has("S02")),"composer nominated")
    g.person("S01").role=1
    g.person("S02").role=1
    g.person("S02").region="台灣"
    var film=P.create(g,"S01",2,P.EXTRA_TITLES[2][0])
    finish_stage(g,film.id,0)
    finish_stage(g,film.id,1)
    check(not P.assign(g,film.id,2).ok,"supporting actor required")
    finish_stage(g,film.id,2,"S02")
    finish_stage(g,film.id,3)
    finish_stage(g,film.id,4)
    check(P.publish(g,film.id).ok,"film released")
    var support=g.s.awards.works.filter(func(w):return w.get("craft","")=="film_support")
    check(support.size()==1 and support[0].members==["S02"],"support credited")
    if not support.is_empty():check(A.eligible(A.SERIES[1],["最佳配角",-5],support[0]),"support award eligibility")
    g.s.clock.tick=0
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)),"credits save roundtrip")
    g.person("S01").role=2
    var old=P.create(g,"S01",3,P.TITLES[3][0])
    check(old.ok,"series created")
    if old.ok:
        var p=P.find(g,old.id)
        p.erase("schema")
        p.steps=p.steps.slice(0,4)
        check(P.project_stages(p).size()==4 and copy.restore_data(JSON.stringify(g.s)),"legacy project compatibility")
    print("WORK CREDITS ",checks-failed," / ",checks)
    quit(1 if failed else 0)
