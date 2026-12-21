extends RefCounted
const T=preload("res://scripts/talent.gd")
const RANKS=["R","S","SR","SSR"]
const HIRE=[0,35000,120000,300000]
const PLACES=["校園","街頭表演","社群平台","藝術學院","地方演藝圈","全國搜尋","國際選秀"]
const DAYS=[[1,3],[1,2],[1,3],[3,5],[3,7],[5,10],[7,14]]
const COST=[6000,8000,12000,18000,22000,40000,85000]
const ROLES=[[-1],[0],[0,3],[-1],[1,2,3],[-1],[-1]]
const MAX_STAGE=[2,3,4,4]
const AUDITION_COST=12000
const STAGES=["未發現","初步發現","星探觀察","安排試鏡","深度評估","正式簽約"]

static func fresh():
    return {"agents":[{"rank":0,"role":-1}],"known":{},"deadlines":{},"jobs":[],"history":[],"shortlist":{}}

static func stage(g,id):
    var a=g.person(id)
    if not a.is_empty() and a.kind==3:return 5
    return int(g.s.scouting.known.get(id,0))

static func hire(g,rank,role):
    if rank<0 or rank>3 or role< -1 or role>3:return g.fail("星探設定無效")
    if g.s.scouting.agents.size()>=4:return g.fail("最多聘用 4 位星探")
    if g.s.funds<HIRE[rank]:return g.fail("資金不足")
    g.s.scouting.agents.append({"rank":rank,"role":role})
    g.logit("聘請星探",RANKS[rank]+" 星探",-HIRE[rank])
    return g.good("星探已到任")

static func agent_busy(g,ix):
    return g.s.scouting.jobs.any(func(j):return j.agent==ix)

static func available(g,ix):
    return ix>=0 and ix<g.s.scouting.agents.size() and not agent_busy(g,ix)

static func search(g,ix,place,role=-1):
    if not available(g,ix) or place<0 or place>=7 or role< -1 or role>3:return g.fail("星探忙碌或搜尋設定無效")
    if role>=0 and -1 not in ROLES[place] and role not in ROLES[place]:return g.fail("此地點不支援該職涯")
    var candidates=find_candidates(g,place,role)
    if candidates.is_empty():return g.fail("此條件已無未發現藝人")
    if g.s.funds<COST[place]:return g.fail("搜尋費用不足")
    var agent=g.s.scouting.agents[ix]
    var n=g.roll(DAYS[place][1]-DAYS[place][0]+1)+DAYS[place][0]
    g.s.scouting.jobs.append({"type":"search","agent":ix,"place":place,"role":role,"end":g.s.day+n,"start":g.s.day})
    g.logit("星探搜尋",PLACES[place]+" · "+str(n)+" 天",-COST[place])
    return g.good("已派遣星探")

static func find_candidates(g,place,role):
    var out=[]
    for a in g.s.people.values():
        if a.kind==3 or stage(g,a.id)>0:continue
        if role>=0 and a.role!=role:continue
        if -1 not in ROLES[place] and a.role not in ROLES[place]:continue
        if place<=3 and a.kind!=0:continue
        if place==4 and a.kind==0:continue
        if place==6 and a.region=="台灣":continue
        out.append(a.id)
    return out

# A saved candidate remains visible while the market and competing agencies keep moving.
static func shortlist(g,id,save=true):
    if not save:
        if not g.s.scouting.shortlist.has(id):return g.fail("此人不在人才庫")
        g.s.scouting.shortlist.erase(id)
        return g.good("已移出人才庫")
    var a=g.person(id)
    if a.is_empty() or a.kind==3 or stage(g,id)==0:return g.fail("請選擇已發現的非旗下藝人")
    if save:
        g.s.scouting.shortlist[id]=g.s.day
        return g.good("已存入人才庫，可繼續尋找")
    g.s.scouting.shortlist.erase(id)
    return g.good("已移出人才庫")

static func forget(g,id):
    g.s.scouting.shortlist.erase(id)

static func audition_busy(g,id):
    return g.s.scouting.jobs.any(func(j):return j.get("who","")==id)

static func audition_agent(g):
    for i in g.s.scouting.agents.size():
        if int(g.s.scouting.agents[i].rank)>=1 and available(g,i):return i
    return -1

# agent -1 hires an external audition team. An S or higher scout can audition for free.
static func audition(g,id,agent=-1):
    var a=g.person(id)
    var level=stage(g,id)
    if a.is_empty() or a.kind==3 or level<1 or level>=3:return g.fail("此藝人目前無需或無法試鏡")
    if audition_busy(g,id):return g.fail("此藝人已有評估排程")
    if agent>=0 and (not available(g,agent) or int(g.s.scouting.agents[agent].rank)<1):
        return g.fail("需要空閒的 S 級以上星探")
    if agent<0 and g.s.scouting.jobs.filter(func(j):return int(j.agent)<0).size()>=4:return g.fail("外聘試鏡同時最多 4 案")
    var fee=AUDITION_COST if agent<0 else 0
    if g.s.funds<fee:return g.fail("試鏡費用不足")
    g.s.scouting.jobs.append({"type":"audition","agent":agent,"who":id,"end":g.s.day+(2 if agent<0 else 1),"start":g.s.day})
    g.logit("安排試鏡",g.label(a)+(" · 外聘試鏡" if agent<0 else " · 星探試鏡"),-fee)
    return g.good("已安排試鏡")

static func assess(g,ix,id):
    var level=stage(g,id)
    if not available(g,ix) or level<1 or level>=4:return g.fail("無法安排評估")
    var rank=int(g.s.scouting.agents[ix].rank)
    if level+1>MAX_STAGE[rank]:return g.fail("此星探等級不足")
    if g.s.scouting.jobs.any(func(j):return j.get("who","")==id):return g.fail("此藝人已在評估")
    if level==2:return audition(g,id,ix)
    var fee=4000*level
    if g.s.funds<fee:return g.fail("評估費用不足")
    g.s.scouting.jobs.append({"type":"assess","agent":ix,"who":id,"end":g.s.day+(2 if level==3 else 1),"start":g.s.day})
    g.logit("星探評估",g.label(g.person(id))+" · "+STAGES[level+1],-fee)
    return g.good("已安排評估")

static func tick(g):
    var s=g.s.scouting
    var left=[]
    for job in s.jobs:
        if job.end>g.s.day:
            left.append(job)
            continue
        if job.type=="search":
            var agent=s.agents[int(job.agent)]
            var candidates=find_candidates(g,int(job.place),int(job.role))
            # Specialist agents prefer their own field. Higher ranks improve rare-talent detection.
            var found=[]
            for k in mini(1+int(agent.rank),candidates.size()):
                var best=-1
                var best_score=-1.0
                for i in candidates.size():
                    var a=g.person(candidates[i])
                    var top=int(a.grades.max())
                    var weight=g.roll(1000)/1000.0+int(a.role==agent.role)*0.7+maxi(0,top-3)*int(agent.rank)*0.12
                    if int(job.place)==0 and int(a.age)<g.ADULT_AGE:weight+=1.2
                    if weight>best_score:best_score=weight;best=i
                if best<0:break
                var id=candidates.pop_at(best)
                s.known[id]=1
                s.deadlines[id]=g.s.day+7+g.roll(8)
                found.append(g.label(g.person(id)))
            g.logit("星探發現",PLACES[int(job.place)]+" · "+("、".join(found) if not found.is_empty() else "本次無新情報"),0)
        else:
            var a=g.person(job.who)
            if not a.is_empty() and a.kind!=3:
                s.known[job.who]=maxi(3,stage(g,job.who)) if job.type=="audition" else mini(4,stage(g,job.who)+1)
                g.logit("評估完成",g.label(a)+" · "+STAGES[int(s.known[job.who])],0)
    s.jobs=left
    for id in s.deadlines.keys():
        var a=g.person(id)
        if a.is_empty() or a.kind!=0:continue
        if int(s.deadlines[id])<=g.s.day:
            a.kind=2
            a.agency="星瀾娛樂"
            a.expiry=g.s.day+14
            g.logit("競爭簽約",g.label(a)+" 已加入星瀾娛樂",0)

static func quote(g,a,premium):
    return roundi(g.price(a)*(1.0+0.15*clampi(premium,0,2))/100.0)*100

static func accept(g,a,premium):
    if a.kind==2:return true
    var confidence=clampi(55+int(g.s.rep/3)+stage(g,a.id)*5+premium*15,20,100)
    return g.roll(100)<confidence

static func valid(s,g,x):
    if not s is Dictionary or not s.get("agents") is Array or not s.get("known") is Dictionary or not s.get("deadlines") is Dictionary or not s.get("jobs") is Array or not s.get("history") is Array or not s.get("shortlist") is Dictionary:return false
    if s.agents.is_empty() or s.agents.size()>4 or s.jobs.size()>8:return false
    for a in s.agents:
        if not a is Dictionary or not g.bounded(a.get("rank"),0,3) or not g.bounded(a.get("role"),-1,3):return false
        a.rank=int(a.rank);a.role=int(a.role)
    for id in s.known:
        if not x.people.has(id) or not g.bounded(s.known[id],1,4):return false
    for id in s.deadlines:
        if not s.known.has(id) or not g.bounded(s.deadlines[id],1,1000000):return false
    for id in s.shortlist:
        if not s.known.has(id) or not x.people.has(id) or x.people[id].kind==3 or not g.bounded(s.shortlist[id],1,int(x.day)):return false
    var used={}
    var targets={}
    var external=0
    for j in s.jobs:
        if not j is Dictionary or j.get("type") not in ["search","assess","audition"] or not g.bounded(j.get("agent"),-1,s.agents.size()-1) or not g.bounded(j.get("end"),int(x.day)+1,int(x.day)+14):return false
        if int(j.agent)<0:
            if j.type!="audition":return false
            external+=1
        else:
            if used.has(int(j.agent)):return false
            used[int(j.agent)]=true
        if j.type=="search" and (not g.bounded(j.get("place"),0,6) or not g.bounded(j.get("role"),-1,3)):return false
        if j.type in ["assess","audition"]:
            if not s.known.has(j.get("who","")) or targets.has(j.who):return false
            targets[j.who]=true
    return external<=4
