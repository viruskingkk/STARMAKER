extends RefCounted
const LIMIT=2000
const Music=preload("res://scripts/music_catalog.gd")
static func compact(id,r):
    var row={"person":str(id),"day":int(r.get("day",1)),"role":int(r.get("role",0)),"title":str(r.get("msg","作品")),"score":int(r.get("score",0)),"pay":int(r.get("pay",0)),"fans":int(r.get("fans",0)),"metric":str(r.get("metric_name","")),"value":float(r.get("metric_value",0)),"unit":str(r.get("metric_unit",""))}
    if int(row.role)==0:
        row["tracks"]=r.get("tracks",Music.tracks_for(row.title)).duplicate()
    if r.has("external"):row["external"]=bool(r.external)
    if r.has("scene"):row["scene"]=str(r.scene)
    return row
static func record(g,id,r):
    var row=compact(id,r)
    g.Seasons.record_work(g,id,row)
    if not g.person(id).is_empty() and g.person(id).kind!=3:row["external"]=true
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
# Fictional credits from the artist's career before joining the player agency.
const PRIOR_TITLES=[
 ["海岸線來信","午夜拾音","逆光電台","玻璃海岸","星塵列車","夏日訊號"],
 ["霧港來客","城市邊緣","雪落之前","無名旅館","遠山郵局","第九班車"],
 ["晴天備忘錄","巷口的雨","候鳥日記","時間商店","橘色星期五","午後月台"],
 ["週末星聞","城市會客室","一起開麥","今晚不打烊","舞台之間","午後開播"]
]
static func prior(a):
    var seed=absi(hash(str(a.id)))%10000
    var out=[]
    var role=int(a.role)
    var count=2+seed%3
    var metrics=[["串流播放","次",160000],["電影票房","元",18000000],["影集收視率","%",3.5],["節目收視率","%",2.8]]
    for i in count:
        var spec=metrics[role]
        var score=55+(seed+i*13)%35
        var value=float(spec[2])*(0.65+score/130.0)
        out.append({"person":str(a.id),"day":1,"role":role,"title":"《"+PRIOR_TITLES[role][(seed+i)%6]+"》","score":score,"pay":0,"fans":0,"metric":spec[0],"value":snappedf(value,0.1) if spec[1]=="%" else roundi(value),"unit":spec[1],"prior":true,"season":count-i,"source":str(a.agency)})
    return out
static func for_person(g,id):
    var rows=g.s.archive.filter(func(r):return r.person==id)
    var a=g.person(id)
    if not a.is_empty():rows.append_array(a.get("prior_works",[]))
    return rows
static func valid_prior(a,g):
    if not a.has("prior_works"):return true
    if not a.prior_works is Array or a.prior_works.size()>4:return false
    for r in a.prior_works:
        if not r is Dictionary or not r.get("prior",false) or r.get("person")!=a.id:return false
        if not r.get("title") is String or r.title.length()>100 or not r.get("source") is String or r.source.length()>50:return false
        if not g.bounded(r.get("role"),0,3) or not g.bounded(r.get("score"),0,100) or not g.bounded(r.get("season"),1,4):return false
        if not r.get("metric") is String or not r.get("unit") is String or not (r.get("value") is int or r.get("value") is float):return false
    return true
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
        if r.has("tracks"):
            if not r.tracks is Array or r.tracks.size()<1 or r.tracks.size()>2:return false
            for track in r.tracks:
                if not g.bounded(track,0,Music.NAMES.size()-1):return false
        if r.has("external") and not r.external is bool:return false
        if r.has("merch"):
            if not r.merch is Dictionary:return false
            for k in ["sold","revenue","cost","royalty","net"]:
                if not g.bounded(r.merch.get(k),0,100000000):return false
    return true
