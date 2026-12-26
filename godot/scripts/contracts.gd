extends RefCounted
# One game year is 360 days. Offers quote the artist's signing bonus separately from buyout.
const YEAR=360
const MAX_BONUS=5000000
const WEEKLY=3800
static func buyout(g,a):
    if a.kind!=2 or int(a.expiry)<=int(g.s.day):return 0
    var remaining=clampi(int(a.expiry)-int(g.s.day),1,YEAR)
    return roundi(float(a.price)*(0.15+0.20*remaining/YEAR)/100.0)*100
static func suggested(g,a):
    return maxi(1000,int(g.price(a)))
static func chance(g,a,amount,years):
    var ratio=float(amount)/maxi(1,suggested(g,a))
    var base=72+mini(12,int(g.s.rep/8))+int(a.bond*0.23) if a.kind==2 else 65+mini(15,int(g.s.rep/5))+g.Scout.stage(g,a.id)*4
    if a.kind==3:base=82+mini(10,int(g.s.rep/10))
    return clampi(roundi(base+(ratio-1)*34-(years-1)*3),5,98)
static func reason(g,a):
    if a.is_empty() or a.kind not in [0,2]:return "此藝人目前無法簽約"
    if int(a.age)<g.ADULT_AGE:return "未滿 18 歲請由練習生培訓合約加入"
    if g.Scout.stage(g,a.id)==0:return "請先派遣星探發現藝人"
    if g.own().size()>=g.MAX_PEOPLE:return "公司名額已滿"
    if g.Schedule.occupied(g,a.id):return "藝人正在工作或訓練"
    return ""
static func submit(g,id,amount,years,renew=false,accepted=false):
    var a=g.person(id)
    if a.is_empty():return g.fail("查無藝人")
    if renew:
        if a.kind!=3 or id=="BOSS" or g.Schedule.occupied(g,id):return g.fail("目前無法續約")
    else:
        var why=reason(g,a)
        if why!="":return g.fail(why)
    if amount<1000 or amount>MAX_BONUS or years<1 or years>5:return g.fail("請輸入有效的簽約金與年限")
    var fee=buyout(g,a) if not renew else 0
    if g.s.funds<amount+fee:return g.fail("資金不足以支付簽約金與轉會費")
    var probability=chance(g,a,amount,years)
    if not accepted and g.roll(100)>=probability:return g.fail("藝人婉拒條件，請調整金額或年限後再談")
    var transfer=a.kind==2
    if transfer:g.s.scouts+=1
    if not renew:
        a["former"]=a.agency
        a.agency=g.s.founder.company
        a.kind=3
        g.Seasons.track_member(g,id)
        g.Scout.forget(g,id)
        g.s.scouting.deadlines.erase(id)
    var end=int(g.s.day)+years*YEAR
    a.expiry=end
    a["deal"]={"bonus":amount,"years":years,"start":int(g.s.day),"end":end,"buyout":fee}
    var label="續約" if renew else ("轉會" if transfer else "簽約")
    if not renew:g.Press.offer(g,2,g.label(a),[id])
    g.logit(label+"簽約金",g.label(a)+" · "+str(years)+" 年",-amount)
    if fee>0:g.logit("轉會費",g.label(a)+" · "+str(years)+" 年",-fee)
    if not renew and not transfer:g.Production.mark(g,"signed")
    return g.good(g.label(a)+" 已"+label+"，合約至第 "+str(end)+" 天")
static func tick(g):
    for a in g.own():
        if a.id=="BOSS" or not a.has("deal") or int(a.deal.end)>int(g.s.day):continue
        if g.Projects.group_reserved(g,a.id):continue
        if g.Schedule.occupied(g,a.id) or g.Showbiz.conflict(g,a.id,int(g.s.clock.tick),int(g.s.clock.tick)+135):continue
        var id=a.id
        for i in range(g.s.meta.groups.size()-1,-1,-1):
            var group=g.s.meta.groups[i]
            if not group.members.has(id):continue
            group.members.erase(id)
            if group.members.size()<2:g.s.meta.groups.remove_at(i)
        g.Week.forget(g,id)
        g.s.delegations.erase(id)
        a.kind=0
        a.agency="自由身"
        a.expiry=0
        a.erase("deal")
        g.s.scouting.known[id]=4
        g.logit("合約到期",g.label(a)+" 已恢復自由身",0)
