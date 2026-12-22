extends RefCounted
# Fictional simulation inspired by the named ceremonies. Dates and eligibility are game rules.
const PERIOD=60
# Categories use negative codes for group, debut and individual production credits.
const SERIES=[
 ["金曲獎","台灣",12,[["最佳歌手",0],["最佳演唱組合",-1],["最佳新人",-2],["最佳作詞",-3],["最佳作曲",-4]]],
 ["金馬獎","台灣",16,[["最佳電影演員",1],["最佳新演員",-2],["最佳配角",-5]]],
 ["金鐘獎","台灣",20,[["戲劇表演獎",2],["節目主持獎",3],["戲劇最佳配角",-6]]],
 ["香港電影金像獎","香港",24,[["最佳電影演員",1],["最佳新演員",-2],["最佳配角",-5]]],
 ["中國電影金雞獎","中國大陸",28,[["最佳電影演員",1],["最佳新演員",-2],["最佳配角",-5]]],
 ["日本電影學院獎","日本",32,[["最佳電影演員",1],["新人演員獎",-2],["最佳配角",-5]]],
 ["百想藝術大賞","韓國",36,[["電影表演獎",1],["電視表演獎",2],["綜藝表現獎",3],["電影配角獎",-5],["電視配角獎",-6]]],
 ["葛萊美獎","*",40,[["流行演唱獎",0],["雙人或團體演唱獎",-1],["新人獎",-2],["最佳作詞",-3],["最佳作曲",-4]]],
 ["奧斯卡金像獎","*",44,[["電影表演獎",1],["最佳配角",-5]]],
 ["日間艾美獎","美國",48,[["日間戲劇表演獎",2],["談話節目主持獎",3]]],
 ["英國影藝學院獎","歐洲",52,[["電影表演獎",1],["電視表演獎",2]]],
 ["全英音樂獎","歐洲",56,[["年度歌手",0],["年度團體",-1]]]
]
static func market_label(series):
    if series[1]=="*":
        return "美國 · 國際評選" if series[0] in ["葛萊美獎","奧斯卡金像獎"] else "國際"
    return series[1]
static func fresh():
    return {"works":[],"rounds":[],"honors":[]}
static func matches(cat,w):
    var role=int(cat[1])
    var craft=str(w.get("craft",""))
    if role<=-3:return craft=={-3:"lyrics",-4:"composition",-5:"film_support",-6:"tv_support"}.get(role,"invalid")
    if craft!="":return false
    if role==-1:return w.group
    if role==-2:return w.debut and not w.group and w.role in [0,1] and (w.role!=0 or w.recording)
    return not w.group and w.role==role and (role!=0 or w.recording)
static func eligible(series,cat,w):
    var music_credit=w.get("craft","") in ["lyrics","composition"]
    return (series[1]=="*" or series[1]==w.region) and (int(cat[1])!=-2 or w.role==(0 if series[0]=="金曲獎" else 1)) and (series[0]!="金曲獎" or w.recording or music_credit) and matches(cat,w)
static func record(g,j,r):
    var list=g.s.awards.works
    if j.group!="":
        var first=g.person(j.members[0])
        list.append({"key":str(j.id)+":group","artist":j.group,"region":first.region,"role":0,"group":true,"recording":true,"debut":false,"score":int(r.score),"day":g.s.day,"title":j.group,"members":j.members.duplicate()})
    var ids=j.members.duplicate()
    if j.partner!="" and not ids.has(j.partner):ids.append(j.partner)
    for id in ids:
        var a=g.person(id)
        var title=str(r.get("msg",j.group))
        var craft=""
        if int(j.role)==0:
            if "作詞" in title:craft="lyrics"
            elif "作曲" in title:craft="composition"
        elif int(j.role) in [1,2] and "配角" in title:
            craft="film_support" if int(j.role)==1 else "tv_support"
        var work={"key":str(j.id)+":"+str(id),"artist":g.label(a),"region":a.region,"role":int(j.role),"group":false,"recording":int(j.role)==0 and int(j.tier)<2 and craft=="","debut":int(a.credits[j.role])==1,"score":int(r.score),"day":g.s.day,"title":title,"members":[id]}
        if craft!="":
            work["craft"]=craft
        list.append(work)
    while list.size()>1200:list.pop_front()

static func record_group(g,id,name,members,r):
    if members.is_empty():return
    var first=g.person(members[0])
    g.s.awards.works.append({"key":str(id)+":group","artist":name,"region":first.region,"role":0,"group":true,"recording":true,"debut":false,"score":int(r.score),"day":g.s.day,"title":str(r.msg),"members":members.duplicate()})
    while g.s.awards.works.size()>1200:g.s.awards.works.pop_front()

static func record_crafts(g,p,r):
    if int(p.get("schema",1))<2:return
    var credits=[]
    if int(p.type) in [0,1]:
        credits=[[0,"lyrics",0],[1,"composition",0]]
        if int(p.type)==1:credits.append_array([[3,"lyrics",0],[4,"composition",0]])
    elif int(p.type) in [2,3]:
        credits=[[2,"film_support" if int(p.type)==2 else "tv_support",int(p.type)-1]]
    var seen={}
    for c in credits:
        var step=p.steps[int(c[0])]
        var id=str(step.who)
        var a=g.person(id)
        var key=str(p.id)+":"+str(c[1])+":"+id
        if a.is_empty() or seen.has(key):continue
        seen[key]=true
        g.s.awards.works.append({"key":key,"artist":g.label(a),"region":a.region,"role":int(c[2]),"group":false,"recording":int(p.type) in [0,1],"debut":false,"craft":c[1],"score":roundi((int(step.quality)+int(r.score))/2.0),"day":g.s.day,"title":str(r.msg),"members":[id]})
    while g.s.awards.works.size()>1200:g.s.awards.works.pop_front()

static func deadline(i,day):
    var first=int(SERIES[i][2])
    if day<=first:return first
    return first+ceili(maxi(0,day-first-5)/float(PERIOD))*PERIOD
static func noise(n):
    return absi(int(n)*1103515245+12345)%1000/1000.0
static func npc_candidates(g,series,cat,day,idx):
    var out=[]
    for a in g.s.people.values():
        if a.kind==3:continue
        var role=int(cat[1])
        if role==-1 and a.role!=0:continue
        if role==-2 and a.role!=(0 if series[0]=="金曲獎" else 1):continue
        var candidate_role=0 if role in [-3,-4] else (1 if role==-5 else (2 if role==-6 else role))
        if candidate_role>=0 and a.role!=candidate_role:continue
        if series[1]!="*" and a.region!=series[1]:continue
        var seed=int(a.face)*97+day*13+idx*31
        var skill= int(a.stats[6]) if role in [-3,-4] else (int(a.stats[2]) if role in [-5,-6] else g.score(a,a.role))
        var n=roundi(skill*0.48+40+noise(seed)*18)
        out.append({"key":"npc:"+a.id,"artist":a.name+(" 樂團" if role==-1 else ""),"title":a.title,"score":clampi(n,40,99),"members":[a.id]})
    out.sort_custom(func(a,b):return noise(hash(a.key)+day+idx)<noise(hash(b.key)+day+idx))
    return out.slice(0,5)

static func nominate(g,i,due):
    var series=SERIES[i]
    for k in series[3].size():
        var cat=series[3][k]
        var pool=[]
        for w in g.s.awards.works:
            if w.day>due-PERIOD and w.day<=due and eligible(series,cat,w):
                pool.append(w.duplicate(true))
        pool.append_array(npc_candidates(g,series,cat,due,k))
        pool.sort_custom(func(a,b):
            if a.score==b.score:return str(a.key)<str(b.key)
            return a.score>b.score)
        var nominees=pool.slice(0,5)
        g.s.awards.rounds.append({"series":i,"category":k,"due":due,"nominees":nominees,"winner":""})
    g.logit("獎項入圍",series[0]+" 公布入圍名單",0)

static func ceremony(g,r):
    if r.nominees.is_empty():return
    var best={}
    var high=-100.0
    for n in r.nominees:
        var value=float(n.score)+noise(hash(n.key)+int(r.due)*17+int(r.category))*12
        if value>high:high=value;best=n
    r.winner=best.key
    var ours=false
    for id in best.members:
        if g.person(id).get("kind",-1)==3:ours=true
    if ours:
        g.Seasons.record_award(g,best.members)
        g.s.rep+=8
        g.logit("獲獎",SERIES[r.series][0]+" · "+SERIES[r.series][3][r.category][0]+" · "+best.artist,0)
        for id in best.members:
            var a=g.person(id)
            if not a.is_empty() and a.kind==3:a.fans+=800
    g.s.awards.honors.push_front({"series":r.series,"category":r.category,"due":r.due,"winner":best.duplicate(true),"ours":ours})
    while g.s.awards.honors.size()>150:g.s.awards.honors.pop_back()

static func tick(g):
    var day=int(g.s.day)
    for i in SERIES.size():
        var first=int(SERIES[i][2])
        if day>=first+2 and (day-first-2)%PERIOD==0:
            nominate(g,i,day-2)
    for r in g.s.awards.rounds:
        if r.winner=="" and day>=int(r.due)+5:ceremony(g,r)
    g.s.awards.rounds=g.s.awards.rounds.filter(func(r):return r.winner=="" or int(r.due)>day-PERIOD)
    g.s.awards.works=g.s.awards.works.filter(func(w):return int(w.day)>day-PERIOD*2)

static func valid(a,g,x):
    if not a is Dictionary:return false
    for k in ["works","rounds","honors"]:
        if not a.get(k) is Array:return false
    if a.works.size()>1200 or a.rounds.size()>100 or a.honors.size()>150:return false
    for w in a.works:
        if not w is Dictionary or not w.get("key") is String or not w.get("artist") is String or not w.get("region") is String or not w.get("group") is bool or not w.get("recording") is bool:return false
        if not g.bounded(w.get("role"),0,3) or not g.bounded(w.get("score"),0,100) or not g.bounded(w.get("day"),1,int(x.day)):return false
        if not w.get("members") is Array or not w.get("debut") is bool or not w.get("title") is String:return false
        if w.has("craft") and w.craft not in ["lyrics","composition","film_support","tv_support"]:return false
    for r in a.rounds:
        if not r is Dictionary or not g.bounded(r.get("series"),0,SERIES.size()-1):return false
        if not g.bounded(r.get("category"),0,SERIES[int(r.series)][3].size()-1) or not g.bounded(r.get("due"),1,int(x.day)):return false
        if not r.get("winner") is String or not r.get("nominees") is Array or r.nominees.size()>5:return false
        for n in r.nominees:
            if not n is Dictionary or not n.get("key") is String or not n.get("artist") is String or not n.get("title") is String or not n.get("members") is Array or not g.bounded(n.get("score"),0,100):return false
    for h in a.honors:
        if not h is Dictionary or not g.bounded(h.get("series"),0,SERIES.size()-1):return false
        if not g.bounded(h.get("category"),0,SERIES[int(h.series)][3].size()-1) or not h.get("winner") is Dictionary or not h.get("ours") is bool:return false
        if not h.winner.get("artist") is String or not h.winner.get("title") is String or not g.bounded(h.get("due"),1,int(x.day)):return false
    return true

static func normalize(a):
    # JSON parses numbers as floats. Array indexing uses integers.
    for r in a.rounds:
        for k in ["series","category","due"]:r[k]=int(r[k])
    for h in a.honors:
        for k in ["series","category","due"]:h[k]=int(h[k])
