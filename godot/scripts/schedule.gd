extends RefCounted
# Three shifts per day. Jobs keep their reservations across saves and midnight.
const NAMES=["錄音室","電影片場","影集外景","電視台","星光舞台"]
const SHIFTS=["早場","午場","晚場"]
const VENUES=[0,1,2,3]
# Production commitments measured in half-day-style game shifts, three per day.
const Showbiz=preload("res://scripts/showbiz.gd")
const Catalog=preload("res://scripts/project_catalog.gd")
const Business=preload("res://scripts/business.gd")
const Projects=preload("res://scripts/projects.gd")
const Jobs=preload("res://scripts/career_jobs.gd")
const MAX_DURATION=135
static func duration(role,tier,group=""):
    return 6 if group!="" else Jobs.DAYS[role][tier]*3

static func phase(j,tick):
    var f=clampf((tick-j.start)/float(j.end-j.start),0,1)
    if f<0.16:return "前期準備"
    if f<0.84:return "正式製作"
    return "收尾交件"
static func fresh(day=1):
    return {"tick":(day-1)*3,"active":[],"training":[],"history":[],"serial":1,"advance_target":0}

static func busy(g,id):
    if g.Press.busy(g,id) or Projects.busy(g,id) or not Showbiz.current(g,id).is_empty():return true
    for j in g.s.clock.active:
        if id in j.members or id==j.partner:return true
    return false

static func training(g,id):
    for t in g.s.clock.get("training",[]):
        if id in t.members:return t
    return {}

static func occupied(g,id):
    return busy(g,id) or not training(g,id).is_empty()

static func remaining(t,tick):
    var shifts=maxi(0,int(t.end)-int(tick))
    if shifts==0:return "即將完成"
    var days=int(shifts/3)
    var hours=(shifts%3)*8
    return (str(days)+" 天 " if days>0 else "")+(str(hours)+" 小時" if hours>0 else "")

static func activity(g,id):
    for o in g.s.press:
        if o.status=="booked" and id in o.members:return {"label":"正在"+g.Press.LABELS[o.kind]+"中","left":remaining(o,g.s.clock.tick),"type":"press"}
    var ceremony=Showbiz.current(g,id)
    if not ceremony.is_empty():return {"label":"正在"+Showbiz.Awards.SERIES[int(ceremony.series)][0]+Showbiz.kind_name(ceremony.kind)+"中","left":remaining({"end":Showbiz.start(ceremony)+3},g.s.clock.tick),"type":"ceremony"}
    var project=Projects.activity(g,id)
    if not project.is_empty():return project
    var t=training(g,id)
    if not t.is_empty():
        if t.get("rest",false):return {"label":"休息中","left":remaining(t,g.s.clock.tick),"type":"rest"}
        var label="團體排練" if t.group!="" else g.SKILLS[int(t.skill)]+"練習"
        return {"label":"正在"+label+"中","left":remaining(t,g.s.clock.tick),"type":"training"}
    for j in g.s.clock.active:
        if id in j.members or id==j.partner:
            var label=["錄歌","電影拍攝","影集拍攝","節目錄影"][int(j.role)]
            if j.has("project"):
                var choice=Catalog.pick(int(j.role),int(j.tier),int(j.project))
                if not choice.is_empty():label=choice.task
            if j.has("biz"):label=Business.KINDS[int(j.biz)]
            elif j.group!="":label="團體演出"
            elif j.venue==4:label="舞台演出"
            return {"label":"正在"+label+"中","left":remaining(j,g.s.clock.tick),"type":"work"}
    return {"label":"可安排","left":"","type":"idle"}

static func reserved(g,id):
    return occupied(g,id)

static func rest(g,id):
    if occupied(g,id) or Showbiz.conflict(g,id,int(g.s.clock.tick),int(g.s.clock.tick)+3-int(g.s.clock.tick)%3):return g.fail("藝人已有排程")
    var tick=int(g.s.clock.tick)
    g.s.clock.training.append({"members":[id],"skill":0,"group":"","rest":true,"start":tick,"end":tick+3-tick%3})
    g.logit("安排休息",g.label(g.person(id))+" 正在休息",0)
    return g.good("已安排休息，今日結束後恢復體力")

static func train(g,members,skill,group="",focus=0):
    for id in members:
        if occupied(g,id) or Showbiz.conflict(g,id,int(g.s.clock.tick),int(g.s.clock.tick)+3-int(g.s.clock.tick)%3):return g.fail("藝人已有排程")
    var fee=12000 if group!="" else 6000
    if g.s.funds<fee:return g.fail("資金不足")
    var tick=int(g.s.clock.tick)
    var t={"members":members.duplicate(),"skill":skill,"group":group,"start":tick,"end":tick+3-tick%3}
    if group!="":t["focus"]=focus
    g.s.clock.training.append(t)
    g.logit("安排練習",group if group!="" else g.label(g.person(members[0]))+" · "+g.SKILLS[skill],-fee)
    return g.good("已安排練習，完成前無法接工作")

static func by_id(g,id):
    for j in g.s.clock.active:
        if j.id==id:return j
    return {}

static func add(g,members,role,tier,partner="",group="",project=-1):
    var length=duration(role,tier,group)
    for id in members:
        if Showbiz.conflict(g,id,int(g.s.clock.tick),int(g.s.clock.tick)+length):return g.fail("工作與已預約典禮衝突")
        if g.Week.conflict(g,id,int(g.s.clock.tick),int(g.s.clock.tick)+length):return g.fail("與週計畫重疊")
        if reserved(g,id):return g.fail("藝人已有工作排程")
    if partner!="" and Showbiz.conflict(g,partner,int(g.s.clock.tick),int(g.s.clock.tick)+length):return g.fail("合作對象典禮檔期衝突")
    if partner!="" and reserved(g,partner):return g.fail("合作對象已有工作排程")
    var fee=0
    if partner!="":
        var guest=g.person(partner)
        fee=guest.price if guest.kind==1 else 26000
        if g.s.funds<fee:return g.fail("合作費不足")
    var signing=Jobs.signing(tier,partner!="") if group=="" else g.Production.group_signing(members.size())
    if g.s.funds<fee+signing:return g.fail("資金不足以支付簽約金與合作費")
    var id=int(g.s.clock.serial)
    g.s.clock.serial+=1
    var venue=4 if group!="" or (role==0 and tier>=2) else role
    var j={"id":id,"members":members.duplicate(),"role":role,"tier":tier,"partner":partner,"group":group,"venue":venue,"start":g.s.clock.tick,"end":g.s.clock.tick+length,"fee":fee,"signing":signing}
    if project>=0:j["project"]=project
    g.s.clock.active.append(j)
    if fee>0:g.logit("合作預付","預留 "+g.label(g.person(partner))+" 合作費",-fee)
    g.logit("通告簽約",NAMES[venue]+" · 預付簽約金",signing)
    g.logit("通告排程",NAMES[venue]+" · "+str(length)+" 時段",0)
    return {"ok":true,"msg":"已排入 "+NAMES[venue],"job":id}

static func book(g,id,role,tier,partner="",project=-1):
    if project!=-1 and Catalog.pick(role,tier,project).is_empty():return g.fail("工作企劃無效")
    var a=g.person(id)
    var guest=g.person(partner) if partner!="" else {}
    if partner!="" and guest.is_empty():return g.fail("找不到合作對象")
    var why=g.work_reason(a,role,tier,guest)
    if why!="":return g.fail(why)
    return add(g,[id],role,tier,partner,"",project)

static func book_group(g,index):
    var why=g.Production.group_reason(g,index,"show")
    if why!="":return g.fail(why)
    var group=g.s.meta.groups[index]
    return add(g,group.members,0,0,"",group.name)

static func step(g):
    if not g.s.meta.pending.is_empty():return g.fail("請先處理隨機事件")
    g.s.clock.tick+=1
    if g.s.clock.tick%3==0:
        g.Week.remember(g)
        g.advance_day()
    var training_left=[]
    var training_done=[]
    for t in g.s.clock.get("training",[]):
        if t.end<=g.s.clock.tick:training_done.append(t)
        else:training_left.append(t)
    g.s.clock.training=training_left
    for t in training_done:
        g.settling=true
        if t.get("rest",false):
            for id in t.members:g.finish_rest(id)
        elif t.group!="":
            for i in g.s.meta.groups.size():
                if g.s.meta.groups[i].name==t.group:g.Production.group_action(g,i,true,{"focus":int(t.get("focus",0))})
        else:g.finish_training(t.members[0],int(t.skill))
        g.settling=false
    var remaining=[]
    var completed=[]
    for j in g.s.clock.active:
        if j.end<=g.s.clock.tick:completed.append(j)
        else:remaining.append(j)
    g.s.clock.active=remaining
    for j in completed:
        g.settling=true
        var r={}
        if j.has("biz"):r=g.Business.finish(g,j)
        elif j.group!="":
            var ix=-1
            for i in g.s.meta.groups.size():
                if g.s.meta.groups[i].name==j.group:ix=i
            if ix>=0:r=g.Production.group_action(g,ix,false,j)
        else:r=g.perform(j.members[0],j.role,j.tier,j.partner,j)
        g.settling=false
        if r.get("ok",false):
            if (j.venue==4 and j.role==0 and not j.has("biz")) or (j.has("biz") and int(j.biz)==4):
                g.Business.concert_merch(g,j,r)
            if not j.has("biz"):
                g.Awards.record(g,j,r)
                g.Press.offer(g,0,str(r.get("msg","通告作品")),j.members)
            g.s.clock.history.push_front({"job":j,"result":r,"day":g.s.day})
        else:
            if j.fee>0:g.logit("合作退款","通告取消，退回預付費",j.fee)
            g.s.clock.history.push_front({"job":j,"result":r,"day":g.s.day})
    Projects.tick(g)
    g.Press.tick(g)
    if g.s.clock.tick%3==0:g.Week.morning(g)
    g.Production.event_shift(g)
    g.Fans.snapshot(g)
    while g.s.clock.history.size()>40:g.s.clock.history.pop_back()
    return g.good("已推進至 "+SHIFTS[g.s.clock.tick%3]+("，工作已結算" if not completed.is_empty() else ""))

static func valid(c,g,x):
    if not c is Dictionary or not c.has("tick") or not c.has("active") or not c.has("history") or not c.has("serial"):return false
    if not g.bounded(c.tick,0,3000000) or int(c.tick/3)+1!=x.day or not g.bounded(c.serial,1,100000000):return false
    if not c.get("training") is Array or c.training.size()>24:return false
    if not c.active is Array or not c.history is Array or c.active.size()>24 or c.history.size()>40:return false
    if not g.bounded(c.get("advance_target",0),0,int(c.tick)+3):return false
    c.tick=int(c.tick)
    c.serial=int(c.serial)
    var used={}
    for j in c.active:
        if not j is Dictionary or not j.has("members") or not j.members is Array or j.members.is_empty() or j.members.size()>10:return false
        if not g.bounded(j.get("id"),1,int(c.serial)-1) or not g.bounded(j.get("role"),0,3) or not g.bounded(j.get("tier"),0,6) or not g.bounded(j.get("venue"),0,4):return false
        if not g.bounded(j.get("start"),0,int(c.tick)) or not g.bounded(j.get("end"),int(c.tick)+1,int(c.tick)+MAX_DURATION):return false
        if not g.bounded(j.get("fee"),0,10000000) or not j.get("partner") is String or not j.get("group") is String:return false
        for k in ["id","role","tier","venue","start","end","fee"]:j[k]=int(j[k])
        for id in j.members:
            if not x.people.has(id) or x.people[id].kind!=3 or used.has(id):return false
            used[id]=true
        if j.partner!="" and (not x.people.has(j.partner) or used.has(j.partner)):return false
        if j.partner!="":used[j.partner]=true
        if j.has("biz") and not g.bounded(j.biz,0,Business.KINDS.size()-1):return false
        if j.has("signing") and not g.bounded(j.signing,0,10000000):return false
    for t in c.training:
        if not t is Dictionary or not t.get("members") is Array or t.members.is_empty() or t.members.size()>10:return false
        if not g.bounded(t.get("skill"),0,7) or not t.get("group") is String:return false
        if not g.bounded(t.get("start"),0,int(c.tick)) or not g.bounded(t.get("end"),int(c.tick)+1,int(c.tick)+3):return false
        for id in t.members:
            if not x.people.has(id) or x.people[id].kind!=3 or used.has(id):return false
            used[id]=true
    for h in c.history:
        if not h is Dictionary or not h.get("job") is Dictionary or not h.get("result") is Dictionary:return false
    return true
