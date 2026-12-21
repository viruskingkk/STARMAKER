extends SceneTree
const G=preload("res://scripts/studio.gd")
const S=preload("res://scripts/seasons.gd")
const Clock=preload("res://scripts/schedule.gd")
const Age=preload("res://scripts/aging.gd")
const Archive=preload("res://scripts/career_archive.gd")
var failed=0
var checks=0
func check(ok,msg):
    checks+=1
    if not ok:
        failed+=1
        push_error("FAIL "+msg)
func jump(g,day):
    g.s.day=day
    g.s.clock=Clock.fresh(day)
    for a in g.s.people.values():a.next_birthday=Age.first_birthday(a.id,day)
func advance_until(g,day):
    for i in 20:
        if g.s.day>=day:break
        if not g.s.meta.pending.is_empty():g.Production.resolve(g,1)
        else:g.advance()
func _initialize():
    var g=G.new()
    g.Seasons.collect(g)
    var before=S.annual_tasks(g).size()
    g.Production.mark(g,"trained")
    var funds=g.s.funds
    check(S.collect(g)>0 and g.s.funds>funds,"automatic rewards")
    check(S.annual_tasks(g).size()<before and S.collect(g)==0,"completed removed once")
    Archive.record(g,"S01",{"role":0,"day":1,"msg":"測試歌曲","score":80,"pay":12000,"fans":300})
    Archive.record(g,"S02",{"role":1,"day":1,"msg":"測試電影","score":75,"pay":9000,"fans":200})
    S.record_award(g,["S01"])
    g.logit("測試收入","收入",12000)
    g.logit("測試支出","支出",-3500)
    jump(g,360)
    g.advance()
    check(g.s.day==361 and g.s.seasons.year==2,"annual rollover")
    check(S.annual_tasks(g).size()==10 and str(S.annual_tasks(g)[0][0]).begins_with("y2_"),"fresh yearly tasks")
    check(S.progress(g,S.annual_tasks(g)[0])==0,"new year starts at zero")
    g.Production.mark(g,"trained",5)
    check(S.collect(g)>0 and not S.annual_tasks(g).any(func(t):return t[0]=="y2_4"),"yearly reward removed")
    jump(g,1440)
    g.advance()
    check(g.s.day==1441 and g.s.seasons.year==5 and S.next_report(g)==0,"four year report")
    var r=g.s.seasons.reports[0]
    check(r.start==1 and r.end==1440 and r.income>=12000 and r.expense>=3500 and r.net==r.income-r.expense,"company finances")
    var artist=r.people.filter(func(p):return p.id=="S01")[0]
    check(artist.works==1 and artist.roles[0]==1 and artist.wins==1 and artist.best=="測試歌曲" and artist.future!="","artist achievements")
    var tick=g.s.clock.tick
    check(not g.advance_shift().ok and g.s.clock.tick==tick,"pause until report acknowledged")
    var copy=G.new()
    check(copy.restore_data(JSON.stringify(g.s)) and S.next_report(copy)==0,"report save round trip")
    g.s.seasons.reports[0].seen=true
    advance_until(g,1442)
    check(g.s.day==1442,"continue after ending")
    jump(g,2880)
    advance_until(g,2881)
    check(g.s.seasons.reports.size()==2 and g.s.seasons.reports[1].start==1441 and g.s.seasons.year==9,"second cycle")
    var legacy=g.s.duplicate(true)
    legacy.erase("seasons")
    check(copy.restore_data(JSON.stringify(legacy)) and copy.s.seasons.partial,"legacy migration")
    check(copy.restore_data(JSON.stringify(copy.s)),"migrated save round trip")
    var broken=g.s.duplicate(true)
    broken.seasons.cycle.people["S01"]={"roles":[]}
    check(not copy.restore_data(JSON.stringify(broken)),"reject invalid season data")
    var poor=G.new()
    poor.s.funds=-1
    var event_index=poor.Production.EVENTS.find_custom(func(e):return e[0]=="公益物資整理")
    poor.s.meta.pending={"index":event_index,"who":"S01","day":1,"shift":0}
    check(poor.Production.event_options(poor,event_index).size()==3,"unaffordable event fallback")
    check(poor.Production.resolve(poor,2).ok and poor.s.meta.pending.is_empty(),"fallback resolves")
    check(copy.restore_data(JSON.stringify(poor.s)),"fallback history persists")
    print("SEASONS ",checks," checks, ",failed," failures")
    quit(1 if failed else 0)
