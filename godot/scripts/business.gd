extends RefCounted
const KINDS=["個人粉絲見面會","團體粉絲見面會","歌手上自家節目","團體上自家節目","團體舞台演出","團體綜藝錄影","團體專訪"]
const GROUP=[1,3,4,5,6]
const PROGRAM=[2,3]
const SHIFTS=[3,6,3,6,6,6,3]
const VENUES=[4,4,3,3,4,3,3]
const COST=[9000,18000,12000,22000,16000,19000,10000]
const GOODS=["應援手燈","角色立牌","紀念寫真冊","限定徽章","演唱會 T 恤","簽名海報"]
const UNIT_COST=[140,45,110,25,180,55]
const PRICES=[250,90,200,60,320,110]
const FOCUS=["歌唱","舞蹈","舞台默契"]
const CHEM=["vocal","dance","team"]
static func fresh():return {"merch":[],"history":[],"serial":1,"notices":[]}
static func chemistry(group):
    if not group.has("chem"):
        group["chem"]={"vocal":int(group.cohesion),"dance":int(group.cohesion),"team":int(group.cohesion)}
    return group.chem
static func improve(group,focus,amount):
    var c=chemistry(group)
    var k=CHEM[clampi(int(focus),0,2)]
    c[k]=mini(100,int(c[k])+amount)
    group.cohesion=mini(100,int(group.cohesion)+maxi(1,int(amount)))
static func group_at(g,index):
    return g.s.meta.groups[index] if index>=0 and index<g.s.meta.groups.size() else {}
static func member_ok(g,id):
    var a=g.person(id)
    return not a.is_empty() and a.kind==3 and not g.s.meta.trainees.has(id)
static func book(g,kind,solo,group_index=-1,host=""):
    if kind<0 or kind>=KINDS.size():return g.fail("活動類型無效")
    if g.s.clock.active.size()>=24:return g.fail("同時進行的工作已達上限")
    var group=group_at(g,group_index) if kind in GROUP else {}
    if kind in GROUP and group.is_empty():return g.fail("請先選擇團體")
    var members=group.members.duplicate() if not group.is_empty() else [solo]
    for id in members:
        if not member_ok(g,id):return g.fail("請選擇已出道的旗下藝人")
    if kind==2 and g.person(solo).role!=0 and g.person(solo).sub!=0:return g.fail("請選擇歌手")
    if kind in PROGRAM:
        if not member_ok(g,host) or members.has(host):return g.fail("請選擇不同的旗下主持人")
        var h=g.person(host)
        if h.role!=3 and h.sub!=3:return g.fail("主持人需具備主持主職或副職")
    else:host=""
    var all=members.duplicate()
    if host!="":all.append(host)
    var tick=int(g.s.clock.tick)
    for id in all:
        var a=g.person(id)
        var why=g.reason(a,"job")
        if why!="":return g.fail(g.label(a)+" · "+why)
        if g.Week.conflict(g,id,tick,tick+SHIFTS[kind]):return g.fail("與週計畫重疊")
        if g.Showbiz.conflict(g,id,tick,tick+SHIFTS[kind]):return g.fail("與典禮檔期衝突")
    if g.s.funds<COST[kind]:return g.fail("活動預算不足")
    var jid=int(g.s.clock.serial)
    g.s.clock.serial+=1
    var j={"id":jid,"members":members,"partner":host,"group":group.get("name",""),"role":0,"tier":0,"venue":VENUES[kind],"start":tick,"end":tick+SHIFTS[kind],"fee":0,"signing":0,"biz":kind}
    if kind==0:j.role=g.person(solo).role
    g.s.clock.active.append(j)
    g.logit("活動預算",KINDS[kind]+" · "+(group.get("name","") if not group.is_empty() else g.label(g.person(solo))),-COST[kind])
    return {"ok":true,"msg":"已安排 "+KINDS[kind],"job":jid}
static func finish(g,j):
    var kind=int(j.biz)
    var ids=j.members.duplicate()
    if j.partner!="":ids.append(j.partner)
    var total=0.0
    for id in ids:
        var a=g.person(id)
        var skill=3 if id==j.partner else (4 if kind in [5,6] else (0 if j.group!="" else int(a.role)))
        total+=a.stats[skill]*0.72+a.mood*0.18-a.fatigue*0.15
    var group={}
    for gr in g.s.meta.groups:
        if gr.name==j.group and j.group!="":group=gr;break
    var cohesion=int(group.get("cohesion",0))
    var review=clampi(roundi(total/ids.size()+cohesion*0.12+g.roll(12)),10,100)
    var reach=0
    for id in j.members:reach+=int(g.person(id).fans)
    var audience=clampi(roundi((40+sqrt(maxf(0,reach))*0.85)*(review/75.0)),10,5000)
    var revenue=roundi(audience*[450,550,120,180,380,200,150][kind])
    var pay=roundi(revenue*0.22)
    g.logit("活動收入",KINDS[kind]+" · "+str(audience)+" 人次",revenue)
    g.logit("藝人分潤",KINDS[kind],-pay)
    var fans=roundi(audience*(0.5+review/100.0))
    for id in ids:
        var a=g.person(id)
        var role=3 if id==j.partner else (0 if j.group!="" else int(a.role))
        var share=int(fans/ids.size())
        a.fans+=share
        a.fame[role]+=share
        a.credits[role]+=1
        a.xp[role]+=12
        a.fatigue=mini(100,a.fatigue+15)
        a.earned+=int(pay/ids.size())
        var row={"ok":true,"id":id,"name":g.label(a),"msg":KINDS[kind]+("《"+j.group+"》" if j.group!="" else ""),"day":g.s.day,"role":role,"guest":j.group,"pay":int(pay/ids.size()),"fans":share,"score":review,"metric_name":"參與人次","metric_value":audience,"metric_unit":"人次"}
        if kind in [0,1]:row["scene"]="fan"
        elif kind==4:row["scene"]="concert"
        a.works.push_front(row)
        if a.works.size()>64:a.works.pop_back()
        g.Archive.record(g,id,row)
    if not group.is_empty():improve(group,2,4)
    g.Production.mark(g,"jobs")
    if not g.s.has("biz"):return g.fail("商務資料不存在")
    g.s.biz.history.push_front({"kind":kind,"day":g.s.day,"audience":audience,"revenue":revenue,"score":review})
    if g.s.biz.history.size()>100:g.s.biz.history.pop_back()
    return {"ok":true,"msg":KINDS[kind]+" 完成","score":review,"gross":revenue,"royalty":pay,"settlement":revenue-pay,"fans":fans,"audience":audience}
static func produce(g,goods,owner,group_index,qty,price):
    if goods<0 or goods>=GOODS.size() or qty not in [100,300,1000] or price<20 or price>2000:return g.fail("商品設定無效")
    var ids=[]
    if group_index>=0:
        var group=group_at(g,group_index)
        if group.is_empty():return g.fail("找不到團體")
        ids=group.members.duplicate()
    else:ids=[owner]
    for id in ids:
        if not member_ok(g,id):return g.fail("請選擇已出道的旗下藝人")
    if g.s.biz.merch.size()>=50:return g.fail("販售商品已達 50 款")
    var cost=UNIT_COST[goods]*qty
    if g.s.funds<cost:return g.fail("製作費不足")
    var id=int(g.s.biz.serial)
    g.s.biz.serial+=1
    g.s.biz.merch.append({"id":id,"goods":goods,"members":ids,"stock":qty,"price":price,"sold":0,"revenue":0,"active":true})
    g.logit("周邊製作",GOODS[goods]+" · "+str(qty)+" 件",-cost)
    return g.good("已上架 "+GOODS[goods])
static func price(g,id,value):
    for m in g.s.biz.merch:
        if m.id==id and value>=20 and value<=2000:
            m.price=value
            return g.good("售價已更新")
    return g.fail("商品或售價無效")
static func stop(g,id):
    for m in g.s.biz.merch:
        if m.id==id:
            m.active=false
            return g.good("已停止販售，剩餘庫存保留")
    return g.fail("找不到商品")
static func remove(g,id):
    for i in g.s.biz.merch.size():
        var m=g.s.biz.merch[i]
        if int(m.id)!=int(id):continue
        g.s.biz.merch.remove_at(i)
        g.s.biz.notices=g.s.biz.notices.filter(func(n):return int(n.id)!=int(id))
        return g.good("已刪除周邊販售紀錄，財務流水保留")
    return g.fail("找不到商品")
static func next_notice(g):
    return g.s.biz.notices[0] if not g.s.biz.notices.is_empty() else {}
static func acknowledge(g):
    if not g.s.biz.notices.is_empty():g.s.biz.notices.pop_front()
static func day(g):
    for m in g.s.biz.merch:
        if not m.active or m.stock<=0:continue
        var fans=0
        for id in m.members:fans+=int(g.person(id).get("fans",0))
        var demand=clampi(roundi((5+sqrt(maxf(0,fans))*0.28)*float(PRICES[m.goods])/maxi(1,int(m.price))),1,200)
        var sold=mini(int(m.stock),maxi(1,int(demand*(0.75+g.roll(51)/100.0))))
        var revenue=sold*int(m.price)
        m.stock-=sold
        m.sold+=sold
        m.revenue+=revenue
        if m.stock==0:
            m.active=false
            g.s.biz.notices.append({"id":int(m.id),"goods":int(m.goods),"day":int(g.s.day),"members":m.members.duplicate(),"sold":int(m.sold)})
        g.logit("周邊銷售",GOODS[m.goods]+" · "+str(sold)+" 件",revenue)
        var royalty=roundi(revenue*0.2)
        g.logit("周邊分潤",GOODS[m.goods],-royalty)
        for id in m.members:g.person(id).earned+=int(royalty/m.members.size())
static func valid(b,g,x):
    if not b is Dictionary or not b.get("merch") is Array or not b.get("history") is Array or not g.bounded(b.get("serial"),1,100000000):return false
    if b.merch.size()>50 or b.history.size()>100:return false
    if not b.get("notices") is Array or b.notices.size()>50:return false
    var notified={}
    for n in b.notices:
        if not n is Dictionary or not g.bounded(n.get("id"),1,int(b.serial)-1) or notified.has(n.id):return false
        if not g.bounded(n.get("goods"),0,GOODS.size()-1) or not g.bounded(n.get("day"),1,int(x.day)) or not g.bounded(n.get("sold"),1,100000000000):return false
        if not n.get("members") is Array or n.members.is_empty() or n.members.size()>10:return false
        for id in n.members:
            if not x.people.has(id):return false
        if not b.merch.any(func(m):return m is Dictionary and int(m.get("id",0))==int(n.id) and int(m.get("stock",-1))==0):return false
        notified[n.id]=true
    for m in b.merch:
        if not m is Dictionary or not g.bounded(m.get("id"),1,int(b.serial)-1) or not g.bounded(m.get("goods"),0,GOODS.size()-1):return false
        if not m.get("members") is Array or m.members.is_empty() or m.members.size()>10:return false
        for k in ["id","goods","stock","sold","revenue","price"]:m[k]=int(m[k]) if g.num(m.get(k)) else m.get(k)
        for id in m.members:
            if not x.people.has(id):return false
        for k in ["stock","sold","revenue"]:
            if not g.bounded(m.get(k),0,100000000000):return false
        if not g.bounded(m.get("price"),20,2000) or not m.get("active") is bool:return false
    for h in b.history:
        if not h is Dictionary or not g.bounded(h.get("kind"),0,KINDS.size()-1) or not g.bounded(h.get("day"),1,int(x.day)):return false
    return true

# Concert merchandise is a separate settlement from the performance fee.
static func concert_merch(g,j,r):
    var audience=int(r.get("audience",r.get("metric_value",0)))
    if str(r.get("metric_unit","")) not in ["人次","人","張"] or audience<=0:
        audience=clampi(int(r.get("fans",0))*2+100,100,5000)
    var sold=clampi(roundi(audience*(0.16+int(r.get("score",60))*0.002)),1,5000)
    var revenue=sold*320
    var cost=sold*180
    var royalty=roundi(revenue*0.15)
    g.logit("演唱會周邊收入","紀念 T 恤 · "+str(sold)+" 件",revenue)
    g.logit("演唱會周邊成本","紀念 T 恤",-cost)
    g.logit("演唱會周邊分潤","紀念 T 恤",-royalty)
    var ids=j.members
    for id in ids:
        var a=g.person(id)
        a.earned+=int(royalty/ids.size())
    r["merch"]={"sold":sold,"revenue":revenue,"cost":cost,"royalty":royalty,"net":revenue-cost-royalty}
    for id in ids:
        for row in g.s.archive:
            if row.person==id and int(row.day)==int(g.s.day):
                row["merch"]=r.merch.duplicate()
                row["scene"]="concert"
                break
