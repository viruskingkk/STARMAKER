extends RefCounted
const Planner=preload("res://scripts/day_planner.gd")
const MODES=["預估收益","能力成長","獎季機會"]

# Estimate the same mid-roll performance as Studio.perform, without consuming game RNG.
static func review(g,a,r):
    var base=g.score(a,r)*0.65+0.2*a.mood-0.22*a.fatigue+0.06*a.stats[6]
    base+=g.s.rooms[[5,3,3,4][r]]*2+3.5+mini(8,g.rank_of(a,r))
    base+=(a.professional-50)*0.10+(a.reputation-50)*0.05
    base+=3 if a.role==r else (2 if a.sub==r else 0)
    return clampi(roundi(base),10,100)

static func prizes(g,a,r,t,choice):
    var craft=""
    var name=choice.task+choice.title
    if r==0:
        if "作詞" in name:craft="lyrics"
        elif "作曲" in name:craft="composition"
    elif r in [1,2] and "配角" in name:craft="film_support" if r==1 else "tv_support"
    var w={"region":a.region,"role":r,"group":false,"recording":r==0 and t<2 and craft=="","debut":a.credits[r]==0,"craft":craft}
    var day=int(g.s.day)+int(g.Jobs.DAYS[r][t])
    var best=999
    var label=""
    var count=0
    for series in g.Awards.SERIES:
        for cat in series[3]:
            if g.Awards.eligible(series,cat,w):
                count+=1
                var wait=posmod(int(series[2])-day,g.Awards.PERIOD)
                if wait<best:
                    best=wait
                    label=series[0]+" · "+cat[0]
    return [count,label,best]

static func growth(g,a,r,t,skill):
    var amount=0
    var scratch=a.duplicate()
    scratch.carry=a.carry.duplicate()
    for k in 8:
        var gain=g.Talent.scaled(scratch,k,8+t*2) if k==skill else 0
        if k in g.CORE[r]:gain+=g.Talent.scaled(scratch,k,14+t*3 if k==g.CORE[r][0] else 8+t*2)
        amount+=mini(gain,maxi(0,100*(g.Talent.cap(a,k)-a.stats[k])-a.skill_xp[k]))
    return amount

static func options(g,a,r,t,past):
    var opts=g.Catalog.options(r,t)
    var rows=[]
    for i in opts.size():
        var name=opts[i].title
        if not past.any(func(w):return str(w.title).contains(name)):rows.append(i)
    return rows

# Pick one distinct commission per tier. Equal options retain catalog order.
static func ranked(g,a,mode,role=-1,max_days=45,tier=-1):
    var rows=[]
    if not Planner.available(g,a) or g.s.meta.trainees.has(a.id):return rows
    var past=g.Archive.for_person(g,a.id)
    for r in 4:
        if role>=0 and role!=r:continue
        var score=review(g,a,r)
        for t in 7:
            if tier>=0 and t!=tier:continue
            var days=g.Jobs.DAYS[r][t]
            if days>max_days or Planner.job_block(g,a,r,t)!="":continue
            var choices=g.Catalog.options(r,t)
            var best={}
            var used=[]
            for i in options(g,a,r,t,past):
                var c=choices[i]
                if c.task in used:continue
                used.append(c.task)
                var money=g.Jobs.signing(t)+g.Jobs.outcome(r,t,score,3.5).royalty
                if r==0 and ("作詞" in c.task or "作曲" in c.task):
                    money=g.Jobs.signing(t)+roundi(g.Jobs.PAY[t]*0.85*pow(score/75.0,1.5))
                var xp=growth(g,a,r,t,c.skill)
                var awards=prizes(g,a,r,t,c)
                if mode==2 and awards[0]==0:continue
                var value=[money,xp,float(score)+awards[0]*3-awards[2]*0.22][mode]
                if best.is_empty() or value>best.value:
                    best={"role":r,"tier":t,"index":i,"name":c.task+c.title,"days":days,"money":money,"xp":xp,"award":awards[1],"score":score,"value":value}
            if not best.is_empty():rows.append(best)
    rows.sort_custom(func(x,y):return x.days<y.days if x.value==y.value else x.value>y.value)
    return rows
