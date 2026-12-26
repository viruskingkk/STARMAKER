extends RefCounted
# Independent productions. Each stage reserves one artist for its own time window.
const Music=preload("res://scripts/music_catalog.gd")
const Archive=preload("res://scripts/career_archive.gd")
const TYPES=["單曲","專輯","電影","影集","節目"]
const ROLES=[0,0,1,2,3]
const TITLES=[
 [
  "月光把我靜音",
  "你的已讀像副歌",
  "便利商店的星星",
  "失戀請按重播",
  "凌晨三點的烏龍茶",
  "銀河系已讀不回",
  "雨傘忘在副歌裡",
  "今天也想當主唱",
  "冰箱裡的情歌",
  "最後一班月球車",
  "隔壁的貓在和聲",
  "把夏天調成靜音",
  "海風替你回信",
  "秋天的耳機",
  "沒有寄出的旋律",
  "晚安之前再唱一次",
  "一百種晚霞",
  "車站最後一首歌",
  "把雨唱成晴天",
  "凌晨的空房間",
  "月台上的星光",
  "日出前的我們",
  "慢慢靠近地平線",
  "重播你的名字",
  "把月亮寄回家",
  "霓虹倒影",
  "公車站的銀河",
  "星期一的彩虹",
  "雲端散步",
  "耳機裡的遠方",
  "海鹽與咖啡",
  "燈塔沒有睡"
 ],
 [
  "城市回聲",
  "萬象巡光",
  "星海航線",
  "無界聲場",
  "遠方來信",
  "萬星之夜",
  "透明的季節",
  "漂流唱片",
  "雲端合唱",
  "日落之後",
  "午夜收藏室",
  "微光電台",
  "漂流的星期天",
  "霓虹合唱夜",
  "聲音實驗室",
  "港口民謠集",
  "舞台以外",
  "星際混音室",
  "慢拍城市",
  "凌晨唱片行"
 ],
 [
  "我在片場當路人",
  "這班車不去月球",
  "房東是隻外星人",
  "消失的便當盒",
  "逆光的第三封信",
  "海港沒有星期一",
  "全城都在找鑰匙",
  "雨夜便利店",
  "最後一張電影票",
  "我的導演是鄰居",
  "阿嬤的超能力",
  "有鬼請先抽號碼牌",
  "零時航班",
  "極光邊境",
  "兩座山之間",
  "浮光之城",
  "午夜洗衣店",
  "雨季的列車",
  "導演今天請假",
  "我和前任交換身體",
  "鬼屋不收現金",
  "勇者忘了帶便當",
  "便利店的春天",
  "海邊的第二次見面",
  "消失的第十三層",
  "追著流星跑"
 ],
 [
  "隔壁那位又遲到",
  "總裁今天不加班",
  "我們在第九集相遇",
  "房東請回答",
  "戀愛從電梯故障開始",
  "雨停之前別下班",
  "實習生不是外星人",
  "週五的失憶日記",
  "巷口偵探事務所",
  "今天也在等開拍",
  "全班都叫我班長",
  "咖啡涼了才告白",
  "時間旅店",
  "最後的花園",
  "辦公室有妖怪",
  "咖啡店長的祕密",
  "誰偷了週末",
  "穿越後我還要打卡",
  "戀愛請勿加班",
  "雨季來信",
  "沒有嫌疑人的案件",
  "月亮失蹤那天"
 ],
 [
  "今晚誰來接話",
  "主持人不要搶鏡",
  "這題我真的不會",
  "週末不打烊",
  "明星來我家修電腦",
  "廚房裡的秘密",
  "全場笑到忘記廣告",
  "一日總經理又來了",
  "星光請就位",
  "來賓請不要劇透",
  "猜錯就請喝珍奶",
  "我們先進廣告",
  "城市開麥",
  "世界舞台獎",
  "今晚交換日記",
  "明星租屋中",
  "答錯就請客",
  "全明星開麥",
  "聽你說一晚",
  "週末開店吧",
  "最後一題別緊張",
  "星光大集合"
 ]
]
const EXTRA_TITLES=[
 [
  "凌晨四點的便利貼",
  "把晚風放進口袋",
  "雨停在你的耳機",
  "月台不說再見",
  "雲朵借我一晚",
  "地鐵終點的海",
  "我把日落設成鈴聲",
  "橘色訊號燈",
  "星期八的約定",
  "沒有回音的夏夜",
  "失眠電台請回答",
  "星星也會請假",
  "紙飛機飛過副歌",
  "我們的零點零一秒",
  "雪落在唱片上",
  "月亮忘了下班",
  "倒帶到晴天",
  "一杯拿鐵的距離",
  "向日葵的節拍",
  "把名字寫進風裡"
 ],
 [
  "零點聲光計畫",
  "海岸線合唱室",
  "霓虹與白噪音",
  "平行月台",
  "夏末聲音標本",
  "日常的另一面",
  "銀河留聲機",
  "午後不插電",
  "沿途有歌",
  "季風音樂誌",
  "城市夜行曲",
  "回聲交換日記",
  "跨海聲線",
  "星際咖啡館",
  "曙光練習曲",
  "一百次日出",
  "柔光錄音室",
  "雨季合聲",
  "在路上的節拍",
  "明天的聲音"
 ],
 [
  "導演說這幕要下雪",
  "我的室友是土地公",
  "全村只有我沒劇本",
  "偵探忘了帶眼鏡",
  "末班車載走月亮",
  "鬼屋的押金退嗎",
  "超能力需要充電",
  "明星誤闖里民大會",
  "海邊的無名信箱",
  "今天不適合當反派",
  "廚師與時間旅人",
  "消失的第三位房客",
  "宇宙快遞送錯門",
  "影帝正在排隊買飯",
  "凌晨兩點的洗衣店",
  "全城停電的那一晚",
  "月光下的修鞋師",
  "外星人想考駕照",
  "再見以前先喝茶",
  "失物招領星球"
 ],
 [
  "這間旅店不收鬼",
  "重來一次我還要加班",
  "我們家的樓上有海",
  "偵探今天放假",
  "穿越到會議室",
  "隔壁的貓是董事長",
  "我的室友來自明天",
  "餐桌上的第七個人",
  "時間管理員失業中",
  "夏天還沒寫完",
  "在雨季等你的信",
  "社區守護隊出動",
  "房間裡有第二扇門",
  "班長又把世界救了",
  "海風經過的巷子",
  "總裁只想當廚師",
  "魔法師的通勤日記",
  "咖啡店開在昨天",
  "我們在結局前見面",
  "第十集終於開拍"
 ],
 [
  "明星今天不准說謊",
  "誰把提詞卡藏起來",
  "來賓都比主持人會聊",
  "一分鐘開一家店",
  "今天換我問問題",
  "舞台後台研究所",
  "答錯可以再來嗎",
  "全明星廚房失控",
  "主持人請坐好",
  "這個獎要頒給誰",
  "城市尋寶不迷路",
  "我們交換一天工作",
  "收工前的最後一題",
  "每週一封觀眾來信",
  "明星的冷知識大賽",
  "現場沒有讀稿機",
  "今晚讓觀眾來主持",
  "幕後工作大集合",
  "全球星光聊天室",
  "開麥之前先喝水"
 ]
]
static func titles(type):
    return TITLES[type]+EXTRA_TITLES[type]
# [label, skill, base shifts, prerequisite indices, owner required]
const STAGES=[
 [["作詞",6,2,[],false],["作曲",6,3,[],false],["錄歌",0,3,[0,1],true]],
 [],
 [["劇本開發",6,4,[],false],["角色準備",2,3,[],true],["正式拍攝",2,9,[0,1],true],["剪輯後製",6,4,[2],false]],
 [["影集劇本",6,5,[],false],["角色排練",2,4,[],true],["分集拍攝",2,15,[0,1],true],["剪輯交片",6,6,[2],false]],
 [["節目企劃",6,3,[],false],["主持彩排",3,2,[],true],["正式錄影",4,4,[0,1],true],["節目後製",6,3,[2],false]]
]
const ALBUM_FINISH=["專輯混音與母帶",6,4,[2,5],false]
static func stages(type):
    if type==1:
        var out=STAGES[0].duplicate(true)
        out.append_array([["第二首作詞",6,2,[],false],["第二首作曲",6,3,[],false],["第二首錄歌",0,3,[3,4],true]])
        out.append(ALBUM_FINISH.duplicate())
        return out
    return STAGES[type].duplicate(true)
static func project_stages(p):
    var defs=stages(int(p.type))
    if int(p.get("schema",1))>=2 and int(p.type) in [2,3]:
        defs.insert(2,["配角拍攝",2,4,[0,1],false])
        defs[3][3]=[0,1,2]
        defs[4][3]=[3]
    return defs
static func supporting(p,i):
    return int(p.get("schema",1))>=2 and int(p.type) in [2,3] and i==2
static func ready(p,i):
    var defs=project_stages(p)
    if i<0 or i>=defs.size() or p.steps[i].state!="open":return false
    for dep in defs[i][3]:
        if p.steps[dep].state!="done":return false
    return true
static func draft_group(g,name):
    return g.s.projects.any(func(p):return p.status=="draft" and p.get("group","")==name)

static func group_reserved(g,id):
    return g.s.projects.any(func(p):return p.status=="draft" and id in p.get("members",[]))

static func cancel(g,id):
    var p=find(g,id)
    if p.is_empty() or p.status!="draft":return g.fail("只能取消製作中的企劃")
    if p.steps.any(func(t):return t.state=="running"):return g.fail("請等待進行中的階段完成")
    g.s.projects.erase(p)
    g.logit("取消企劃","《"+p.title+"》",0)
    return g.good("已取消企劃，已支付費用不退還")

static func busy(g,id):
    for p in g.s.projects:
        for t in p.steps:
            if t.state=="running" and (t.who==id or id in t.get("members",[])):return true
    return false
static func activity(g,id):
    for p in g.s.projects:
        var defs=project_stages(p)
        for i in p.steps.size():
            var t=p.steps[i]
            if t.state=="running" and (t.who==id or id in t.get("members",[])):
                return {"label":"正在"+defs[i][0]+"中","left":g.Schedule.remaining(t,g.s.clock.tick),"type":"production"}
    return {}
static func find(g,id):
    for p in g.s.projects:
        if p.id==id:return p
    return {}
static func create(g,owner,type,title):
    if type<0 or type>=TYPES.size() or not titles(type).has(title):return g.fail("作品名稱無效")
    var a=g.person(owner)
    if a.is_empty() or a.kind!=3 or g.s.meta.trainees.has(owner):return g.fail("請選擇已出道的旗下藝人")
    if a.role!=ROLES[type] and a.sub!=ROLES[type]:return g.fail("需具備對應主職或副職")
    if g.s.projects.size()>=300:return g.fail("製作企劃已達上限")
    for p in g.s.projects:
        if p.status=="draft" and (p.owner==owner or owner in p.get("members",[])):return g.fail("此藝人已有製作中的企劃")
        if p.title==title and p.type==type:return g.fail("此作品名稱已使用，請選擇其他名稱")
    var steps=[]
    var project={"id":0,"owner":owner,"type":type,"title":title,"status":"draft","steps":steps,"attempts":0,"day":g.s.day,"schema":2}
    for d in project_stages(project):steps.append({"state":"open","who":"","end":0,"quality":0})
    var id=int(g.s.clock.serial)
    g.s.clock.serial+=1
    project.id=id
    g.s.projects.append(project)
    g.logit("立項","《"+title+"》",0)
    return {"ok":true,"msg":"已建立製作企劃","id":id}
static func create_group(g,index,type,title):
    if index<0 or index>=g.s.meta.groups.size() or type not in [0,1]:return g.fail("請選擇歌唱團體及音樂作品")
    var group=g.s.meta.groups[index]
    for id in group.members:
        var a=g.person(id)
        if a.is_empty() or a.kind!=3 or g.s.meta.trainees.has(id):return g.fail("團員須為已出道的旗下藝人")
        for p in g.s.projects:
            if p.status=="draft" and (p.owner==id or id in p.get("members",[])):return g.fail("團員已有製作中的企劃")
    var r=create(g,group.members[0],type,title)
    if r.ok:
        var p=find(g,r.id)
        p["group"]=str(group.name)
        p["members"]=group.members.duplicate()
        g.logit("團體立項",group.name+" · 《"+title+"》",0)
    return r

static func assign(g,id,i,helper=""):
    var p=find(g,id)
    if p.is_empty() or p.status!="draft" or not ready(p,i):return g.fail("前置階段尚未完成")
    var d=project_stages(p)[i]
    if supporting(p,i) and helper=="":return g.fail("請選擇另一位藝人擔任配角")
    var members=p.get("members",[])
    var group_recording=not members.is_empty() and int(d[1])==0
    if d[4] and helper!="":return g.fail("此階段需由主藝人執行")
    for member in members:
        if g.person(member).get("kind",-1)!=3:return g.fail("團員已離開公司")
    var who=p.owner if helper=="" else helper
    var a=g.person(who)
    if a.is_empty() or (a.kind!=3 and g.Scout.stage(g,who)==0):return g.fail("合作藝人尚未發掘")
    if supporting(p,i) and not (a.role in [1,2] or a.sub in [1,2]):return g.fail("配角需具備電影或電視劇演員職涯")
    if g.Schedule.occupied(g,who) or g.Showbiz.conflict(g,who,int(g.s.clock.tick),int(g.s.clock.tick)+int(d[2])*2):return g.fail("藝人已有排程")
    if a.kind==3 and g.reason(a,"train")!="":return g.fail(g.reason(a,"train"))
    if who==p.owner and helper!="":return g.fail("請選擇自己創作")
    if group_recording:
        for member in members:
            if g.Schedule.occupied(g,member) or g.Showbiz.conflict(g,member,int(g.s.clock.tick),int(g.s.clock.tick)+int(d[2])):
                return g.fail("團員已有排程")
            if g.reason(g.person(member),"train")!="":return g.fail("團員目前無法錄音")
    var fee=0 if who==p.owner or who in members else 6000+int(a.stats[d[1]])*160
    if g.s.funds<fee:return g.fail("合作費不足")
    var duration=int(d[2])*(2 if (who==p.owner or who in members) and not d[4] else 1)
    for artist_id in (members if group_recording else [who]):
        if g.Week.conflict(g,artist_id,int(g.s.clock.tick),int(g.s.clock.tick)+duration):return g.fail("與週計畫重疊")
    var t=p.steps[i]
    t.state="running"
    t.who=who
    t.end=int(g.s.clock.tick)+duration
    t.fee=fee
    t.start=int(g.s.clock.tick)
    if group_recording:t["members"]=members.duplicate()
    if fee>0:g.logit("製作合作","《"+p.title+"》 · "+d[0],-fee)
    else:g.logit("製作排程","《"+p.title+"》 · "+d[0],0)
    return g.good("已安排 "+d[0])
static func tick(g):
    for p in g.s.projects:
        if p.status!="draft":continue
        var defs=project_stages(p)
        for i in p.steps.size():
            var t=p.steps[i]
            if t.state!="running" or int(t.end)>int(g.s.clock.tick):continue
            var a=g.person(t.who)
            var skill=int(defs[i][1])
            var base=float(a.stats[skill])*0.72+a.mood*0.2-a.fatigue*0.12
            if t.has("members") and not t.members.is_empty():
                base=0.0
                for member in t.members:
                    var singer=g.person(member)
                    base+=singer.stats[skill]*0.72+singer.mood*0.2-singer.fatigue*0.12
                base/=t.members.size()
            t.quality=clampi(roundi(base+g.roll(13)),10,100)
            t.state="done"
            t["notice"]="pending"
            for member in t.get("members",[t.who]):
                var participant=g.person(member)
                if participant.kind==3:
                    g.gain_skill(participant,skill,12)
                    participant.fatigue=mini(100,participant.fatigue+10)
                    participant.used=g.s.day-1
            g.logit("製作完成","《"+p.title+"》 · "+defs[i][0],0)
# Pending notices live with the stage so they survive saving and loading.
static func next_notice(g):
    for p in g.s.projects:
        for i in p.steps.size():
            var t=p.steps[i]
            if t.state=="done" and t.get("notice","")=="pending":
                return {"project":int(p.id),"step":i}
    return {}
static func acknowledge(g,id,i):
    var p=find(g,id)
    if p.is_empty() or i<0 or i>=p.steps.size():return g.fail("找不到製作階段")
    if p.steps[i].get("notice","")!="pending":return g.fail("此提示已處理")
    p.steps[i]["notice"]="seen"
    return g.good("已確認製作進度")
static func next_ready(p):
    for i in p.steps.size():
        if ready(p,i):return i
    return -1
static func complete(p):
    return p.steps.all(func(t):return t.state=="done")
static func publish(g,id):
    var p=find(g,id)
    if p.is_empty() or p.status!="draft" or not complete(p):return g.fail("所有製作階段完成後才能發表")
    var a=g.person(p.owner)
    var members=p.get("members",[p.owner])
    for member in members:
        if g.person(member).get("kind",-1)!=3:return g.fail("團員已離開公司")
    var quality=roundi(p.steps.reduce(func(sum,t):return sum+int(t.quality),0)/float(p.steps.size()))
    var fee=12000+int(p.type)*4500
    if g.s.funds<fee:return g.fail("發表預算不足")
    g.logit("發表支出","《"+p.title+"》",-fee)
    p.attempts+=1
    var chance=clampi(42+int(quality*0.55)-int(p.attempts-1)*2,35,95)
    if g.roll(100)>=chance:
        p.last_result="發表失敗"
        var lost=0
        for member in members:
            var artist=g.person(member)
            var loss=mini(int(artist.fans),maxi(80,int(artist.fans*0.015)))
            lost+=loss
            artist.fans-=loss
            artist.mood=maxi(0,artist.mood-8)
            artist.reputation=maxi(0,artist.reputation-3)
        g.s.rep=maxi(0,g.s.rep-2)
        # Rework the final stage before another attempt.
        var last=p.steps.size()-1
        p.steps[last]={"state":"open","who":"","end":0,"quality":0}
        g.logit("發表失敗","《"+p.title+"》 · 粉絲 -"+str(lost)+"，需重做最後階段",0)
        return {"ok":false,"msg":"發表失敗，已扣除預算與部分人氣。重做最後階段後可再發表。"}
    p.status="released"
    p.last_result="發表成功"
    var role=int(ROLES[p.type])
    var fans=quality*(35+int(p.type)*12)
    var pay=roundi((30000+int(p.type)*18000)*pow(quality/65.0,1.5))
    for member in members:
        var artist=g.person(member)
        var share=int(fans/members.size())
        artist.fans+=share
        artist.fame[role]+=share
        artist.credits[role]+=1
        artist.xp[role]+=20
        artist.earned+=int(pay/members.size())
        artist.mood=mini(100,artist.mood+4)
    g.s.rep+=maxi(1,int(quality/20))
    var r={"ok":true,"id":a.id,"name":g.label(a),"msg":"《"+p.title+"》","day":g.s.day,"role":role,"guest":"","pay":pay,"gross":pay,"fee":0,"fans":fans,"score":quality,"metric_name":"發表評價","metric_value":quality,"metric_unit":"分"}
    if role==0:r["tracks"]=Music.tracks_for(p.title,int(p.type)==1)
    for member in members:
        var artist=g.person(member)
        var credit=r.duplicate(true)
        credit.id=member
        credit.name=g.label(artist)
        credit.pay=int(pay/members.size())
        credit.fans=int(fans/members.size())
        if p.has("group"):credit["guest"]=p.group
        artist.works.push_front(credit)
        if artist.works.size()>64:artist.works.pop_back()
        Archive.record(g,member,credit)
    if p.has("group"):
        g.Awards.record_group(g,p.id,p.group,members,r)
    else:
        g.Awards.record(g,{"id":p.id,"members":[a.id],"partner":"","group":"","role":role,"tier":0},r)
    g.Awards.record_crafts(g,p,r)
    g.Press.offer(g,0,p.title,members)
    g.Production.mark(g,"jobs")
    g.logit("作品發表",g.label(a)+" · 《"+p.title+"》",pay)
    return {"ok":true,"msg":"《"+p.title+"》發表成功 · 評價 "+str(quality)}
static func valid(rows,g,x):
    if not rows is Array or rows.size()>300:return false
    var ids={}
    for p in rows:
        if not p is Dictionary or not g.bounded(p.get("id"),1,int(x.clock.serial)-1) or ids.has(p.id):return false
        ids[p.id]=true
        if not x.people.has(p.get("owner")) or not g.bounded(p.get("type"),0,4) or p.get("status") not in ["draft","released"]:return false
        if not p.get("title") is String or not titles(int(p.type)).has(p.title) or not g.bounded(p.get("attempts"),0,10000):return false
        p.id=int(p.id)
        p.type=int(p.type)
        p.attempts=int(p.attempts)
        if p.has("schema") and not g.bounded(p.schema,2,2):return false
        if not p.get("steps") is Array or p.steps.size()!=project_stages(p).size():return false
        if p.has("group"):
            if not p.group is String or not p.get("members") is Array or p.members.size()<2 or p.members.size()>10 or int(p.type)>1:return false
            if not p.members.has(p.owner):return false
            for member in p.members:
                if not x.people.has(member):return false
        for t in p.steps:
            if t is Dictionary and t.has("members"):
                if not t.members is Array or t.members.size()>10:return false
                for member in t.members:
                    if not x.people.has(member):return false
            if not t is Dictionary or t.get("state") not in ["open","running","done"]:return false
            if t.state=="running" and (not x.people.has(t.get("who")) or not g.bounded(t.get("end"),int(x.clock.tick)+1,int(x.clock.tick)+100)):return false
            if not g.bounded(t.get("quality"),0,100):return false
            if t.has("notice") and t.notice not in ["pending","seen"]:return false
    return true
