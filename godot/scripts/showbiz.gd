extends RefCounted
const Awards=preload("res://scripts/awards.gd")
const Jobs=preload("res://scripts/career_jobs.gd")
# All thresholds and event calendars are simulation rules.
const GOALS=[
 ["first","初試啼聲","完成第一件作品","works",1,"初露鋒芒"],
 ["ten","通告達人","旗下累積完成 10 件作品","works",10,"通告達人"],
 ["fifty","製作達人","旗下累積完成 50 件作品","works",50,"金牌製作"],
 ["fans","粉絲來了","旗下藝人累積 10,000 粉絲","fans",10000,"人氣推手"],
 ["star","星光擴散","旗下藝人累積 100,000 粉絲","fans",100000,"造星高手"],
 ["rep","聲望起飛","公司聲望達 100","rep",100,"星途領航"],
 ["nom","入圍就是肯定","旗下藝人獲得入圍","nom",1,"入圍製作人"],
 ["win","獎座到手","旗下藝人獲得一座獎","win",1,"金獎推手"],
 ["wins","獎座收藏家","旗下藝人獲得 5 座獎","win",5,"獎季常客"],
 ["invite","紅毯初登場","完成一次典禮行程","events",1,"紅毯新秀"],
 ["host","麥克風在手","完成一次典禮主持","hosts",1,"星光司儀"],
 ["guest","受邀嘉賓","完成一次非入圍受邀行程","guests",1,"紅毯嘉賓"],
 ["music","音浪製作","完成 5 件歌手作品","role0",5,"音樂推手"],
 ["film","電影製作人","完成 5 件電影作品","role1",5,"影壇伯樂"],
 ["drama","追劇製作人","完成 5 件影集作品","role2",5,"影集推手"],
 ["hostwork","節目製作人","完成 5 件主持作品","role3",5,"節目推手"]
]
static func fresh():
    return {"notices":[],"offers":[],"unlocked":[],"title":"","counts":{"events":0,"hosts":0,"guests":0,"nom":0,"win":0}}
static func event_day(o):return int(o.due)+5
static func start(o):return (event_day(o)-1)*3
static func offer_key(i,d,id,kind):return "%d:%d:%s:%s"%[i,d,id,kind]
static func add_offer(g,i,d,id,kind):
    var key=offer_key(i,d,id,kind)
    for o in g.s.showbiz.offers:
        if o.id==key:return
    g.s.showbiz.offers.append({"id":key,"series":i,"due":d,"person":id,"kind":kind,"status":"open","score":0,"pay":0})
static func tick(g):
    var b=g.s.showbiz
    var day=int(g.s.day)
    # Build offers for each open ceremony. Nominations are deduplicated across categories.
    var seen={}
    for r in g.s.awards.rounds:
        var i=int(r.series)
        var d=int(r.due)
        if day<d+2 or day>d+5:continue
        var key=str(i)+":"+str(d)
        if not seen.has(key):seen[key]=[]
        for n in r.nominees:
            for id in n.members:
                var a=g.person(id)
                if not a.is_empty() and a.kind==3 and not id in seen[key]:
                    seen[key].append(id)
                    add_offer(g,i,d,id,"nominee")
    for key in seen:
        var parts=key.split(":")
        var i=int(parts[0])
        var d=int(parts[1])
        var series=Awards.SERIES[i]
        for a in g.own():
            var id=a.id
            var eligible=series[1]=="*" or a.region==series[1] or a.fans>=25000
            if not eligible:continue
            var nominated=id in seen[key]
            var fame=maxi(int(a.fans),Jobs.fame(a,a.role))
            var chance=clampf((fame-4000)/16000.0,0,0.95)
            var roll=float(absi(hash(offer_key(i,d,id,"invite")))%1000)/1000.0
            if not nominated and fame>=4000 and roll<chance:add_offer(g,i,d,id,"guest")
            if fame>=10000 and (a.role==3 or a.sub==3):
                var hostroll=float(absi(hash(offer_key(i,d,id,"host")))%1000)/1000.0
                if hostroll<clampf((fame-6000)/24000.0,0.12,0.95):add_offer(g,i,d,id,"host")
    for o in b.offers:
        if o.status=="open" and day>event_day(o):o.status="expired"
        if o.status=="booked" and day>event_day(o):
            var a=g.person(o.person)
            if a.is_empty():
                o.status="expired"
                continue
            var score=clampi(g.score(a,3 if o.kind=="host" else a.role)+g.roll(12),0,100)
            var pay=roundi((18000 if o.kind=="host" else 0)*(.5+score/100.0))
            o.status="done"
            o.score=score
            o.pay=pay
            b.counts.events+=1
            if o.kind=="host":b.counts.hosts+=1
            if o.kind=="guest":b.counts.guests+=1
            a.fans+=200+score*5
            a.fame[3 if o.kind=="host" else a.role]+=150+score*3
            a.fatigue=mini(100,a.fatigue+12)
            a.earned+=pay
            g.gain_skill(a,3 if o.kind=="host" else 5,12 if o.kind=="host" else 5)
            g.logit("典禮結算",Awards.SERIES[int(o.series)][0]+" · "+a.name+" · "+kind_name(o.kind),pay)
    b.offers=b.offers.filter(func(o):return o.status=="booked" or event_day(o)>day-60)
    while b.offers.size()>400:
        var ix=-1
        for i in b.offers.size():
            if b.offers[i].status!="booked":ix=i;break
        if ix<0:break
        b.offers.remove_at(ix)
    ceremony_notices(g)
    sync(g)

# Announce ceremonies three days before the show, including events without nominations.
static func ceremony_notices(g):
    var b=g.s.showbiz
    var day=int(g.s.day)
    for i in Awards.SERIES.size():
        var first=int(Awards.SERIES[i][2])
        if day<first+2:continue
        var due=first+int((day-first-2)/Awards.PERIOD)*Awards.PERIOD
        if day>due+4:continue
        if b.notices.any(func(n):return int(n.series)==i and int(n.due)==due):continue
        var nominees=[]
        for r in g.s.awards.rounds:
            if int(r.series)!=i or int(r.due)!=due:continue
            for n in r.nominees:
                if n.members.any(func(id):return g.person(id).get("kind",-1)==3) and not nominees.has(n.artist):
                    nominees.append(n.artist)
        b.notices.append({"series":i,"due":due,"nominees":nominees,"seen":false})
    b.notices=b.notices.filter(func(n):return int(n.due)>day-120)

static func next_notice(g):
    for n in g.s.showbiz.notices:
        if not n.seen:return n
    return {}

static func acknowledge(g,i,due):
    for n in g.s.showbiz.notices:
        if int(n.series)==i and int(n.due)==due:
            n.seen=true
            return

static func kind_name(kind):
    return {"nominee":"入圍出席","guest":"受邀嘉賓","host":"典禮主持"}.get(kind,"典禮")
static func conflict(g,id,from_tick,to_tick):
    for o in g.s.showbiz.offers:
        if o.person==id and o.status=="booked" and from_tick<start(o)+3 and to_tick>start(o):return true
    return false
static func current(g,id):
    var tick=int(g.s.clock.tick)
    for o in g.s.showbiz.offers:
        if o.person==id and o.status=="booked" and tick>=start(o) and tick<start(o)+3:return o
    return {}
static func find(g,id):
    for o in g.s.showbiz.offers:
        if o.id==id:return o
    return {}
static func accept(g,id):
    var o=find(g,id)
    if o.is_empty() or o.status!="open":return g.fail("此邀約已失效")
    var a=g.person(o.person)
    if a.is_empty() or a.kind!=3:return g.fail("藝人已不在旗下")
    var lo=maxi(int(g.s.clock.tick),start(o))
    var hi=start(o)+3
    if lo>=hi:return g.fail("典禮已結束")
    if g.Week.conflict(g,o.person,lo,hi):return g.fail("與週計畫重疊")
    if g.Press.overlaps(g,o.person,lo,hi):return g.fail("典禮與發布會檔期衝突")
    if conflict(g,o.person,lo,hi):return g.fail("同時段已有典禮")
    for j in g.s.clock.active:
        if (o.person in j.members or o.person==j.partner) and lo<int(j.end) and hi>int(j.start):return g.fail("典禮與工作檔期衝突")
    for t in g.s.clock.training:
        if o.person in t.members and lo<int(t.end) and hi>int(t.start):return g.fail("典禮與練習檔期衝突")
    for p in g.s.projects:
        for t in p.steps:
            if t.state=="running" and (t.who==o.person or o.person in t.get("members",[])) and lo<int(t.end) and hi>int(t.get("start",0)):return g.fail("典禮與製作檔期衝突")
    # Only one engagement per person per ceremony.
    for other in g.s.showbiz.offers:
        if other.person==o.person and other.series==o.series and other.due==o.due and other.status in ["booked","done"]:return g.fail("已安排此典禮")
    o.status="booked"
    g.logit("典禮簽約",Awards.SERIES[int(o.series)][0]+" · "+kind_name(o.kind),0)
    return g.good("已預留典禮檔期")
static func metric(g,key):
    var b=g.s.showbiz
    if key=="rep":return int(g.s.rep)
    if key=="fans":return int(g.total_fans())
    if b.counts.has(key):return int(b.counts[key])
    var total=0
    for a in g.own():
        if key=="works":total+=a.credits.reduce(func(x,y):return x+int(y),0)
        elif key.begins_with("role"):total+=int(a.credits[int(key.substr(4))])
    return total
static func sync(g):
    var b=g.s.showbiz
    # Permanent unlocks survive artist transfers and rolling award history.
    var noms=0
    for r in g.s.awards.rounds:
        for n in r.nominees:
            for id in n.members:
                if g.person(id).get("kind",-1)==3:noms+=1
    b.counts.nom=maxi(int(b.counts.nom),noms)
    var wins=0
    for h in g.s.awards.honors:
        if h.ours:wins+=1
    b.counts.win=maxi(int(b.counts.win),wins)
    for goal in GOALS:
        if metric(g,goal[3])>=int(goal[4]) and not goal[0] in b.unlocked:b.unlocked.append(goal[0])
static func set_title(g,id):
    for goal in GOALS:
        if goal[0]==id and id in g.s.showbiz.unlocked:
            g.s.showbiz.title=id
            return g.good("已裝備稱號 · "+goal[5])
    if id=="":g.s.showbiz.title="";return g.good("已取消稱號")
    return g.fail("尚未解鎖稱號")
static func title_name(g):
    for goal in GOALS:
        if goal[0]==g.s.showbiz.title:return goal[5]
    return ""
static func valid(b,g,x):
    if not b is Dictionary or not b.get("offers") is Array or b.offers.size()>400 or not b.get("unlocked") is Array or not b.get("title") is String or not b.get("counts") is Dictionary:return false
    if not b.get("notices") is Array or b.notices.size()>40:return false
    for n in b.notices:
        if not n is Dictionary or not g.bounded(n.get("series"),0,Awards.SERIES.size()-1) or not g.bounded(n.get("due"),1,int(x.day)):return false
        if not n.get("seen") is bool or not n.get("nominees") is Array or n.nominees.size()>100:return false
        for name in n.nominees:
            if not name is String or name.length()>50:return false
    var ids=GOALS.map(func(v):return v[0])
    for id in b.unlocked:
        if not id in ids:return false
    if b.title!="" and not b.title in b.unlocked:return false
    for k in ["events","hosts","guests","nom","win"]:
        if not g.bounded(b.counts.get(k),0,100000000):return false
    for o in b.offers:
        if not o is Dictionary or not o.get("id") is String or not x.people.has(o.get("person")):return false
        if not g.bounded(o.get("series"),0,Awards.SERIES.size()-1) or not g.bounded(o.get("due"),1,int(x.day)+60):return false
        if not o.get("kind") in ["nominee","guest","host"] or not o.get("status") in ["open","booked","done","expired"]:return false
        if not g.bounded(o.get("score"),0,100) or not g.bounded(o.get("pay"),0,1000000):return false
        o.series=int(o.series)
        o.due=int(o.due)
    return true
