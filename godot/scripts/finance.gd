extends RefCounted
# Calendar uses seven-day weeks, 30-day months and 360-day years.
const LENGTHS=[7,30,360]
const NAMES=["週","月","年"]
const MAX_DAYS=36000
static func fresh():
    return {"days":{},"since":1,"partial":false}
static func record(f,day,kind,money):
    if money==0:return
    var key=str(int(day))
    if not f.days.has(key):f.days[key]={"income":0,"expense":0,"types":{}}
    var d=f.days[key]
    var sign_key=("+" if money>0 else "-")+str(kind)
    if money>0:d.income+=int(money)
    else:d.expense+=absi(int(money))
    d.types[sign_key]=int(d.types.get(sign_key,0))+absi(int(money))
    if f.days.size()>MAX_DAYS:
        var oldest=day
        for k in f.days:oldest=mini(oldest,int(k))
        f.days.erase(str(oldest))
        f.since=oldest+1
        f.partial=true
static func recover(log,day):
    var f=fresh()
    f.partial=true
    f.since=int(day)
    if not log is Array:return f
    for i in range(log.size()-1,-1,-1):
        var e=log[i]
        if not e is Dictionary or not e.has("day") or not e.has("money") or not e.has("type"):continue
        if int(e.day)<1 or int(e.day)>day:continue
        f.since=mini(int(f.since),int(e.day))
        record(f,int(e.day),str(e.type),int(e.money))
    return f
static func summary(f,day,mode,offset=0):
    var length=LENGTHS[clampi(mode,0,2)]
    var index=maxi(0,int((int(day)-1)/length)+mini(0,offset))
    var first=index*length+1
    var last=mini(int(day),first+length-1)
    var income=0
    var expense=0
    var types={}
    for key in f.days:
        var d=int(key)
        if d<first or d>last:continue
        var row=f.days[key]
        income+=int(row.income)
        expense+=int(row.expense)
        for k in row.types:types[k]=int(types.get(k,0))+int(row.types[k])
    var rows=[]
    for k in types:
        rows.append({"kind":str(k).substr(1),"income":str(k).begins_with("+"),"amount":types[k]})
    rows.sort_custom(func(a,b):
        if a.amount==b.amount:return a.kind<b.kind
        return a.amount>b.amount)
    return {"index":index+1,"first":first,"last":last,"income":income,"expense":expense,"net":income-expense,"rows":rows}
static func valid(f,g,x):
    if not f is Dictionary or not f.get("days") is Dictionary or f.days.size()>MAX_DAYS or not f.get("partial") is bool:return false
    if not g.bounded(f.get("since"),1,int(x.day)):return false
    for k in f.days:
        if not str(k).is_valid_int() or int(k)<1 or int(k)>int(x.day):return false
        var row=f.days[k]
        if not row is Dictionary or not row.get("types") is Dictionary:return false
        if not g.bounded(row.get("income"),0,1000000000000) or not g.bounded(row.get("expense"),0,1000000000000):return false
        var inc=0
        var out=0
        for t in row.types:
            if not str(t).begins_with("+") and not str(t).begins_with("-"):return false
            if str(t).length()>31 or not g.bounded(row.types[t],0,1000000000000):return false
            if str(t).begins_with("+"):inc+=int(row.types[t])
            else:out+=int(row.types[t])
        if inc!=int(row.income) or out!=int(row.expense):return false
    return true
