extends RefCounted
# Invitations retain a snapshot of the participants and survive save/load.
const LABELS=["作品發布會","團體出道發布會","簽約發布會"]
const FEES=[18000,30000,12000]
static func fresh():return []
static func offer(g,kind,title,members):
    if kind<0 or kind>=LABELS.size() or members.is_empty():return
    var rows=g.s.press
    if rows.any(func(o):return o.kind==kind and o.title==title and o.members==members):return
    rows.push_front({"kind":kind,"title":str(title).left(100),"members":members.duplicate(),"day":int(g.s.day),"status":"open","end":0,"fans":0,"prompted":false})
    # Keep active invitations and a bounded history.
    while rows.size()>200:
        var ix=-1
        for i in range(rows.size()-1,-1,-1):
            if rows[i].status in ["done","skipped","expired"]:ix=i;break
        if ix<0:
            for i in range(rows.size()-1,-1,-1):
                if rows[i].status=="open":ix=i;break
        if ix<0:break
        rows.remove_at(ix)
static func busy(g,id):
    return g.s.press.any(func(o):return o.status=="booked" and id in o.members)
static func overlaps(g,id,lo,hi):
    return g.s.press.any(func(o):return o.status=="booked" and id in o.members and lo<int(o.end) and hi>int(o.end)-3)
static func reason(g,o):
    if o.status!="open":return "此邀請已處理"
    if g.s.funds<FEES[int(o.kind)]:return "發布會預算不足"
    var tick=int(g.s.clock.tick)
    for id in o.members:
        var a=g.person(id)
        if a.is_empty() or a.kind!=3:return "參與者已離開公司"
        if g.Week.conflict(g,id,tick,tick+3):return "與週計畫重疊"
        if g.Schedule.occupied(g,id) or g.Showbiz.conflict(g,id,tick,tick+3):return "藝人已有排程"
    return ""
static func book(g,index):
    if index<0 or index>=g.s.press.size():return g.fail("找不到發布會")
    var o=g.s.press[index]
    var why=reason(g,o)
    if why!="":return g.fail(why)
    o.status="booked"
    o.end=int(g.s.clock.tick)+3
    g.logit("發布會預算",LABELS[o.kind]+" · "+o.title,-FEES[o.kind])
    return g.good("已安排"+LABELS[o.kind])
static func skip(g,index):
    if index<0 or index>=g.s.press.size() or g.s.press[index].status!="open":return g.fail("此邀請已處理")
    g.s.press[index].status="skipped"
    return g.good("已略過發布會")
static func tick(g):
    for o in g.s.press:
        if o.status=="open" and int(g.s.day)>int(o.day)+30:o.status="expired"
        if o.status!="booked" or int(o.end)>int(g.s.clock.tick):continue
        var total=0
        for id in o.members:
            var a=g.person(id)
            if a.is_empty() or a.kind!=3:continue
            var gain=roundi((120+g.score(a,a.role)*5+g.roll(90))*(1.35 if o.kind==1 else 1.0))
            a.fans+=gain
            a.fame[a.role]+=gain
            a.fatigue=mini(100,int(a.fatigue)+8)
            total+=gain
        o.fans=total
        o.status="done"
        g.s.rep+=1
        g.logit("發布會完成",LABELS[o.kind]+" · "+o.title+" · 粉絲 +"+str(total),0)
static func valid(rows,g,x):
    if not rows is Array or rows.size()>200:return false
    for o in rows:
        if not o is Dictionary or not g.bounded(o.get("kind"),0,2) or not o.get("title") is String or o.title.length()>100:return false
        if not o.get("members") is Array or o.members.is_empty() or o.members.size()>10:return false
        var seen={}
        for id in o.members:
            if not x.people.has(id) or seen.has(id):return false
            seen[id]=true
        if o.get("status") not in ["open","booked","done","skipped","expired"] or not g.bounded(o.get("day"),1,int(x.day)):return false
        if not g.bounded(o.get("end"),0,int(x.clock.tick)+3) or not g.bounded(o.get("fans"),0,100000000):return false
        if o.status=="booked" and int(o.end)<=int(x.clock.tick):return false
        for k in ["kind","day","end","fans"]:o[k]=int(o[k])
    return true
