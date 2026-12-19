extends RefCounted
const DAYS=366

static func snapshot(g):
    if not g.s.has("fan_stats") or not g.s.get("people") is Dictionary:return
    var counts={}
    var total=0
    for a in g.own():
        counts[str(a.id)]=int(a.fans)
        total+=int(a.fans)
    var point={"day":int(g.s.day),"total":total,"artists":counts}
    var rows=g.s.fan_stats
    if not rows.is_empty() and int(rows.back().day)==int(g.s.day):rows[rows.size()-1]=point
    else:rows.append(point)
    while rows.size()>DAYS:rows.pop_front()

static func series(g,id="",days=30):
    var out=[]
    for p in g.s.fan_stats:
        if int(p.day)<int(g.s.day)-days+1:continue
        if id!="" and not p.artists.has(id):continue
        out.append({"day":int(p.day),"value":int(p.total if id=="" else p.artists[id])})
    return out

static func valid(rows,g,x):
    if not rows is Array or rows.size()>DAYS:return false
    var last=0
    for p in rows:
        if not p is Dictionary or not g.bounded(p.get("day"),last+1,int(x.day)):return false
        if not g.bounded(p.get("total"),0,10000000000000) or not p.get("artists") is Dictionary:return false
        var sum=0
        for id in p.artists:
            if not x.people.has(id) or not g.bounded(p.artists[id],0,100000000000):return false
            sum+=int(p.artists[id])
        if sum!=int(p.total):return false
        last=int(p.day)
    return true
