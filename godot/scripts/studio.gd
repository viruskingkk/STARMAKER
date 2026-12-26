extends RefCounted

const ROLES = ["歌手","電影演員","電視劇演員","主持人"]
const LABELS = ["新人","合作","他社","旗下"]
const CORE = [[0,1,5],[2,5,7],[2,3,5],[3,4,5]]
const SKILLS = ["歌唱","舞蹈","演技","口才","綜藝","魅力","創作","體能"]
const TRAITS = ["努力型","外向型","沉穩型","創意型","團隊型"]
const ROOM = ["經紀部","聲樂練習室","舞蹈練習室","表演排練室","口條練習室","休息交誼廳"]
const INFO = ["每級降低簽約與轉會費 4%","每級增加歌唱、創作訓練成效","每級增加舞蹈、體能訓練成效","每級提升影視酬勞 8% 及演技訓練","每級提升主持酬勞 8% 及口才、綜藝訓練","每級提升音樂酬勞 8% 及魅力訓練"]
const Talent=preload("res://scripts/talent.gd")
const Scout=preload("res://scripts/scouting.gd")
const Jobs=preload("res://scripts/career_jobs.gd")
const JOB=Jobs.NAMES
const PROJECT = [["《日落海岸》","《銀河慢車》","《薄荷煙火》"],["《昨夜的信》","《聲音之外》","《逆光旅人》"],["《隔壁的你》","《午后三點半》","《雨停之前》"],["《週末任意門》","《夜色會客室》","《金星之夜》"]]
const THRESHOLD=Jobs.ABILITY
const PAY=Jobs.PAY
const MAX_PEOPLE = 24
const MIN_AGE = 13
const ADULT_AGE = 18
const Aging=preload("res://scripts/aging.gd")
const Seasons=preload("res://scripts/seasons.gd")
const MAX_AGE = Aging.MAX_AGE
const Production=preload("res://scripts/production.gd")
const Schedule=preload("res://scripts/schedule.gd")
const Awards=preload("res://scripts/awards.gd")
const Showbiz=preload("res://scripts/showbiz.gd")
const Catalog=preload("res://scripts/project_catalog.gd")
const Fans=preload("res://scripts/fan_stats.gd")
const Finance=preload("res://scripts/finance.gd")
const Business=preload("res://scripts/business.gd")
const Projects=preload("res://scripts/projects.gd")
const Archive=preload("res://scripts/career_archive.gd")
const Contracts=preload("res://scripts/contracts.gd")
const Press=preload("res://scripts/press.gd")
const Week=preload("res://scripts/week.gd")
const Delegation=preload("res://scripts/delegation.gd")
var settling=false
var preview_queue=[]
const FILE = "user://Studio_v08.json"
const PREVIOUS = "user://Studio_v07.json"
var catalog = JSON.parse_string(FileAccess.get_file_as_string("res://data/cast.json"))
var s: Dictionary
var storage_note = ""

func _init():
    reset()

func enrich(p):
    p["next_birthday"]=Aging.first_birthday(p.id,s.day)
    p["sub"] = -1
    p["xp"] = [0,0,0,0]
    p["skill_xp"] = [0, 0, 0, 0, 0, 0, 0, 0]
    p["credits"] = [0,0,0,0]
    p["fame"] = [0,0,0,0]
    p["works"] = []
    p["used"] = 0
    p["mood"] = 85
    p["fatigue"] = 0
    p["bond"] = 0
    p["next"] = 1
    p["last"] = ""
    p["earned"] = 0
    p["stage"] = ""
    p["place"] = [1,3,3,4][int(p.role)]
    Talent.initialize(p)
    return p

func reset():
    preview_queue.clear()
    s = {"fan_stats":[],"press":[],"delegations":{},"v":8,"finance":Finance.fresh(),"archive":[],"showbiz":Showbiz.fresh(),"scouting":Scout.fresh(),"founder":{"id":"","name":"","company":"星途經紀公司","mode":""},"awards":Awards.fresh(),"clock":Schedule.fresh(),"projects":[],"biz":Business.fresh(),"meta":Production.fresh(),"day":1,"funds":1500000,"rep":0,"rooms":[1,1,1,0,0,0],"people":{},"log":[],"balance":[],"serial":1,"done":[],"deals":0,"scouts":0,"sound":true,"seed":3536}
    s["week"]=Week.fresh()
    s["seasons"]=Seasons.fresh()
    for src in catalog.artists:
        var a = src.duplicate(true)
        for k in a.keys():
            if a[k] is float: a[k]=int(a[k])
        for j in 8: a.stats[j]=int(a.stats[j])
        a=enrich(a)
        if a.kind in [1,2]:
            a["prior_works"]=Archive.prior(a)
            a.credits[int(a.role)]=a.prior_works.size()
            a.fame[int(a.role)]=a.prior_works.size()*800
            a.xp[int(a.role)]=a.prior_works.size()*15
        s.people[a.id]=a
    logit("開業","語晴、嶼辰與知夏已加入公司。點選人物可查看檔案。",0)

func person(id):
    return s.people.get(id,{})

func label(a):
    return a.stage if a.stage!="" else a.name

func own():
    var out=[]
    for a in s.people.values():
        if a.kind==3: out.append(a)
    return out

func total_fans():
    var n=0
    for a in own(): n+=a.fans
    return n

func weekly():
    return 20000+own().size()*3800+s.rooms.reduce(func(x,y): return x+y,0)*2400

func roll(bound):
    s.seed=(int(s.seed)*1664525+1013904223)&0xffffffff
    return (s.seed>>8)%bound

func logit(kind,detail,delta):
    s.funds+=delta
    Fans.snapshot(self)
    Finance.record(s.finance,s.day,kind,delta)
    s.log.push_front({"day":s.day,"type":kind,"text":detail,"money":delta,"balance":s.funds})
    if s.log.size()>150: s.log.pop_back()

func score(a,r):
    var t=CORE[r]
    return int(round((a.stats[t[0]]*0.5+a.stats[t[1]]*0.27+a.stats[t[2]]*0.23)))

# Skill experience is separate from career rank experience. Each 100 grants one point.
func gain_skill(a,i,amount):
    if i<0 or i>=8 or amount<=0 or a.stats[i]>=Talent.cap(a,i):return {"levels":0,"xp":0}
    var scaled=Talent.scaled(a,i,amount)
    var old=int(a.skill_xp[i])
    var total=old+scaled
    var levels=mini(Talent.cap(a,i)-int(a.stats[i]),int(total/100))
    a.stats[i]+=levels
    a.skill_xp[i]=0 if a.stats[i]>=Talent.cap(a,i) else total%100
    return {"levels":levels,"xp":int(a.skill_xp[i])-old+levels*100}

func rename_artist(id,real_name,stage_name):
    var a=person(id)
    real_name=str(real_name).strip_edges()
    stage_name=str(stage_name).strip_edges()
    if a.is_empty() or Scout.stage(self,id)==0:return fail("請先發現此藝人")
    if real_name.length()<2 or real_name.length()>24 or stage_name.length()>24:return fail("本名需 2 至 24 字，藝名最多 24 字")
    a.name=real_name
    a.stage=stage_name
    if id=="BOSS":s.founder.name=real_name
    logit("藝人更名",label(a),0)
    return good("已更新藝人姓名與藝名")

func update_profile(id,real_name,stage_name,age,specialty,bio):
    var a=person(id)
    if a.is_empty() or Scout.stage(self,id)==0:return fail("請先發現此藝人")
    specialty=str(specialty).strip_edges()
    bio=str(bio).strip_edges()
    if not num(age) or age<MIN_AGE or age>MAX_AGE:return fail("年齡需介於 13 至 90 歲")
    if age<ADULT_AGE and a.kind==3 and not s.meta.trainees.has(id) and int(a.age)!=int(age):
        return fail("已出道藝人的年齡不可改為未滿 18 歲")
    if specialty.length()<1 or specialty.length()>24 or bio.length()>180:return fail("專長需 1 至 24 字，簡介最多 180 字")
    var result=rename_artist(id,real_name,stage_name)
    if not result.ok:return result
    if int(a.age)!=int(age):a.next_birthday=int(s.day)+Aging.YEAR
    a.age=int(age)
    a.specialty=specialty
    a.bio=bio
    return good("已更新藝人資料")

func featured():
    var ids=[]
    for id in ["S01","S02","S04","S03","BOSS"]:
        var a=person(id)
        if not a.is_empty() and a.kind==3:ids.append(id)
    return ids

func television_lead():
    var lead=new_draft()
    lead.id="S04"
    lead.name="許映寧"
    lead.role=2
    lead.job=ROLES[2]
    lead.face=101
    lead.gender=0
    lead.age=27
    lead.place=3
    lead.stats=[40,39,62,55,49,60,44,46]
    lead.specialty="電視劇表演"
    lead.title="雨停之前"
    lead.bio="擅長細膩的情緒表演，以都市劇中的角色受到關注。"
    return lead

func found_company(owner_name,company,gender,role,mode,stats,portrait):
    owner_name=owner_name.strip_edges()
    company=company.strip_edges()
    if s.founder.id!="":return fail("公司已成立")
    if owner_name.length()<2 or owner_name.length()>24 or company.length()<2 or company.length()>24:return fail("姓名與公司名稱需為 2 至 24 個字")
    if gender not in [0,1] or role<0 or role>3 or mode not in ["custom","preset"]:return fail("角色設定無效")
    if stats.size()!=8 or stats.any(func(n):return not num(n) or n<30 or n>55 or int(n)%5!=0):return fail("能力配置無效")
    if mode=="custom" and stats.reduce(func(x,y):return x+y,0)>320:return fail("初始配點超出 320")
    if mode=="preset":
        stats=[48,48,48,48,48,55,45,48]
        for i in CORE[role]:stats[i]=[74,65,61][CORE[role].find(i)]
    var a=new_draft()
    a.id="BOSS"
    a.name=owner_name
    a.gender=gender
    a.role=role
    a.face=portrait if portrait>=0 and portrait<166 else 99+gender
    a.hair=3 if gender==0 else 0
    a.color=0
    a.stats=stats.duplicate()
    Talent.initialize(a)
    a.agency=company
    a.title="創業首秀"
    a.specialty="創辦人兼藝人"
    a.bio="曾在演藝圈累積舞台與製作經驗，如今創立自己的經紀公司。"
    a.job=ROLES[role]
    s.people[a.id]=a
    s.founder={"id":a.id,"name":owner_name,"company":company,"mode":mode}
    if not s.people.has("S04"):
        var lead=television_lead()
        lead.kind=3 if own().size()<MAX_PEOPLE else 0
        s.people[lead.id]=lead
    for p in own():p.agency=company
    for p in own():Seasons.track_member(self,p.id)
    logit("公司成立",company+" 創辦人 "+owner_name,0)
    return good("已成立 "+company)

func rank_of(a,r):
    return 1+int(sqrt(a.xp[r]/15.0))

func price(a):
    var discount=1.0-0.04*s.rooms[0]
    if a.kind==2:
        discount*=1.0-minf(a.bond*0.003,0.28)
        if s.day>=a.expiry: discount*=0.5
    return int(round(a.price*discount/100))*100

func fail(why):
    return {"ok":false,"msg":why}

func good(msg):
    return {"ok":true,"msg":msg}

func offer_reason(a):
    return Contracts.reason(self,a)

func sign_offer(id,amount,years,renew=false):
    return Contracts.submit(self,id,amount,years,renew)

func sign(id,premium=0):
    var a=person(id)
    if a.is_empty():return fail("查無藝人")
    var why=offer_reason(a)
    if why!="":return fail(why)
    var amount=Scout.quote(self,a,premium)
    if s.funds<amount+Contracts.buyout(self,a):return fail("資金不足")
    if not Scout.accept(self,a,premium):return fail("藝人暫未接受")
    return Contracts.submit(self,id,amount,1,false,true)

func upgrade_price(i):
    return [90000,112000,88000,158000,142000,165000][i]*(1+s.rooms[i])

func upgrade(i):
    if i<0 or i>=6 or s.rooms[i]>=3: return fail("此設施已滿級")
    var fee=upgrade_price(i)
    if s.funds<fee: return fail("公司資金不足")
    s.rooms[i]+=1
    logit("建設",ROOM[i]+" 升至 Lv."+str(s.rooms[i]),-fee)
    return good(ROOM[i]+" 設備就緒")

func reason(a,kind):
    if a.is_empty() or a.kind!=3: return "請選擇旗下藝人"
    if Schedule.occupied(self,a.id) and not settling:return "藝人已有練習或工作排程"
    if kind=="job" and s.meta.trainees.has(a.id):return "練習生需先正式出道"
    if not settling and a.used==s.day: return "今天已有行程"
    if not settling and kind!="rest" and a.fatigue>=80: return "請先安排休息"
    return ""

func rest(id):
    var a=person(id)
    var why=reason(a,"rest")
    if why!="": return fail(why)
    return Schedule.rest(self,id)

func finish_rest(id):
    var a=person(id)
    a.used=s.day-1
    var old_fatigue=int(a.fatigue)
    a.fatigue=maxi(a.fatigue-45,0)
    a.mood=mini(100,a.mood+18)
    a.place=0
    a.last="自由休息"
    logit("休息",label(a)+" 休息完成 · 疲勞 "+str(old_fatigue)+" → "+str(a.fatigue)+" · 能力與經驗保留",0)
    return good("休息完成，能力與經驗保留")

func train(id,i):
    var a=person(id)
    var why=reason(a,"train")
    if why!="": return fail(why)
    if i<0 or i>=8 or a.stats[i]>=Talent.cap(a,i): return fail("已達天賦上限")
    if s.funds<6000: return fail("資金不足")
    return Schedule.train(self,[id],i)

func finish_training(id,i):
    var a=person(id)
    var room=[1,2,3,4,4,5,1,2][i]
    var gain=25+roll(2)*5+s.rooms[room]*5+int(a.trait==0 or (i==6 and a.trait==3))*5
    var growth=gain_skill(a,i,gain)
    a.used=s.day-1
    a.last=SKILLS[i]+"訓練"
    a.place=room
    a.mood=maxi(0,a.mood-2)
    a.fatigue=mini(100,a.fatigue+17)
    for r in 4:
        if i in CORE[r]: a.xp[r]+=3
    a.training_count+=1
    Talent.professional_gain(a,5)
    Production.on_train(self,id)
    Production.mark(self,"trained")
    var msg=label(a)+"  "+SKILLS[i]+" 經驗 +"+str(growth.xp)+"%"+(" · 能力 +"+str(growth.levels) if growth.levels>0 else "")
    logit("培訓完成",msg,0)
    return good(msg)

func work_reason(a,r,t,guest={}):
    var why=reason(a,"job")
    if why!="": return why
    if not Jobs.valid(r,t): return "通告無效"
    if guest.is_empty():
        if not settling and score(a,r)<THRESHOLD[t]: return "綜合能力不足"
        if not settling and Jobs.fame(a,r)<Jobs.FAME[t]:return "職涯知名度不足"
    else:
        if t!=0 or guest.kind not in [1,2] or guest.role!=r: return "無法合作"
        if not settling and Scout.stage(self,guest.id)==0:return "請先透過星探取得合作情報"
        if not settling and guest.next>s.day: return "對方檔期未開放"
        if not settling and (guest.price if guest.kind==1 else 26000)>s.funds: return "不足以支付合作費"
    return ""

func perform(id,r,t=0,partner="",contract={}):
    var a=person(id)
    if not settling and not a.is_empty() and a.used==s.day:return fail("今天已有行程")
    var g=person(partner)
    if partner!="" and g.is_empty(): return fail("查無合作對象")
    var why=work_reason(a,r,t,g)
    if why!="": return fail(why)
    var joint=not g.is_empty()
    var room=[5,3,3,4][r]
    var rating=score(a,r)*0.65+0.2*a.mood-0.22*a.fatigue+0.06*a.stats[6]+s.rooms[room]*2+roll(8)+mini(8,rank_of(a,r))
    rating+=(a.professional-50)*0.10+(a.reputation-50)*0.05
    rating+=3 if a.role==r else (2 if a.sub==r else 0)
    if joint:
        rating+=0.16*score(g,r)+g.bond*0.04+int(a.trait==4)*3
    var review=clampi(roundi(rating),10,100)
    var cost=0
    var title=Jobs.project(r,t,a.credits[r]) if t>=3 else PROJECT[r][(a.credits[r]+t)%3]
    var event=JOB[r][t]
    var chosen=Catalog.pick(r,t,int(contract.get("project",-1)))
    if not chosen.is_empty():
        title=chosen.title
        event=chosen.task
    var base=PAY[t]
    var bonus=0
    if joint:
        cost=g.price if g.kind==1 else 26000
        var joint_title=g.title
        if g.bond>=25: joint_title+=["・不插電","・續章","・番外篇","・特別篇"][r]
        title="《"+joint_title+"》"
        event=["合作單曲","電影聯演","影集共演","雙人主持"][r]
        base=61000
        bonus=roundi(g.fans*0.006)
        g.bond=mini(100,g.bond+25+int(a.trait==4)*5)
        g.next=s.day+2
        s.deals+=1
    var outcome=Jobs.outcome(r,t,review,roll(8),joint)
    if not chosen.is_empty() and r==0 and ("作詞" in event or "作曲" in event):
        outcome.metric_name="詞曲評價"
        outcome.metric_unit="分"
        outcome.metric_value=review
        outcome.royalty=roundi(PAY[t]*0.85*pow(review/75.0,1.5))
    var signing=int(contract.get("signing",Jobs.signing(t,joint)))
    var royalty=int(outcome.royalty)
    var gross=signing+royalty
    var pay=gross-cost
    var prepaid=contract.has("signing")
    var settlement=gross-(signing if prepaid else (0 if contract.has("fee") else cost))
    var fans=roundi((review*4+bonus+120*t*t)*(1.15 if a.trait==1 else 1.0))
    a.used=s.day-1 if settling else s.day
    a.last=event
    a.place=room
    a.fatigue=mini(100,a.fatigue+22+t*5-int(a.trait==2)*4)
    a.mood=clampi(a.mood+(3 if review>=60 else -2),0,100)
    a.xp[r]+=15+t*8
    a.reputation=clampi(roundi(a.reputation*0.75+review*0.25),0,100)
    Talent.professional_gain(a,8+t*2)
    var skill_gain={}
    if not chosen.is_empty():
        var extra=gain_skill(a,int(chosen.skill),8+t*2)
        skill_gain[SKILLS[int(chosen.skill)]]=extra.xp
    for k in CORE[r]:
        var amount=(14+t*3) if k==CORE[r][0] else (8+t*2)
        var growth=gain_skill(a,k,amount)
        skill_gain[SKILLS[k]]=growth.xp
    a.credits[r]+=1
    a.fame[r]+=fans
    a.fans+=fans
    a.earned+=pay
    s.rep+=maxi(1,review/20)
    var partner_name=g.name if joint else ""
    var result={"ok":true,"id":id,"name":label(a),"msg":event+title,"day":s.day,"role":r,"partner":partner,"guest":partner_name,"gross":gross,"fee":cost,"pay":pay,"fans":fans,"score":review,"signing":signing,"royalty":royalty,"settlement":settlement,"metric_name":outcome.metric_name,"metric_unit":outcome.metric_unit,"metric_value":outcome.metric_value,"skill_gain":skill_gain}
    if joint:
        # Guests keep their shared credits if they subsequently transfer.
        var counterpart=result.duplicate()
        counterpart.merge({"id":g.id,"name":g.name,"partner":a.id,"guest":label(a),"pay":cost,"gross":cost,"fee":0,"fans":0},true)
        Archive.record(self,g.id,counterpart)
        g.works.push_front(counterpart)
        if g.works.size()>64: g.works.pop_back()
        g.credits[r]+=1
        g.xp[r]+=10
        g.earned+=cost
        g.used=s.day-1 if settling else s.day
        g.last=event
        g.place=room
    Archive.record(self,id,result)
    a.works.push_front(result.duplicate())
    if a.works.size()>64: a.works.pop_back()
    Production.mark(self,"jobs")
    if joint:Production.mark(self,"joint")
    logit(event+"結算",label(a)+(" × "+partner_name if joint else "")+" "+title,settlement)
    return result

func advance_day(count=1):
    if not s.meta.pending.is_empty():return fail("請先處理隨機事件")
    if Seasons.next_report(self)>=0:return fail("請先查看四年結算")
    var progressed=0
    for j in count:
        Fans.snapshot(self)
        s.day+=1
        progressed+=1
        Seasons.rollover(self)
        Aging.tick(self)
        for a in own():
            var t=Schedule.training(self,a.id)
            if t.get("rest",false):continue
            if Schedule.occupied(self,a.id):
                a.fatigue=mini(100,a.fatigue+4)
                continue
            a.fatigue=maxi(a.fatigue-12,0)
            a.mood=mini(100,a.mood+2)
            if a.used<s.day-1:
                a.mood=mini(100,a.mood+2)
                a.fatigue=maxi(0,a.fatigue-12)
        if (s.day-1)%7==0:
            logit("週結算","租金、員工薪資及設施維護",-weekly())
        Business.day(self)
        Production.tick(self)
        Scout.tick(self)
        Contracts.tick(self)
        Awards.tick(self)
        Showbiz.tick(self)
        Fans.snapshot(self)
        s.balance.append(s.funds)
        if s.balance.size()>42: s.balance.pop_front()
        if not s.meta.pending.is_empty() or Seasons.next_report(self)>=0:break
    return good("進入第 %d 天%s" % [s.day,"，有新事件待處理" if not s.meta.pending.is_empty() else ""])

func next_full_day():
    if not s.meta.pending.is_empty():return fail("請先處理隨機事件")
    s.clock.advance_target=(int(s.clock.tick)/3+1)*3
    return resume_day()

func resume_day():
    var r=good("")
    while int(s.clock.get("advance_target",0))>int(s.clock.tick) and s.meta.pending.is_empty() and Seasons.next_report(self)<0:
        r=advance_shift()
    if int(s.clock.get("advance_target",0))<=int(s.clock.tick):s.clock.advance_target=0
    return r

func advance_shift():
    if Seasons.next_report(self)>=0:return fail("請先查看四年結算")
    return Schedule.step(self)

func advance(count=1):
    if not s.meta.pending.is_empty():return fail("請先處理隨機事件")
    var target=s.day+count
    var r=good("")
    while s.day<target and s.meta.pending.is_empty() and Seasons.next_report(self)<0:
        r=advance_shift()
    return r

func book(id,role,tier=0,partner="",project=-1):
    return Schedule.book(self,id,role,tier,partner,project)

func book_group(index):
    return Schedule.book_group(self,index)

func new_draft():
    var a=person("T001").duplicate(true)
    a.merge({"name":"","stage":"","age":20,"role":0,"sub":-1,"kind":3,"gender":0,"agency":"星途娛樂","region":"台灣","face":0,"trait":0,"hair":3,"color":1,"skin":0,"eyes":0,"outfit":0,"stats":[25,25,25,25,25,25,25,25],"title":"初次試鏡","specialty":"自創藝人","bio":"由製作人親自發掘，期待第一個代表作。","price":0,"expiry":0,"fans":0,"id":""},true)
    a=enrich(a)
    a.next_birthday=int(s.day)+Aging.YEAR
    return a

func remaining(a):
    return 18-int((a.stats.reduce(func(x,y):return x+y,0)-200)/5.0)

func custom(a):
    a.name=a.name.strip_edges()
    a.stage=a.stage.strip_edges()
    if a.stage.length()>24: return fail("藝名最多 24 個字")
    if a.name.length()<2 or a.name.length()>24: return fail("請輸入 2 至 24 個字的本名")
    if not num(a.age) or a.age<MIN_AGE or a.age>MAX_AGE:return fail("年齡需介於 13 至 90 歲")
    if a.id!="" and a.age<ADULT_AGE and not s.meta.trainees.has(a.id) and int(person(a.id).get("age",ADULT_AGE))!=int(a.age):
        return fail("已出道藝人的年齡不可改為未滿 18 歲")
    if a.role==a.sub: return fail("主職與副職不能相同")
    if a.id=="":
        if own().size()>=MAX_PEOPLE: return fail("公司人數已滿")
        if a.age<ADULT_AGE and s.meta.trainees.size()>=6:return fail("練習生名額已滿")
        if remaining(a)<0 or a.stats.any(func(n):return n>65 or n<25 or n%5!=0): return fail("配點超出範圍")
        if a.age<ADULT_AGE and (a.face<150 or a.face>=166):
            a.face=151 if a.gender==1 else 150
        a.id="U"+str(s.serial)
        a.next_birthday=int(s.day)+Aging.YEAR
        Talent.initialize(a)
        s.serial+=1
        a.place=[1,3,3,4][a.role]
        if a.age<ADULT_AGE:
            s.meta.trainees[a.id]={"sessions":0,"joined":s.day}
            a.last="練習生加入"
            logit("自訂練習生",label(a)+" 以培訓身分加入",0)
        else:logit("自訂簽約",label(a)+" 加入"+s.founder.company,0)
    elif not s.people.has(a.id): return fail("找不到藝人")
    else:
        for group in s.meta.groups:
            if group.members.has(a.id) and a.role!=0 and a.sub!=0:return fail("團員須保留歌手主職或副職")
        var current=person(a.id)
        if int(current.age)!=int(a.age):current.next_birthday=int(s.day)+Aging.YEAR
        for k in ["name","stage","gender","age","role","sub","region","trait","hair","skin","color","eyes","outfit","face"]:
            current[k]=a[k]
        a=current
    a.job=ROLES[a.role]
    if a.id=="BOSS":s.founder.name=a.name
    s.people[a.id]=a.duplicate(true)
    if a.kind==3:Seasons.track_member(self,a.id)
    return good("已儲存 "+label(a)+" 的藝人檔案")

func store():
    if OS.has_feature("web"):
        var js=JavaScriptBridge.get_interface("window")
        if js!=null and JavaScriptBridge.eval("typeof window.starSave === 'function'"):
            if js.starSave(JSON.stringify(s)): return true
            storage_note="瀏覽器未允許儲存，請匯出存檔"
            return false
    var file=FileAccess.open(FILE+".tmp",FileAccess.WRITE)
    if file==null:
        storage_note="儲存失敗，請匯出備份"
        return false
    file.store_string(JSON.stringify(s))
    file.flush()
    var ok=file.get_error()==OK
    file.close()
    if not ok: return false
    var dir=DirAccess.open("user://")
    if dir.file_exists(FILE): dir.copy(FILE,FILE+".bak")
    return dir.rename(FILE+".tmp",FILE)==OK

func resume():
    if OS.has_feature("web") and JavaScriptBridge.eval("typeof window.starLoad === 'function'"):
        var raw=JavaScriptBridge.get_interface("window").starLoad()
        if raw is String and raw!="":
            if not restore_data(raw): storage_note="存檔格式錯誤，請匯入有效備份"
        return
    for f in [FILE,FILE+".bak",PREVIOUS,PREVIOUS+".bak","user://Studio_v06.json","user://Studio_v06.json.bak","user://Studio_v05.json","user://Studio_v05.json.bak","user://Studio_v04.json","user://Studio_v04.json.bak","user://Studio_v03.json","user://Studio_v03.json.bak"]:
        if FileAccess.file_exists(f) and restore_data(FileAccess.get_file_as_string(f)):
            if f!=FILE: storage_note="已還原上一份備份"
            return

func num(x):
    return (x is int or x is float) and is_finite(x) and abs(x)<1000000000000 and int(x)==x
func bounded(x,lo,hi):
    return num(x) and x>=lo and x<=hi
func typed(x,base):
    for k in base:
        if not x.has(k): return false
        if base[k] is int:
            if not num(x[k]): return false
            x[k]=int(x[k])
        elif typeof(x[k])!=typeof(base[k]): return false
    return true
func valid3(x):
    if not Delegation.valid(x.get("delegations"),self,x):return false
    if not typed(x,s): return false
    if not Fans.valid(x.get("fan_stats"),self,x):return false
    if x.day<1 or x.serial<1 or x.people.size()>250 or x.rooms.size()!=6 or x.balance.size()>42 or x.log.size()>150: return false
    for j in 6:
        if not bounded(x.rooms[j],0,3): return false
        x.rooms[j]=int(x.rooms[j])
    for n in x.balance:
        if not num(n): return false
    var count=0
    for entry in x.log:
        if not entry is Dictionary or not typed(entry,{"day":0,"text":"","type":"","money":0}): return false
        if entry.text.length()>280 or entry.type.length()>30:return false
    for a in catalog.artists:
        if not x.people.has(a.id): return false
    var base=enrich(catalog.artists[0].duplicate(true))
    for field in base:
        if base[field] is float: base[field]=int(base[field])
    var limits={"kind":3,"role":3,"hair":19,"color":6,"eyes":3,"skin":4,"outfit":7,"trait":4,"place":5,"face":165,"mood":100,"fatigue":100,"bond":100}
    for key in x.people:
        var a=x.people[key]
        if not a is Dictionary or not typed(a,base) or key!=a.id: return false
        if a.kind==3: count+=1
        if not bounded(a.get("sub",-1),-1,3) or a.works.size()>64 or not bounded(a.gender,0,2): return false
        for k in limits:
            if not bounded(a[k],0,limits[k]):return false
        if a.name.length()>24 or a.stage.length()>24 or a.bio.length()>180 or a.agency.length()>50:return false
        if a.region not in catalog.regions or a.price<0 or a.fans<0 or a.age<MIN_AGE or a.age>MAX_AGE:return false
        if not bounded(a.next_birthday,int(x.day)+1,int(x.day)+Aging.YEAR):return false
        if key.begins_with("U") and (a.kind!=3 or int(key.substr(1))>=x.serial):return false
        for k in ["xp","stats","credits","fame","skill_xp"]:
            if a[k].size()!=(8 if k in ["stats","skill_xp"] else 4): return false
            for j in a[k].size():
                if not bounded(a[k][j],0,100 if k=="stats" else (99 if k=="skill_xp" else 100000000000)): return false
                a[k][j]=int(a[k][j])
        if a.has("deal"):
            var d=a.deal
            if not d is Dictionary or not bounded(d.get("bonus"),1000,Contracts.MAX_BONUS) or not bounded(d.get("years"),1,5):return false
            if not bounded(d.get("start"),1,int(x.day)) or not bounded(d.get("end"),int(d.start)+Contracts.YEAR,10000000) or not bounded(d.get("buyout"),0,10000000):return false
            if int(d.end)!=int(d.start)+int(d.years)*Contracts.YEAR or a.kind!=3:return false
        if not Archive.valid_prior(a,self) or not Talent.valid(a,self):return false
        for w in a.works:
            if not w is Dictionary or not typed(w,{"day":0,"msg":"","guest":"","score":0,"pay":0,"role":0}) or not bounded(w.role,0,3): return false
    if not x.founder is Dictionary or not typed(x.founder,{"id":"","name":"","company":"","mode":""}):return false
    if x.founder.company.length()>24 or x.founder.name.length()>24 or x.founder.mode not in ["","custom","preset"]:return false
    if x.founder.id!="" and (x.founder.id!="BOSS" or not x.people.has("BOSS") or x.people.BOSS.kind!=3):return false
    return Press.valid(x.get("press"),self,x) and count>=1 and count<=MAX_PEOPLE+1 and not x.people.has("U"+str(x.serial)) and Production.valid(x.meta,self,x) and Schedule.valid(x.clock,self,x) and Awards.valid(x.awards,self,x) and Scout.valid(x.get("scouting"),self,x) and Showbiz.valid(x.get("showbiz"),self,x) and Finance.valid(x.get("finance"),self,x) and Archive.valid(x.get("archive"),self,x) and Projects.valid(x.get("projects"),self,x) and Business.valid(x.get("biz"),self,x) and Seasons.valid(x.get("seasons"),self,x)

func restore_data(raw):
    if not raw is String or raw.length()>5000000: return false
    var x=JSON.parse_string(raw)
    if not x is Dictionary: return false
    if x.get("version",0)==2: return migrate(x)
    if x.get("v",0)==3:
        x["meta"]=Production.legacy_metrics(x)
        x["v"]=4
    if x.get("v",0)==4:
        if not bounded(x.get("day"),1,1000000):return false
        x["clock"]=Schedule.fresh(int(x.day))
        x["v"]=5
    if x.get("v",0)==5:
        x["awards"]=Awards.fresh()
        x["v"]=6
    if x.get("v",0)==6:
        if not x.get("people") is Dictionary:return false
        for a in x.people.values():
            if not a is Dictionary:return false
        x["founder"]={"id":"","name":"","company":"星途經紀公司","mode":""}
        for a in x.people.values():a["skill_xp"]=[0,0,0,0,0,0,0,0]
        x["v"]=7
    if x.get("v",0)==7:
        if not x.get("people") is Dictionary or not x.get("founder") is Dictionary:return false
        if not x.founder.has("id") or not x.founder.has("company"):return false
        if x.founder.id!="":
            var count=0
            for a in x.people.values():
                if not a is Dictionary:return false
                if a.get("kind",-1)==3:count+=1
            if not x.people.has("S04"):
                var lead=television_lead()
                lead.kind=3 if count<25 else 0
                lead.agency=x.founder.company if lead.kind==3 else "自由身"
                x.people["S04"]=lead
                if lead.kind==3:count+=1
            # v0.7 could temporarily move a duplicate career to free agency.
            for id in ["S01","S02","S03"]:
                if count>=25:break
                if x.people.has(id) and x.people[id].kind==0 and x.people[id].price==75000:
                    x.people[id].kind=3
                    x.people[id].agency=x.founder.company
                    count+=1
        x["v"]=8
    if x.get("v",0)==8 and x.get("people") is Dictionary:
        for original in catalog.artists:
            if original.kind not in [1,2] or not x.people.has(original.id):continue
            var a=x.people[original.id]
            if a is Dictionary and not a.has("prior_works"):
                a["prior_works"]=Archive.prior(original)
    if x.get("v",0)==8 and not x.has("fan_stats"):x["fan_stats"]=[]
    if x.get("v",0)==8 and not x.has("press"):x["press"]=[]
    if x.get("v",0)==8 and not x.has("delegations"):x["delegations"]={}
    if x.get("v",0)==8 and not x.has("biz"):x["biz"]=Business.fresh()
    if x.get("v",0)==8 and x.get("biz") is Dictionary and not x.biz.has("notices"):x.biz["notices"]=[]
    if x.get("v",0)==8 and not x.has("projects"):x["projects"]=[] 
    if x.get("v",0)==8 and x.get("clock") is Dictionary and not x.clock.has("advance_target"):x.clock["advance_target"]=0
    if x.get("v",0)==8 and not x.has("finance"):x["finance"]=Finance.recover(x.get("log",[]),int(x.get("day",1)))
    if x.get("v",0)==8 and not x.has("archive"):x["archive"]=Archive.recover(x.get("people",{}))
    if x.get("v",0)==8 and not x.has("showbiz"):x["showbiz"]=Showbiz.fresh()
    if x.get("v",0)==8 and not x.has("seasons"):
        if not x.get("people") is Dictionary or not bounded(x.get("day"),1,1000000) or not x.get("meta") is Dictionary or not x.meta.get("metrics") is Dictionary:return false
        x["seasons"]=Seasons.recover(x)
    if x.get("v",0)==8 and x.get("showbiz") is Dictionary and not x.showbiz.has("notices"):x.showbiz["notices"]=[]
    if x.get("v",0)==8 and x.get("clock") is Dictionary and not x.clock.has("training"):
        x.clock["training"]=[]
    if x.get("v",0)==8 and x.get("people") is Dictionary:
        if not x.has("scouting"):
            x["scouting"]=Scout.fresh()
            for id in x.people:
                var a=x.people[id]
                if a is Dictionary and a.get("kind",3)!=3 and (not a.get("works",[]).is_empty() or a.get("bond",0)>0):
                    x.scouting.known[id]=4
        if x.scouting is Dictionary and not x.scouting.has("shortlist"):x.scouting["shortlist"]={}
        for src in catalog.artists:
            if str(src.id).begins_with("N") and not x.people.has(src.id):
                x.people[src.id]=enrich(src.duplicate(true))
                x.people[src.id].next_birthday=Aging.first_birthday(src.id,int(x.get("day",1)))
        for a in x.people.values():
            if a is Dictionary and not a.has("next_birthday"):
                a["next_birthday"]=Aging.first_birthday(a.get("id",""),int(x.get("day",1)))
            # Early v0.8 saves could contain seven entries for eight abilities.
            if a is Dictionary:
                for field in ["skill_xp","carry"]:
                    if a.get(field) is Array and a[field].size()==7:a[field].append(0)
            if a is Dictionary and not a.has("grades") and a.get("stats") is Array and a.stats.size()==8:
                Talent.initialize(a)
    if not x.has("week"):x["week"]=Week.fresh()
    if x.get("v",0)!=8 or not valid3(x) or not Week.valid(self,x): return false
    Awards.normalize(x.awards)
    # Older saves did not retain track IDs or the origin of pre-contract credits.
    for row in x.archive:
        if not row is Dictionary:continue
        if int(row.get("role",-1))==0 and not row.has("tracks"):
            var album=false
            for p in x.projects:
                if p is Dictionary and p.get("owner")==row.get("person") and p.get("type")==1 and "《"+str(p.get("title",""))+"》"==row.get("title"):album=true
            row["tracks"]=Projects.Music.tracks_for(str(row.get("title","")),album)
        var a=x.people.get(row.get("person"),{})
        if a is Dictionary and (a.get("kind",3)!=3 or (a.get("deal") is Dictionary and int(row.get("day",1))<int(a.deal.get("start",1)))):
            row["external"]=true
    s=x
    Fans.snapshot(self)
    return true

func migrate(x):
    if not x.get("artists") is Array or x.artists.size()>24 or not x.get("rooms") is Array: return false
    if not bounded(x.get("day"),1,1000000) or not num(x.get("funds")): return false
    var old=s
    reset()
    if x.artists.size()>0:
        for a in own():
            a.kind=0
            a.agency="自由身"
            a.price=60000
    if not migrate_artists(x):
        s=old
        return false
    s.day=int(x.day)
    s["seasons"]=Seasons.recover(s)
    for a in s.people.values():a.next_birthday=Aging.first_birthday(a.id,s.day)
    s.clock=Schedule.fresh(s.day)
    s.meta.metrics["days"]=maxi(0,s.day-1)
    s.funds=int(x.funds)
    s.rep=int(x.reputation) if num(x.get("reputation")) else 0
    for j in 6:
        s.rooms[j]=int(["office","vocal","dance","camera","variety","record"][j] in x.rooms)
    if "acting" in x.rooms: s.rooms[3]=1
    if "studio" in x.rooms: s.rooms[4]=1
    if "lounge" in x.rooms: s.rooms[0]=2
    if not valid3(s):
        s=old
        return false
    s.log.clear()
    s.finance=Finance.recover([],s.day)
    s.archive=Archive.recover(s.people)
    logit("匯入","v0.2 網頁版存檔已轉換",0)
    return true

func migrate_artists(x):
    var role_id={"singer":0,"actor":1,"host":3}
    for data in x.artists:
        if not data is Dictionary or not data.get("stats") is Dictionary or not data.get("careerTracks") is Dictionary: return false
        if not data.get("name") is String or not data.get("stageName") is String or not role_id.has(data.get("primaryCareer")): return false
        var a=new_draft()
        a.id="U"+str(s.serial)
        Talent.initialize(a)
        s.serial+=1
        a.name=data.name
        a.stage=data.stageName
        a.role=role_id[data.primaryCareer]
        a.sub=role_id.get(data.get("secondaryCareer","none"),-1)
        a.job=ROLES[a.role]
        var keys=["age","gender","fatigue","morale","fans","hair","hairColor","skinColor","eyeColor","outfit","personality","lastActivityDay","totalEarned"]
        for i in keys.size():
            if not bounded(data.get(keys[i]),0,[55,2,100,100,100000000000,3,4,4,3,3,4,1000000,100000000000][i]): return false
            a[["age","gender","fatigue","mood","fans","hair","color","skin","eyes","outfit","trait","used","earned"][i]]=int(data[keys[i]])
        a.outfit=[7,2,5,3][a.outfit]
        a.face=24*a.role+int((a.role%2)!=a.gender)
        a.place=[1,3,3,4][a.role]
        for j in 8:
            var v=data.stats.get(["vocal","dance","acting","speech","variety","charm","creativity","fitness"][j])
            if not bounded(v,0,100): return false
            a.stats[j]=int(v)
        for r in role_id:
            var track=data.careerTracks.get(r)
            if not track is Dictionary or not track.get("works") is Array: return false
            for k in ["exp","credits","fame"]:
                if not bounded(track.get(k),0,100000000000):return false
                a["xp" if k=="exp" else k][role_id[r]]=int(track[k])
            for item in track.works:
                if not item is Dictionary or not item.get("name") is String or not num(item.get("day")) or not num(item.get("pay")):return false
                a.works.append({"role":role_id[r],"msg":item.name,"day":int(item.day),"guest":"","score":0,"pay":int(item.pay)})
        a.works.sort_custom(func(l,r):return l.day>r.day)
        a.works=a.works.slice(0,64)
        Talent.initialize(a)
        s.people[a.id]=a
    return true

