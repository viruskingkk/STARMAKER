extends RefCounted
const Planner=preload("res://scripts/day_planner.gd")
const Jobs=preload("res://scripts/career_jobs.gd")
const Rec=preload("res://scripts/recommendations.gd")
const DEFAULTS=[7,9,14,19]
const CLEAR=-3
const HOLD=-2
const REST=-1
const LIMITS=[1,3,7,14,45]
static func fresh():
    return {"days":{},"yesterday":{},"staff":{},"shortcuts":DEFAULTS.duplicate(),"missed":[]}

# A slot is a day-level instruction. Signed contracts remain on the shift clock.
static func job(role,tier):return 8+7*int(role)+int(tier)
static func role(code):return int((int(code)-8)/7)
static func tier(code):return (int(code)-8)%7
static func length(code):return Jobs.DAYS[role(code)][tier(code)] if code>=8 else 1
static func title(g,code):
    if code==CLEAR:return "空檔"
    if code==HOLD:return "保留空檔"
    if code==REST:return "休息"
    return g.SKILLS[code]+"訓練" if code<8 else Jobs.NAMES[role(code)][tier(code)]

static func valid(g,x):
    var q=x.get("week")
    if not q is Dictionary or not g.typed(q,fresh()) or q.days.size()>7 or q.shortcuts.size()!=4 or q.missed.size()>25:return false
    for i in 4:
        if not g.bounded(q.shortcuts[i],0,23) or q.shortcuts.count(q.shortcuts[i])!=1:return false
        q.shortcuts[i]=int(q.shortcuts[i])
    for msg in q.missed:
        if not msg is String or msg.length()>200:return false
    var end={}
    for key in q.days:
        if not key is String or str(int(key))!=key or int(key)<=x.day or int(key)>x.day+7:return false
    for d in range(int(x.day)+1,int(x.day)+8):
        var slots=q.days.get(str(d),{})
        if not slots is Dictionary:return false
        for id in slots:
            if x.people.get(id,{}).get("kind")!=3 or not g.bounded(slots[id],HOLD,35) or end.get(id,0)>d:return false
            slots[id]=int(slots[id])
            end[id]=d+length(slots[id])
    for id in q.yesterday:
        if x.people.get(id,{}).get("kind")!=3 or not g.bounded(q.yesterday[id],REST,35):return false
        q.yesterday[id]=int(q.yesterday[id])
    for id in q.staff:
        var v=q.staff[id]
        if x.people.get(id,{}).get("kind")!=3 or not v is Dictionary or not g.typed(v,{"role":0,"mode":0,"limit":0}):return false
        if not g.bounded(v.get("tier",-1),-1,6):return false
        v["tier"]=int(v.get("tier",-1))
        if v.role not in range(4) or v.mode not in range(3) or v.limit not in LIMITS:return false
    return true

static func forget(g,id):
    var q=g.s.week
    q.staff.erase(id)
    q.yesterday.erase(id)
    for day in q.days.values():day.erase(id)

static func conflict(g,id,lo,hi,ignore=-1):
    for key in g.s.week.days:
        var d=int(key)
        if d==ignore or not g.s.week.days[key].has(id):continue
        var start=(d-1)*3
        if start<hi and start+3*length(g.s.week.days[key][id])>lo:return true
    return false

static func fixed(g,id,day):
    var lo=(day-1)*3
    if g.Showbiz.conflict(g,id,lo,lo+3):return "典禮"
    if g.Press.overlaps(g,id,lo,lo+3):return "發布會"
    for j in g.s.clock.active:
        if (id in j.members or j.partner==id) and j.end>lo:return "工作中"
    for p in g.s.projects:
        for t in p.steps:
            if t.state=="running" and t.end>lo and (t.who==id or id in t.get("members",[])):return "製作中"
    return ""

static func slot(g,id,d):
    return int(g.s.week.days.get(str(d),{}).get(id,CLEAR))

static func blocked(g,id,d,code):
    var a=g.person(id)
    if a.get("kind")!=3 or d<=g.s.day or d>g.s.day+7 or code<CLEAR or code>35:return "日期或人選無效"
    if code==CLEAR:return ""
    if a.has("deal") and d>=a.deal.end:return "已超過合約期限"
    if code>=8:
        if g.s.meta.trainees.has(id):return "練習生尚未出道"
        if g.score(a,role(code))<Jobs.ABILITY[tier(code)] or Jobs.fame(a,role(code))<Jobs.FAME[tier(code)]:return "能力或知名度不足"
        if Rec.options(g,a,role(code),tier(code),g.Archive.for_person(g,id)).is_empty():return "此類作品已完成"
    elif code>=0 and a.stats[code]>=g.Talent.cap(a,code):return "能力已滿"
    var lo=(d-1)*3
    if conflict(g,id,lo,lo+length(code)*3,d):return "與週計畫重疊"
    if g.Showbiz.conflict(g,id,lo,lo+length(code)*3):return "典禮撞期"
    var reason=fixed(g,id,d)
    return reason+"，無法安排" if reason!="" else ""

static func set_slot(g,id,d,code):
    var why=blocked(g,id,d,code)
    if why!="":return g.fail(why)
    var days=g.s.week.days
    var key=str(d)
    if not days.has(key):days[key]={}
    if code==CLEAR:days[key].erase(id)
    else:days[key][id]=code
    if days[key].is_empty():days.erase(key)
    return g.good("已更新第 %d 天的排程"%d)

static func remember(g):
    var q=g.s.week
    q.yesterday={}
    q.missed=[]
    for t in g.s.clock.training:
        if t.group=="":q.yesterday[t.members[0]]=REST if t.get("rest",false) else int(t.skill)
    for j in g.s.clock.active:
        if not j.has("biz") and j.group=="" and j.partner=="" and j.end==g.s.clock.tick and j.end-j.start==3:
            q.yesterday[j.members[0]]=job(j.role,j.tier)

static func draft(g,id):
    return g.s.projects.any(func(p):return p.status=="draft" and (p.owner==id or id in p.get("members",[])))

static func repeatable(g):
    var rows=[]
    for a in g.own():
        var code=int(g.s.week.yesterday.get(a.id,CLEAR))
        if code==CLEAR or not Planner.available(g,a) or draft(g,a.id) or g.s.delegations.has(a.id):continue
        if code>=8:
            if Rec.ranked(g,a,0,role(code),1,tier(code)).is_empty():continue
        elif code>=0 and (g.reason(a,"train")!="" or a.stats[code]>=g.Talent.cap(a,code)):continue
        rows.append({"id":a.id,"skill":code})
    return rows

static func perform(g,id,code):
    if code==HOLD:return g.good("保留空檔")
    if code==REST:return g.rest(id)
    if code<8:return g.train(id,code)
    var a=g.person(id)
    var why=Planner.job_block(g,a,role(code),tier(code))
    if why!="":return g.fail(why)
    var list=Rec.ranked(g,a,0,role(code),45,tier(code))
    if list.is_empty():return g.fail("沒有可簽的作品")
    return g.book(id,role(code),tier(code),"",list[0].index)

static func assist(g,id):
    var a=g.person(id)
    var v=g.s.week.staff[id]
    if not Planner.available(g,a) or draft(g,id) or g.s.delegations.has(id) or g.s.meta.trainees.has(id):return g.fail("已保留原安排")
    if a.fatigue>=65:return g.rest(id)
    var list=Rec.ranked(g,a,v.mode,v.role,v.limit,v.get("tier",-1))
    if list.is_empty():return g.fail("沒有符合條件的通告")
    var best=list[0]
    var r=g.book(id,best.role,best.tier,"",best.index)
    if r.ok:g.logit("助理接案",g.label(a)+" · "+best.name,0)
    return r

static func morning(g):
    var q=g.s.week
    var key=str(int(g.s.day))
    var today=q.days.get(key,{})
    q.days.erase(key)
    for id in today:
        var r=perform(g,id,today[id])
        if not r.ok:
            var msg=g.label(g.person(id))+" · "+title(g,today[id])+"未執行 · "+r.msg
            q.missed.append(msg)
            g.logit("預排提醒",msg,0)
    g.Delegation.run(g,today)
    for id in q.staff:
        if not today.has(id):assist(g,id)

static func important(g):
    if not g.s.meta.pending.is_empty():return "隨機事件"
    if g.Seasons.next_report(g)>=0:return "四年結算"
    if not g.preview_queue.is_empty():return "作品完成"
    if not g.Projects.next_notice(g).is_empty():return "製作階段完成"
    if not g.Showbiz.next_notice(g).is_empty():return "典禮通知"
    if not g.Business.next_notice(g).is_empty():return "周邊售完"
    if g.s.press.any(func(o):return o.status=="open" and not o.get("prompted",false)):return "發布會邀請"
    return ""

# Advance one shift at a time. No queued target is left behind for an event choice to resume.
static func run_until(g,days):
    var start=int(g.s.clock.tick)
    var until=(start/3+clampi(int(days),1,30))*3
    var why=important(g)
    for o in g.s.showbiz.offers:
        if o.status=="open" and g.Showbiz.event_day(o)==g.s.day:return g.fail("今天有未決定的典禮邀約，請先處理或手動進入下一天")
    for o in g.s.press:
        if o.status=="open" and int(o.day)+30==g.s.day:return g.fail("今天有發布會邀請到期，請先處理或手動進入下一天")
    for a in g.own():
        if a.has("deal") and int(a.deal.end)==int(g.s.day)+1:return g.fail("合約明天到期，請先續約或手動進入下一天")
    g.s.clock.advance_target=0
    while why=="" and g.s.clock.tick<until:
        var n=g.s.clock.active.size()
        var press=g.s.press.any(func(o):return o.status=="booked" and o.end<=g.s.clock.tick+1)
        var due=g.s.clock.active.any(func(j):return j.end<=g.s.clock.tick+1)
        var r=g.advance_shift()
        if not r.ok:return r
        why=important(g)
        if why!="":break
        if press:why="發布會完成"
        if due or n>g.s.clock.active.size():why="工作完成"
        if g.s.clock.tick%3!=0:continue
        if not g.s.week.missed.is_empty():why="預排未執行"
        if g.s.funds<0:why="公司資金不足"
        for a in g.own():
            if a.has("deal") and a.deal.end-g.s.day==1:why="藝人合約明天到期"
        for o in g.s.showbiz.offers:
            if o.status in ["open","booked"] and g.Showbiz.event_day(o)==g.s.day:why="典禮日"
        for o in g.s.press:
            if o.status=="open" and int(o.day)+29==g.s.day:why="發布會邀請將到期"
    return g.good("第 %d 天 · "%g.s.day+("抵達目標日" if why=="" else why+"，已暫停"))

static func fees(rows):
    return rows.filter(func(row):return row.skill in range(8)).size()*6000

static func repeat_today(g,preview,skip):
    if preview!=repeatable(g):return g.fail("排程已變動，請重新確認")
    var rows=preview.filter(func(row):return not row.id in skip)
    if rows.is_empty():return g.fail("至少選擇一人")
    var cost=fees(rows)
    if cost>0 and cost>g.s.funds:return g.fail("訓練預算不足")
    # Booking checks current funds and pays the artist a signing advance.
    rows.sort_custom(func(a,b):return a.skill>b.skill)
    for row in rows:
        var r=perform(g,row.id,row.skill)
        if not r.ok:return r
    return g.good("已沿用 %d 位藝人的昨日安排"%rows.size())
