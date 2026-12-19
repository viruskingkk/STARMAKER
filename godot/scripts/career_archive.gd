extends RefCounted
const LIMIT=2000
static func compact(id,r):
    var row={"person":str(id),"day":int(r.get("day",1)),"role":int(r.get("role",0)),"title":str(r.get("msg","作品")),"score":int(r.get("score",0)),"pay":int(r.get("pay",0)),"fans":int(r.get("fans",0)),"metric":str(r.get("metric_name","")),"value":float(r.get("metric_value",0)),"unit":str(r.get("metric_unit",""))}
    if r.has("scene"):row["scene"]=str(r.scene)
    return row
static func record(g,id,r):
    var row=compact(id,r)
    g.s.archive.push_front(row)
    if not g.person(id).is_empty() and g.person(id).kind==3:
        var duplicate=false
        for queued in g.preview_queue:
            if queued.title==row.title and queued.day==row.day and queued.role==row.role:duplicate=true
        if not duplicate:g.preview_queue.append(row)
    if g.s.archive.size()>LIMIT:g.s.archive.pop_back()
static func recover(people):
    var out=[]
    if not people is Dictionary:return out
    for id in people:
        var a=people[id]
        if not a is Dictionary or not a.get("works") is Array:continue
        for r in a.works:
            if r is Dictionary:out.append(compact(id,r))
    out.sort_custom(func(a,b):return a.day>b.day)
    return out.slice(0,LIMIT)
static func for_person(g,id):
    return g.s.archive.filter(func(r):return r.person==id)
static func valid(rows,g,x):
    if not rows is Array or rows.size()>LIMIT:return false
    for r in rows:
        if not r is Dictionary or not x.people.has(r.get("person")) or not r.get("title") is String or r.title.length()>280:return false
        if not g.bounded(r.get("day"),1,int(x.day)) or not g.bounded(r.get("role"),0,3) or not g.bounded(r.get("score"),0,100):return false
        if not g.num(r.get("pay")) or not g.num(r.get("fans")):return false
        if not (r.get("value") is int or r.get("value") is float) or not is_finite(float(r.value)):return false
        for k in ["metric","unit"]:
            if not r.get(k) is String or r[k].length()>30:return false
        if r.has("scene") and (not r.scene is String or r.scene not in ["fan","concert"]):return false
        if r.has("merch"):
            if not r.merch is Dictionary:return false
            for k in ["sold","revenue","cost","royalty","net"]:
                if not g.bounded(r.merch.get(k),0,100000000):return false
    return true
