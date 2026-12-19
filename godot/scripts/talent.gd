extends RefCounted
const GRADES=["N","R","B","A","S","SR","SSR"]
const CAPS=[60,70,80,85,90,95,100]
const WEIGHTS=[10,24,30,20,10,5,1]
const MULT=[8,9,10,11,12,13,15]
const TITLES=["素人","練習生","新人藝人","潛力新星","實力藝人","人氣藝人","一線藝人","頂流巨星","國際巨星","傳奇藝人"]
const THRESHOLDS=[0,100,500,1500,4000,10000,25000,60000,150000,400000]

static func roll_grade(rng,minimum=0):
    var total=0
    for i in range(minimum,7):total+=WEIGHTS[i]
    var n=rng.randi_range(1,total)
    for i in range(minimum,7):
        n-=WEIGHTS[i]
        if n<=0:return i
    return 6

static func initialize(a):
    var rng=RandomNumberGenerator.new()
    rng.seed=abs(hash(str(a.id)+":talent:83"))
    a["grades"]=[]
    a["carry"]=[0, 0, 0, 0, 0, 0, 0, 0]
    for n in a.stats:
        var minimum=0
        while minimum<6 and n>CAPS[minimum]:minimum+=1
        a.grades.append(roll_grade(rng,minimum))
    a["professional_grade"]=roll_grade(rng)
    a["professional"]=mini(CAPS[a.professional_grade],rng.randi_range(38,74))
    a["professional_xp"]=0
    a["potential"]=clampi(int(a.grades.reduce(func(x,y):return x+y,0)*100/48.0)+rng.randi_range(-10,12),1,100)
    a["hidden_skill"]=int(a.grades.find(a.grades.max()))
    a["reputation"]=clampi(40+int(a.fans/4000.0),30,85)
    a["training_count"]=0

static func level(a):
    var fame=maxi(int(a.fans),int(a.fame.reduce(func(x,y):return x+y,0)))
    var n=0
    for i in 10:
        if fame>=THRESHOLDS[i]:n=i
    return n

static func hidden_open(a):
    return int(a.get("training_count",0))+int(a.credits.reduce(func(x,y):return x+y,0))>=3

static func cap(a,i):
    return CAPS[int(a.grades[i])]

static func scaled(a,i,amount):
    var grade=int(a.grades[i])
    var bonus=1.1 if hidden_open(a) and i==int(a.hidden_skill) else 1.0
    var raw=roundi(int(amount)*MULT[grade]*bonus)+int(a.carry[i])
    a.carry[i]=raw%10
    return int(raw/10)

static func professional_gain(a,amount):
    var raw=int(a.professional_xp)+int(amount)
    var cap_value=CAPS[int(a.professional_grade)]
    a.professional=mini(cap_value,int(a.professional)+int(raw/100))
    a.professional_xp=0 if a.professional>=cap_value else raw%100

static func breakthrough(g,id,i):
    var a=g.person(id)
    if a.is_empty() or a.kind!=3 or g.Schedule.occupied(g,id):return g.fail("請選擇目前可安排的旗下藝人")
    if i<0 or i>=8:return g.fail("屬性無效")
    var grade=int(a.grades[i])
    if grade>=6:return g.fail("天賦已達 SSR")
    if a.stats[i]<CAPS[grade]-5:return g.fail("能力需達目前上限的前 5 點")
    if a.training_count+int(a.credits.reduce(func(x,y):return x+y,0))<3:return g.fail("需累積 3 次訓練或作品")
    var fee=25000*(grade+1)
    if g.s.funds<fee:return g.fail("資金不足")
    a.grades[i]=grade+1
    g.logit("天賦突破",g.label(a)+" · "+g.SKILLS[i]+" "+GRADES[grade+1],-fee)
    return g.good("天賦提升至 "+GRADES[grade+1])

static func valid(a,g):
    if not a.get("grades") is Array or a.grades.size()!=8 or not a.get("carry") is Array or a.carry.size()!=8:return false
    for i in 8:
        if not g.bounded(a.grades[i],0,6) or not g.bounded(a.carry[i],0,9):return false
        a.grades[i]=int(a.grades[i])
        a.carry[i]=int(a.carry[i])
        if a.stats[i]>CAPS[a.grades[i]]:return false
    for pair in [["professional_grade",6],["professional",100],["professional_xp",99],["potential",100],["hidden_skill",7],["reputation",100],["training_count",10000000]]:
        if not g.bounded(a.get(pair[0]),0,pair[1]):return false
        a[pair[0]]=int(a[pair[0]])
    return a.professional<=CAPS[a.professional_grade]
