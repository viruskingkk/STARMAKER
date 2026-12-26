extends RefCounted
# Read the same reservations as the schedule. Never hold a second calendar.
static func available(g,a):
    return g.reason(a,"rest")=="" and not g.Showbiz.conflict(g,a.id,int(g.s.clock.tick),int(g.s.clock.tick)+3-int(g.s.clock.tick)%3)

static func suggested_skill(g,a):
    for skill in g.CORE[int(a.role)]:
        if a.stats[skill]<g.Talent.cap(a,skill):return skill
    return -1

static func active_project(g,id):
    for p in g.s.projects:
        if p.status!="draft":continue
        for t in p.steps:
            if t.state=="running" and (t.who==id or id in t.get("members",[])):return p
    return {}

static func batch(g):
    var plan=[]
    for a in g.own():
        if not available(g,a) or g.s.delegations.has(a.id):continue
        if g.s.projects.any(func(p):return p.status=="draft" and (p.owner==a.id or a.id in p.get("members",[]))):continue
        var skill=-1 if a.fatigue>=65 else suggested_skill(g,a)
        if skill<0 and a.fatigue==0:continue
        plan.append({"id":a.id,"skill":skill})
    return plan

static func cost(plan):
    return 6000*plan.filter(func(row):return row.skill>=0).size()

static func apply(g,preview,skip=[]):
    if preview.is_empty() or preview!=batch(g):return g.fail("排程已變動，請重新確認")
    preview=preview.filter(func(row):return row.id not in skip)
    if preview.is_empty():return g.fail("至少選擇一人")
    if cost(preview)>0 and g.s.funds<cost(preview):return g.fail("訓練預算不足")
    for row in preview:
        var r=g.rest(row.id) if row.skill<0 else g.train(row.id,row.skill)
        if not r.ok:return r
    return g.good("已安排 %d 人，訓練費 $%d"%[preview.size(),cost(preview)])

static func job_block(g,a,role,tier):
    var why=g.work_reason(a,role,tier)
    if why!="":return why
    var tick=int(g.s.clock.tick)
    if g.Showbiz.conflict(g,a.id,tick,tick+g.Schedule.duration(role,tier)):return "典禮撞期"
    if g.Week.conflict(g,a.id,tick,tick+g.Schedule.duration(role,tier)):return "與週計畫重疊"
    if g.s.funds<g.Jobs.signing(tier):return "資金不足"
    return ""

static func priorities(g):
    var rows=[]
    var invitations=g.s.showbiz.offers.filter(func(o):return o.status=="open")
    if not invitations.is_empty():
        var due=invitations.map(func(o):return g.Showbiz.event_day(o)).min()
        rows.append(["典禮邀約  ·  %d 份"%invitations.size(),"最近場次在第 %d 天"%due,"invite",0])
    for p in g.s.projects:
        if p.status=="draft" and g.Projects.complete(p):
            rows.append(["《"+p.title+"》","製作完成，等待發表","publish",p.id])
    for p in g.s.projects:
        if p.status!="draft":continue
        var i=g.Projects.next_ready(p)
        if i>=0:rows.append(["《"+p.title+"》","可安排"+g.Projects.project_stages(p)[i][0],"stage",p.id])
    var press=g.s.press.filter(func(o):return o.status=="open")
    if not press.is_empty():
        var first=press[-1]
        rows.append(["發布會  ·  %d 份待決定"%press.size(),first.title+" · 第 %d 天到期"%(int(first.day)+30),"press",g.s.press.find(first)])
    return rows
