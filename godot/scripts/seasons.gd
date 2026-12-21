extends RefCounted
# The simulation calendar uses 360 days per year.
const YEAR=360
const CYCLE=YEAR*4
const KEEP_REPORTS=24
const ROLES=["音樂","電影","電視劇","主持"]
const FUTURES=[
    ["籌備個人專輯與巡演","嘗試跨國音樂合作","擔任團體製作核心"],
    ["挑戰長片主角與影展","接演跨國電影","磨練不同類型的角色"],
    ["挑戰長篇影集主角","拓展串流劇集合作","嘗試多層次角色"],
    ["開拓大型典禮主持","推出自家訪談節目","挑戰跨界現場主持"]
]
const STORIES=[
    ["獲獎的旋律成了舞台上的新經典。","一首首作品讓更多聽眾記住了聲音。","在錄音室與舞台之間，逐漸找到自己的聲音。"],
    ["銀幕上的表演贏得了業界肯定。","不同的電影角色累積了銀幕口碑。","每一次鏡頭前的嘗試，都為下一個角色做準備。"],
    ["劇集中的角色獲得了獎項肯定。","一段段影集故事讓觀眾逐漸熟悉這張面孔。","在不同劇組中磨練對角色的理解。"],
    ["典禮與節目舞台上的表現獲得肯定。","一次次節目主持建立了與觀眾的默契。","在訪談與彩排中練習掌握現場節奏。"]
]
const THEMES=[
    ["音樂","影像","影集","節目"],["舞台","電影","戲劇","主持"],["聲音","銀幕","長劇","現場"]
]
static func cycle(start):
    return {"start":start,"people":{},"wins":0}
static func fresh():
    return {"year":1,"baseline":{},"claims":[],"roles":[0,0,0,0],"wins":0,"cycle":cycle(1),"reports":[],"partial":false}
static func year_at(day):return int((int(day)-1)/YEAR)+1
static func cycle_start(day):return int((int(day)-1)/CYCLE)*CYCLE+1
static func snapshot(x,z):
    var m=x.meta.metrics.duplicate()
    m["fans"]=0
    for a in x.people.values():
        if a.kind==3:m.fans+=int(a.fans)
    for i in 4:m["role"+str(i)]=int(z.roles[i])
    m["wins"]=int(z.wins)
    return m
static func entry(z,id):
    if not z.cycle.people.has(id):
        z.cycle.people[id]={"roles":[0,0,0,0],"works":0,"score":0,"best_score":-1,"best":"","fans":0,"pay":0,"wins":0}
    return z.cycle.people[id]
static func track_member(g,id):
    if g.s.has("seasons"):entry(g.s.seasons,id)
static func add_work(z,id,row):
    var r=int(row.role)
    if r<0 or r>3:return
    var e=entry(z,id)
    e.roles[r]+=1
    e.works+=1
    e.score+=int(row.score)
    e.fans+=int(row.get("fans",0))
    e.pay+=int(row.get("pay",0))
    if int(row.score)>int(e.best_score):
        e.best_score=int(row.score)
        e.best=str(row.title)
static func record_work(g,id,row):
    if not g.s.has("seasons") or g.person(id).get("kind",-1)!=3:return
    var r=int(row.role)
    if r<0 or r>3:return
    g.s.seasons.roles[r]+=1
    add_work(g.s.seasons,id,row)
static func record_award(g,members):
    if not g.s.has("seasons"):return
    var counted=false
    for id in members:
        if g.person(id).get("kind",-1)!=3:continue
        entry(g.s.seasons,id).wins+=1
        counted=true
    if counted:g.s.seasons.wins+=1;g.s.seasons.cycle.wins+=1
static func recover(x):
    var z=fresh()
    var day=int(x.day)
    z.year=year_at(day)
    z.cycle=cycle(cycle_start(day))
    z.partial=day>1
    # Older saves only retain a limited work and award archive.
    var archive=x.get("archive",[])
    if not archive is Array:archive=[]
    for row in archive:
        if not row is Dictionary or row.get("external",false) or row.get("prior",false):continue
        if not row.has("day") or not row.has("score") or not row.has("title"):continue
        var id=str(row.get("person",""))
        var role=int(row.get("role",-1))
        if not x.people.has(id) or role<0 or role>3:continue
        z.roles[role]+=1
        if int(row.day)>=z.cycle.start:add_work(z,id,row)
    var awards=x.get("awards",{})
    var honors=awards.get("honors",[]) if awards is Dictionary else []
    if not honors is Array:honors=[]
    for h in honors:
        if not h is Dictionary or not h.get("winner") is Dictionary or not (h.get("due") is int or h.get("due") is float):continue
        if not h.get("ours",false):continue
        z.wins+=1
        if int(h.due)+5<z.cycle.start:continue
        z.cycle.wins+=1
        for id in h.winner.get("members",[]):
            if x.people.has(id):entry(z,id).wins+=1
    if z.year>1:z.baseline=snapshot(x,z)
    return z
static func annual_tasks(g):
    var z=g.s.seasons
    if int(z.year)==1:
        return g.Production.TASKS.filter(func(t):return not g.s.meta.claims.has(t[0]))
    var y=int(z.year)
    var theme=THEMES[(y-2)%THEMES.size()]
    var scale=mini(4,1+int((y-2)/4))
    var defs=[
        [theme[0]+"企劃","完成歌手作品。","role0",2*scale],
        [theme[1]+"企劃","完成電影演出。","role1",2*scale],
        [theme[2]+"企劃","完成電視劇演出。","role2",2*scale],
        [theme[3]+"企劃","完成主持作品。","role3",2*scale],
        ["人才培育","完成能力訓練。","trained",5*scale],
        ["跨界交流","完成跨公司共演。","joint",scale],
        ["團隊舞台","完成團體演出。","group_shows",scale],
        ["品牌擴散","啟動宣傳或公益活動。","campaigns",2*scale],
        ["人氣成長","增加旗下藝人粉絲。","fans",5000*scale],
        ["年度作品","完成各類通告與製作。","jobs",5*scale]
    ]
    var out=[]
    for i in defs.size():
        var id="y%d_%d"%[y,i]
        if z.claims.has(id):continue
        var d=defs[i]
        out.append([id,"第 %d 年・"%y+d[0],d[1],d[2],d[3],35000+10000*scale,2+scale,0])
    return out
static func progress(g,t):
    if int(g.s.seasons.year)==1:return g.Production.metric(g,t[3])
    var z=g.s.seasons
    if t[3]=="days":return int(g.s.day)-(int(z.year)-1)*YEAR-1
    var current=int(snapshot(g.s,z).get(t[3],0))
    return maxi(0,current-int(z.baseline.get(t[3],0)))
static func state(g,t):
    if int(g.s.seasons.year)==1:return g.Production.task_state(g,t)
    return "ready" if progress(g,t)>=int(t[4]) else "progress"
static func claim(g,id):
    var z=g.s.seasons
    if int(z.year)==1:return g.Production.claim(g,id)
    for t in annual_tasks(g):
        if t[0]!=id:continue
        if state(g,t)!="ready":return g.fail("任務尚未完成")
        z.claims.append(id)
        g.s.rep+=int(t[6])
        g.logit("年度任務獎勵",t[1],int(t[5]))
        return g.good("已領取 "+t[1])
    return g.fail("任務已領取或已過期")
static func collect(g):
    var count=0
    # Claiming a tutorial task can unlock another task immediately.
    for pass_index in 20:
        var changed=false
        for t in annual_tasks(g):
            if state(g,t)!="ready":continue
            if claim(g,t[0]).ok:
                count+=1
                changed=true
        if not changed:break
    return count
static func make_report(g,end):
    var z=g.s.seasons
    var start=int(z.cycle.start)
    var income=0
    var expense=0
    for key in g.s.finance.days:
        if int(key)<start or int(key)>end:continue
        income+=int(g.s.finance.days[key].income)
        expense+=int(g.s.finance.days[key].expense)
    var ids=z.cycle.people.keys()
    for a in g.own():
        if not ids.has(a.id):ids.append(a.id)
    var people=[]
    for id in ids:
        var a=g.person(id)
        if a.is_empty():continue
        var e=z.cycle.people.get(id,{"roles":[0,0,0,0],"works":0,"score":0,"best_score":-1,"best":"","fans":0,"pay":0,"wins":0})
        var role=int(e.roles.find(e.roles.max())) if int(e.works)>0 else int(a.role)
        var achievement=""
        if int(e.wins)>0:achievement="本期獲得 %d 座獎項。"%int(e.wins)+STORIES[role][0]
        elif int(e.works)>0:achievement="本期完成 %d 件作品。"%int(e.works)+STORIES[role][1 if int(e.works)>=3 else 2]
        else:achievement="本期持續培訓與探索舞台，尚未留下作品紀錄。"
        var future="下一階段可"+FUTURES[role][1 if int(e.wins)>0 else (0 if int(e.works)>=3 else 2)]+"。"
        people.append({"id":str(id),"name":g.label(a),"role":role,"roles":e.roles.duplicate(),"average":roundi(float(e.score)/maxi(1,int(e.works))),"works":int(e.works),"wins":int(e.wins),"fans":int(e.fans),"pay":int(e.pay),"best":str(e.best),"achievement":achievement,"future":future})
    people.sort_custom(func(a,b):
        if a.wins!=b.wins:return a.wins>b.wins
        if a.works!=b.works:return a.works>b.works
        return a.name<b.name)
    var net=income-expense
    var mood="公司仍在投入期，下一階段可控制預算並提高作品回收。"
    if net>=0:
        mood="營收支撐了下一輪製作，團隊可規劃更大型的企劃。"
        if int(g.s.rep)>=60:mood="公司已累積穩定聲望，下一階段可拓展跨國合作與大型舞台。"
    var story="四年來，旗下藝人累積 %d 人次作品與 %d 座獎項。%s"%[int(people.reduce(func(n,p):return n+int(p.works),0)),int(z.cycle.wins),mood]
    if not people.is_empty() and int(people[0].works)>0:
        story+=" %s 的成績也為這段旅程留下了鮮明的一頁。"%str(people[0].name)
    return {"start":start,"end":end,"income":income,"expense":expense,"net":net,"rep":int(g.s.rep),"funds":int(g.s.funds),"wins":int(z.cycle.wins),"people":people,"story":story,"seen":false,"partial":bool(z.partial)}
static func rollover(g):
    var z=g.s.seasons
    var y=year_at(g.s.day)
    if y==int(z.year):return
    collect(g)
    if (y-1)%4==0:
        z.reports.append(make_report(g,int(g.s.day)-1))
        while z.reports.size()>KEEP_REPORTS:z.reports.pop_front()
        z.cycle=cycle(int(g.s.day))
        z.partial=false
        for a in g.own():track_member(g,a.id)
    z.year=y
    z.claims=[]
    z.baseline=snapshot(g.s,z)
static func next_report(g):
    for i in g.s.seasons.reports.size():
        if not g.s.seasons.reports[i].seen:return i
    return -1
static func valid(z,g,x):
    if not z is Dictionary or not g.bounded(z.get("year"),1,3000) or int(z.year)!=year_at(x.day):return false
    if not z.get("baseline") is Dictionary or not z.get("claims") is Array or not z.get("roles") is Array or z.roles.size()!=4:return false
    if not z.get("partial") is bool or not g.bounded(z.get("wins"),0,100000000):return false
    for v in z.roles:
        if not g.bounded(v,0,100000000):return false
    for k in z.baseline:
        if not k is String or not g.bounded(z.baseline[k],0,100000000000):return false
    if z.claims.size()>10 or not z.get("cycle") is Dictionary or not z.cycle.get("people") is Dictionary:return false
    if not g.bounded(z.cycle.get("start"),1,int(x.day)) or int(z.cycle.start)!=cycle_start(x.day) or not g.bounded(z.cycle.get("wins"),0,100000000):return false
    for id in z.cycle.people:
        var e=z.cycle.people[id]
        if not x.people.has(id) or not e is Dictionary or not e.get("roles") is Array or e.roles.size()!=4:return false
        for v in e.roles:
            if not g.bounded(v,0,100000000):return false
        for k in ["works","score","fans","pay","wins"]:
            if not g.bounded(e.get(k),0,100000000000):return false
        if not e.get("best") is String or e.best.length()>280 or not g.bounded(e.get("best_score"),-1,100):return false
    if not z.get("reports") is Array or z.reports.size()>KEEP_REPORTS:return false
    for r in z.reports:
        if not r is Dictionary or not g.bounded(r.get("start"),1,int(x.day)) or not g.bounded(r.get("end"),int(r.start),int(x.day)):return false
        if not r.get("people") is Array or r.people.size()>250 or not r.get("story") is String or not r.get("seen") is bool or not r.get("partial") is bool:return false
        for k in ["income","expense","rep","wins"]:
            if not g.bounded(r.get(k),0,100000000000000):return false
        for k in ["net","funds"]:
            if not g.bounded(r.get(k),-100000000000000,100000000000000):return false
        for p in r.people:
            if not p is Dictionary or not x.people.has(p.get("id")) or not g.bounded(p.get("role"),0,3):return false
            for k in ["name","best","achievement","future"]:
                if not p.get(k) is String or p[k].length()>280:return false
            for k in ["works","wins","fans","pay"]:
                if not g.bounded(p.get(k),0,100000000000):return false
            if not p.get("roles") is Array or p.roles.size()!=4 or not g.bounded(p.get("average"),0,100):return false
            for v in p.roles:
                if not g.bounded(v,0,100000000):return false
    return true
