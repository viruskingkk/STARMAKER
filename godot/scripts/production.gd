extends RefCounted
const Business=preload("res://scripts/business.gd")
const Archive=preload("res://scripts/career_archive.gd")
# Persistent production systems. All mutations use the studio's seeded RNG and ledger.

const TASKS=[
 ["t01","第一次簽約","到藝人市場簽下新人。","signed",1,35000,2,0],
 ["t02","培訓起步","為旗下藝人完成一次能力訓練。","trained",1,25000,2,0],
 ["t03","初登舞台","完成一場通告或共演。","jobs",1,30000,2,0],
 ["t04","時間向前","推進一天，觀察營運與事件。","days",1,18000,1,0],
 ["t05","善用資源","在商店購買一件道具或宣傳服務。","purchases",1,22000,2,0],
 ["t06","新星養成","招募一位練習生。","trainees",1,40000,3,0],
 ["s01","第一階段・經紀起步","領取任意三項新手任務獎勵。","tutorial_claims",3,60000,4,1],
 ["s02","第一階段・人才經營","累積培訓五次。","trained",5,80000,5,1],
 ["s03","第一階段・曝光成長","旗下藝人合計達一萬粉絲。","fans",10000,90000,5,1],
 ["s04","第二階段・合作網絡","完成三場跨公司共演。","joint",3,100000,6,2],
 ["s05","第二階段・團體出道","完成一次團體演出。","group_shows",1,110000,7,2],
 ["s06","第二階段・練習生出道","培養並正式推出一位練習生。","graduated",1,120000,7,2],
 ["s07","第二階段・品牌經營","啟動三次宣傳或公益活動。","campaigns",3,120000,7,2],
 ["s08","第三階段・穩健營運","營運滿 30 天。","days",29,160000,10,3],
 ["s09","第三階段・影響力","旗下藝人合計達十萬粉絲。","fans",100000,200000,12,3],
 ["s10","第三階段・產業領導","完成五次團體演出。","group_shows",5,220000,15,3]
]
# id, name, category, price, stat (-1 recovery, -2 campaign), amount, duration, daily fans, description
const SHOP=[
 ["vocal","聲樂課程券","能力道具",18000,0,5,0,0,"歌唱 經驗 +60%，滿 100% 提升 1 點。"],
 ["dance","舞蹈訓練鞋","能力道具",18000,1,5,0,0,"舞蹈 經驗 +60%，滿 100% 提升 1 點。"],
 ["acting","表演工作坊","能力道具",20000,2,5,0,0,"演技 經驗 +60%，滿 100% 提升 1 點。"],
 ["speech","主持口條課","能力道具",18000,3,5,0,0,"口才 經驗 +60%，滿 100% 提升 1 點。"],
 ["variety","綜藝即興課","能力道具",18000,4,5,0,0,"綜藝 經驗 +60%，滿 100% 提升 1 點。"],
 ["charm","造型顧問券","能力道具",22000,5,5,0,0,"魅力 經驗 +60%，滿 100% 提升 1 點。"],
 ["writing","創作素材庫","能力道具",20000,6,5,0,0,"創作 經驗 +60%，滿 100% 提升 1 點。"],
 ["fitness","體能教練課","能力道具",18000,7,5,0,0,"體能 經驗 +60%，滿 100% 提升 1 點。"],
 ["spa","恢復療程","恢復道具",14000,-1,35,0,0,"疲勞 −35，心情 +10。"],
 ["letter","應援信整理包","恢復道具",8000,-3,18,0,0,"心情 +18。"],
 ["buzz_small","社群曝光券","人氣商品",24000,-4,250,0,0,"使用後粉絲 +250，主職人氣 +100。"],
 ["buzz_press","媒體焦點券","人氣商品",55000,-4,600,0,0,"使用後粉絲 +600，主職人氣 +240。"],
 ["buzz_star","星光熱搜企劃","人氣商品",110000,-4,1200,0,0,"使用後粉絲 +1,200，主職人氣 +480。"],
 ["buzz_global","國際媒體曝光券","人氣商品",220000,-4,2400,0,0,"使用後粉絲 +2,400，主職人氣 +960。"],
 ["social","網紅短影音合作","宣傳活動",38000,-2,2,3,480,"與創作者合作，連續 3 天增加粉絲。"],
 ["brand","潮流品牌聯名","宣傳活動",68000,-2,4,4,850,"推出聯名企劃，持續 4 天並增加公司聲望。"],
 ["ad","商業廣告投放","宣傳活動",55000,-2,1,3,700,"廣告曝光持續 3 天。"],
 ["charity","公益募款演出","宣傳活動",30000,-2,5,3,400,"投入公益宣傳，增加聲望與粉絲。"],
 ["press","媒體專訪企劃","宣傳活動",42000,-2,3,3,560,"安排專訪，提升能見度。"],
 ["festival","跨界音樂節宣傳","宣傳活動",85000,-2,5,5,950,"大型宣傳持續 5 天，適合主力藝人。"]
]
# title, story, choices: [label, cash, fans, mood, fatigue, stat, gain, reputation]
const EVENTS=[
 ["貓咪搶走直播鏡頭","直播開場，公司的吉祥物跳上桌，把主角擠到畫面邊緣。",[["順勢和貓互動",0,220,5,0,-1,0,1],["請助理抱走",0,0,0,0,-1,0,0]]],
 ["雨天改棚","突來的暴雨讓外景停拍，劇組詢問是否租用室內場地。",[["租棚繼續拍", -12000,180,2,5,2,1,1],["延期休息",0,0,5,-12,-1,0,0]]],
 ["粉絲送來巨型蛋糕","蛋糕大到無法進電梯，大家看著奶油逐漸融化。",[["開門分享並合照",0,150,4,0,-1,0,1],["請大樓協助分送",-2000,30,2,0,-1,0,1]]],
 ["忘詞救場","錄音前發現提詞器停住了，音樂已經響起。",[["即興完成",-0,80,-2,5,3,1,1],["重錄一遍",-5000,0,1,4,-1,0,0]]],
 ["路演小插曲","主持人臨時問起新作品的靈感，台下正在錄影。",[["分享創作故事",0,130,3,0,3,1,1],["簡短致謝",0,30,1,0,-1,0,0]]],
 ["神秘外送單","外送員拿來三十杯珍珠奶茶，訂單上寫著『給全宇宙的明星』。",[["請全公司喝", -3500,40,9,-4,-1,0,0],["聯絡店家退回",0,0,0,0,-1,0,0]]],
 ["品牌臨時詢價","有品牌想在本週活動中使用藝人的形象照。",[["接受授權",14000,60,-2,0,-1,0,1],["保留檔期",0,0,3,0,-1,0,0]]],
 ["網路迷因出圈","一段排練花絮被剪成搞笑迷因，討論突然增加。",[["拍續集", -4000,360,4,6,-1,0,1],["保持低調",0,100,0,0,-1,0,0]]],
 ["劇本臨時改詞","導演希望增加一段情緒轉折，藝人需要重新準備。",[["安排加練",-6000,90,1,7,2,2,1],["與導演協調",0,0,3,0,-1,0,0]]],
 ["耳機變成鴨叫","試音耳機突然發出鴨叫聲，錄音室所有人都笑場了。",[["錄下歡樂花絮",0,170,5,0,-1,0,0],["換一副耳機",-1800,0,1,0,-1,0,0]]],
 ["公益邀請","地方團體邀請藝人參與閱讀推廣活動。",[["贊助活動",-9000,140,5,3,-1,0,3],["寄送祝福",0,20,1,0,-1,0,1]]],
 ["跨界合作提案","獨立製作人帶來一份跨界合作企劃，預算有些緊。",[["投資試作",-11000,220,1,5,6,2,2],["留待下次",0,0,0,0,-1,0,0]]],
 ["直播字幕失控","語音辨識把『謝謝大家』打成『謝謝大蝦』。",[["順勢開玩笑",0,190,4,0,3,1,1],["修正字幕",-1200,20,0,0,-1,0,0]]],
 ["通勤延誤","藝人遇到交通延誤，助理詢問是否調整交通方式。",[["安排接駁車",-4500,0,3,-5,-1,0,0],["協調改期",0,0,1,-8,-1,0,0]]],
 ["收到試鏡邀請","選角團隊希望看一段新的試鏡短片。",[["拍攝試鏡",-5500,110,2,5,2,2,1],["婉拒邀請",0,0,1,0,-1,0,0]]],
 ["舞台煙霧太夢幻","煙霧機開得太久，台上的主持人看起來像在雲端。",[["拍成幕後特輯",-2500,200,4,2,-1,0,1],["關閉煙霧機",0,0,0,0,-1,0,0]]],
 ["聲音保養日","藝人聲音有些疲憊，經紀人提議調整休息安排。",[["安排保養",-3500,0,4,-18,0,1,0],["輕量行程",0,0,1,-6,-1,0,0]]],
 ["訪談金句","藝人的一句回答被媒體截取，編輯詢問是否補充背景。",[["發布完整訪談",-2200,160,1,0,-1,0,2],["不追加內容",0,20,0,0,-1,0,0]]],
 ["練習室停電","練習室短暫停電，工作人員正在處理。",[["改為口條練習",0,10,1,0,3,1,0],["提早休息",0,0,4,-12,-1,0,0]]],
 ["粉絲手寫企劃","粉絲團整理了作品心得，希望能收到回覆。",[["錄製感謝影片",-1500,140,6,0,-1,0,2],["寄出電子卡片",0,30,3,0,-1,0,1]]],
 ["行程撞衫","兩位來賓穿了同款外套，造型師提出兩種處理方式。",[["拍雙人穿搭照",-2000,180,3,0,5,1,1],["更換配件",-1000,0,1,0,-1,0,0]]],
 ["錄音室靈感","編曲師想到一段旋律，希望立刻試錄。",[["加錄試作",-5000,130,3,4,6,2,1],["先記下旋律",0,0,1,0,6,1,0]]],
 ["臨時代班","節目來電詢問能否協助一段短訪談。",[["接受代班",9000,100,-2,8,3,1,1],["保留原行程",0,0,2,-4,-1,0,0]]],
 ["攝影棚迷路","藝人跟著指示牌走，竟然走進了道具城堡。",[["拍城堡短片",-1800,200,5,1,-1,0,1],["請人帶路",0,0,0,0,-1,0,0]]],
 ["公益物資整理","合作單位需要協助整理捐贈物資。",[["派人協助",-4500,60,4,5,-1,0,3],["捐贈物資",-2500,0,1,0,-1,0,1]]],
 ["新品試穿","服裝品牌寄來新品，邀請提供穿搭心得。",[["拍穿搭紀錄",-3000,170,2,2,5,1,1],["提供書面意見",0,0,1,0,-1,0,0]]],
 ["音響提前放歌","彩排時音響突然播放尚未公開的試唱。",[["發布預告",-2500,210,1,0,-1,0,1],["請場館停止",0,0,-1,0,-1,0,0]]],
 ["演技課筆記","表演老師分享一套新的角色分析方法。",[["購買進階課程",-7000,0,2,3,2,2,0],["閱讀課堂筆記",0,0,1,0,2,1,0]]],
 ["綜藝遊戲邀請","節目希望藝人參與即興問答環節。",[["接受挑戰",6500,90,2,6,4,1,1],["婉拒",0,0,1,0,-1,0,0]]],
 ["電台深夜連線","電台邀請談談近期的創作與生活。",[["安排連線",4000,90,2,3,3,1,1],["另約時間",0,0,1,0,-1,0,0]]],
 ["攝影師的靈感","攝影師提議拍一組新的宣傳照。",[["拍攝形象照",-6000,160,3,3,5,2,1],["使用現有照片",0,20,0,0,-1,0,0]]],
 ["粉絲應援餐車","應援餐車停在公司門口，數量剛好夠全組吃一輪。",[["拍照致謝",0,100,6,-3,-1,0,1],["請助理致謝",0,10,2,0,-1,0,0]]],
 ["合唱排練邀請","同業邀請進行一段即興合唱交流。",[["參與交流",-3500,110,3,5,0,1,1],["保留體力",0,0,2,-5,-1,0,0]]],
 ["場館設備更新","合作場館願意提供一次優惠的設備體驗。",[["參加體驗",-4000,30,1,2,7,2,0],["留在公司",0,0,1,0,-1,0,0]]],
 ["拍攝地點臨時變更","影視團隊需要重新確認場景與動線。",[["提前勘景",-3500,30,1,4,2,1,1],["由製作組處理",0,0,0,0,-1,0,0]]],
 ["宣傳海報校稿","設計師寄來兩款海報，詢問是否加印。",[["加印宣傳",-4500,150,1,0,-1,0,1],["先用電子版",0,30,0,0,-1,0,0]]],
 ["忘記關濾鏡","視訊會議中，所有人頭上都出現了兔耳朵。",[["留下花絮",0,90,4,0,-1,0,0],["關閉濾鏡",0,0,0,0,-1,0,0]]],
 ["社區音樂教室","社區邀請藝人分享練習心得。",[["提供公益課",-4500,100,4,4,3,1,3],["寄送教材", -1500,20,1,0,-1,0,1]]],
 ["傳錯會議連結","彩排通知的連結把大家帶進了讀書會。",[["道歉並重新開會",0,0,0,2,-1,0,0],["分享有趣花絮",0,100,3,0,-1,0,0]]],
 ["品牌續約詢問","合作窗口詢問是否願意延伸原本的企劃。",[["接受延伸合作",10000,100,1,4,-1,0,2],["婉拒",0,0,2,0,-1,0,0]]],
 ["休息室香氛","休息室的新香氛讓大家精神一振。",[["安排短暫休息",0,0,5,-8,-1,0,0],["繼續排練",0,0,0,3,7,1,0]]],
["合約付款延遲","合作方通知款項延後，財務詢問是否先動用營運準備金。",[["支付協調費",-4500,0,1,-2,-1,0,0],["等待對帳",0,0,-3,2,-1,0,-1]]],
 ["排練器材損壞","排練時燈架故障，工作人員需要安排備品。",[["租用備品",-8500,0,1,2,-1,0,0],["縮減彩排",0,-45,-3,5,-1,0,-1]]],
 ["粉絲質疑宣傳","部分粉絲認為宣傳內容不夠清楚，社群編輯建議回應。",[["補充完整說明",-3200,35,1,2,3,1,1],["先觀察",0,-90,-3,0,-1,0,-1]]],
 ["票券系統塞車","活動報名頁面突然無法開啟，現場工作人員正在疏導。",[["加開客服",-6000,40,0,4,-1,0,1],["延後開放",0,-55,-2,2,-1,0,-1]]],
 ["錄音版本混淆","錄音師發現兩個版本標示相同，需要決定如何處理。",[["重新比對",-2800,0,-1,3,6,1,0],["延後交件",0,-20,-3,0,-1,0,-1]]],
 ["吉祥物試鏡","吉祥物穿著一套過大的星星服，堅持要試鏡主角。",[["拍一段趣味花絮",-1000,180,5,2,-1,0,1],["請牠去休息",0,0,2,-4,-1,0,0]]],
 ["主持提詞卡倒拿","彩排時提詞卡被倒著拿，大家卻演得十分自然。",[["重拍正確版本",0,0,1,3,3,1,0],["保留幕後花絮",0,120,4,0,-1,0,1]]],
 ["公益帳目複核","公益活動結束後，合作單位希望共同核對支出明細。",[["安排公開說明",-2500,15,1,2,-1,0,3],["先完成內部核對",0,0,0,2,-1,0,0]]],
 ["代言排程衝突","品牌拍攝與排練時間重疊，製作人需要協調。",[["改租晚間棚",-7000,45,-1,6,-1,0,1],["調整宣傳日期",0,-30,1,-4,-1,0,0]]],
 ["觀眾點錯歌","現場觀眾喊出完全不同的歌曲名稱，樂手看著藝人等待指示。",[["即興改編",0,95,3,5,6,1,1],["幽默解釋",0,30,2,0,-1,0,0]]],
 ["試映口碑不佳","試映觀眾認為宣傳與內容落差太大。",[["調整宣傳",-6000,0,1,3,-1,0,1],["照原計畫上映",0,-120,-4,2,-1,0,-2]]],
 ["製作費超支","器材租金超出預算，財務要求今天決定。",[["追加預算",-14000,0,0,0,-1,0,0],["縮減場景",0,-40,-3,4,-1,0,-1]]],
 ["彩排受傷休養","藝人在彩排後扭傷腳踝，需要調整安排。",[["安排物理治療",-7500,0,2,-20,-1,0,0],["請製作組延期",0,-30,-2,-10,-1,0,-1]]],
 ["網路誤傳消息","未經證實的消息開始在社群流傳。",[["發布澄清",-4000,0,0,2,-1,0,1],["暫時觀察",0,-100,-3,1,-1,0,-2]]]
]

static func fresh():
    return {"claims":[],"metrics":{},"groups":[],"trainees":{},"inventory":{},"campaigns":[],"boost_day":{},"pending":{},"history":[]}

static func mark(g,key,n=1):
    var m=g.s.meta.metrics
    m[key]=int(m.get(key,0))+n

static func metric(g,key):
    if key=="fans":return g.total_fans()
    if key=="tutorial_claims":return g.s.meta.claims.filter(func(x):return str(x).begins_with("t")).size()
    return int(g.s.meta.metrics.get(key,0))

static func tier_open(g,tier):
    if tier<=0:return true
    if tier==1:return metric(g,"tutorial_claims")>=3
    if tier==2:return g.s.meta.claims.has("s01") and g.s.meta.claims.has("s02")
    return g.s.meta.claims.has("s04") and g.s.meta.claims.has("s05") and g.s.meta.claims.has("s06")

static func task_state(g,t):
    if g.s.meta.claims.has(t[0]):return "claimed"
    if not tier_open(g,t[7]):return "locked"
    return "ready" if metric(g,t[3])>=t[4] else "progress"

static func claim(g,id):
    for t in TASKS:
        if t[0]!=id:continue
        if task_state(g,t)!="ready":return g.fail("任務尚未完成或已領取")
        g.s.meta.claims.append(id)
        g.s.rep+=t[6]
        g.logit("任務獎勵",t[1],t[5])
        return g.good("已領取 "+t[1])
    return g.fail("找不到任務")

static func trainee_reason(g,id):
    var a=g.person(id)
    if a.is_empty() or a.kind!=0:return "請選擇可簽約新人"
    if g.Scout.stage(g,id)==0:return "請先派遣星探"
    if g.own().size()>=g.MAX_PEOPLE:return "公司名額已滿"
    if g.s.meta.trainees.size()>=6:return "練習生名額已滿"
    if g.s.funds<trainee_fee(g,a):return "資金不足"
    return ""

static func trainee_fee(g,a):
    return maxi(5000,int(round(g.price(a)*0.22/100))*100)

static func enroll(g,id):
    var why=trainee_reason(g,id)
    if why!="":return g.fail(why)
    var a=g.person(id)
    var fee=trainee_fee(g,a)
    a["former"]=a.agency
    a.agency=g.s.founder.company
    a.kind=3
    g.Seasons.track_member(g,id)
    g.Scout.forget(g,id)
    a.last="練習生加入"
    g.s.meta.trainees[id]={"sessions":0,"joined":g.s.day}
    g.logit("練習生",g.label(a)+" 以培訓合約加入",-fee)
    mark(g,"trainees")
    return g.good("已簽下練習生 "+g.label(a))

static func graduation_reason(g,id):
    if not g.s.meta.trainees.has(id):return "此人不是練習生"
    var a=g.person(id)
    if g.s.meta.trainees[id].sessions<3:return "需完成至少 3 次培訓"
    if g.score(a,a.role)<40:return "主職綜合能力需達 40"
    if g.s.funds<15000:return "需要 $15,000 出道製作費"
    return ""

static func graduate(g,id):
    var why=graduation_reason(g,id)
    if why!="":return g.fail(why)
    var a=g.person(id)
    g.s.meta.trainees.erase(id)
    a.last="正式出道"
    g.logit("練習生出道",g.label(a)+" 完成培訓", -15000)
    mark(g,"graduated")
    return g.good(g.label(a)+" 已正式出道")

static func on_train(g,id):
    if g.s.meta.trainees.has(id):g.s.meta.trainees[id].sessions+=1

static func item(id):
    for d in SHOP:
        if d[0]==id:return d
    return []

static func buy(g,id):
    var d=item(id)
    if d.is_empty():return g.fail("找不到商品")
    if d[4]==-2:return g.fail("請先選擇宣傳對象")
    if g.s.funds<d[3]:return g.fail("資金不足")
    var inv=g.s.meta.inventory
    if int(inv.get(id,0))>=99:return g.fail("此道具已達 99 件")
    inv[id]=int(inv.get(id,0))+1
    g.logit("商店購買",d[1],-d[3])
    mark(g,"purchases")
    return g.good("已購入 "+d[1])

static func use_item(g,id,who):
    var d=item(id)
    var a=g.person(who)
    if d.is_empty() or d[4]==-2 or a.is_empty() or a.kind!=3:return g.fail("請選擇有效道具與藝人")
    if g.Schedule.occupied(g,who):return g.fail("藝人已有練習或工作排程")
    var inv=g.s.meta.inventory
    if int(inv.get(id,0))<=0:return g.fail("背包沒有此道具")
    if int(g.s.meta.boost_day.get(who,0))==g.s.day:return g.fail("今天已使用過道具")
    var growth={"levels":0,"xp":0}
    if d[4]>=0:
        if a.stats[d[4]]>=g.Talent.cap(a,int(d[4])):return g.fail("能力已達上限")
        growth=g.gain_skill(a,int(d[4]),int(d[5])*12)
    elif d[4]==-4:
        a.fans+=int(d[5])
        a.fame[int(a.role)]+=int(d[5])*2/5
    elif d[4]==-1:
        a.fatigue=maxi(0,a.fatigue-d[5])
        a.mood=mini(100,a.mood+10)
    else:a.mood=mini(100,a.mood+d[5])
    inv[id]-=1
    g.s.meta.boost_day[who]=g.s.day
    g.logit("使用道具",g.label(a)+" 使用 "+d[1],0)
    var detail=""
    if d[4]>=0:detail=" · "+g.SKILLS[d[4]]+" 經驗 +"+str(growth.xp)+"%"+("，能力 +"+str(growth.levels) if growth.levels>0 else "")
    if d[4]==-4:detail=" · 粉絲 +"+str(d[5])+"，主職人氣 +"+str(int(d[5])*2/5)
    return g.good("已對 "+g.label(a)+" 使用 "+d[1]+detail)

static func launch(g,id,who):
    var d=item(id)
    var a=g.person(who)
    if d.is_empty() or d[4]!=-2 or a.is_empty() or a.kind!=3 or g.s.meta.trainees.has(who):return g.fail("請選擇已出道藝人")
    if g.s.funds<d[3]:return g.fail("資金不足")
    for c in g.s.meta.campaigns:
        if c.who==who and c.id==id and c.end>g.s.day:return g.fail("相同活動仍在進行")
    if g.s.meta.campaigns.size()>=12:return g.fail("同時最多 12 個宣傳活動")
    g.s.meta.campaigns.append({"id":id,"who":who,"end":g.s.day+int(d[6])})
    g.s.rep+=int(d[5])
    g.logit("宣傳啟動",g.label(a)+" × "+d[1],-d[3])
    mark(g,"purchases")
    mark(g,"campaigns")
    return g.good("已啟動 "+d[1])

static func candidates(g):
    return g.own().filter(func(a):return (a.role==0 or a.sub==0) and not g.s.meta.trainees.has(a.id))

static func create_group(g,name,members):
    name=str(name).strip_edges()
    if name.length()<2 or name.length()>16:return g.fail("團名需為 2 至 16 個字")
    if g.s.meta.groups.size()>=4:return g.fail("最多成立 4 團")
    if members.size()<2 or members.size()>10:return g.fail("請選 2 至 10 位歌手")
    for group in g.s.meta.groups:
        if group.name==name:return g.fail("團名已使用")
    var eligible=candidates(g).map(func(a):return a.id)
    var seen={}
    for id in members:
        if not eligible.has(id) or seen.has(id):return g.fail("成員不符資格或重複")
        seen[id]=true
        for group in g.s.meta.groups:
            if group.members.has(id):return g.fail("成員已加入其他團體")
    if g.s.funds<25000:return g.fail("成立費用 $25,000")
    g.s.meta.groups.append({"name":name,"members":members.duplicate(),"cohesion":20,"shows":0,"fans":0})
    g.Press.offer(g,1,name,members)
    g.logit("團體成立",name+" 正式成立",-25000)
    return g.good(name+" 已成立")

static func update_group(g,index,members):
    if index<0 or index>=g.s.meta.groups.size():return g.fail("找不到團體")
    var group=g.s.meta.groups[index]
    if g.Projects.draft_group(g,group.name):return g.fail("團體有製作中的音樂企劃")
    if g.s.press.any(func(o):return o.kind==1 and o.title==group.name and o.status=="booked"):return g.fail("團體發布會進行中")
    if members.size()<2 or members.size()>10:return g.fail("請選 2 至 10 位歌手")
    if g.s.clock.active.any(func(j):return j.group==group.name) or g.s.clock.training.any(func(t):return t.group==group.name):
        return g.fail("團體有進行中的行程")
    var eligible=candidates(g).map(func(a):return a.id)
    var seen={}
    for id in members:
        if not id in eligible or seen.has(id):return g.fail("成員不符資格或重複")
        seen[id]=true
        for other in g.s.meta.groups:
            if other.name!=group.name and id in other.members:return g.fail("成員已加入其他團體")
    var changed=group.members.filter(func(id):return not id in members)
    changed.append_array(members.filter(func(id):return not id in group.members))
    for id in changed:
        if g.Schedule.occupied(g,id):return g.fail("異動成員目前有排程")
    if changed.is_empty():return g.good("團體名單未變更")
    group.members=members.duplicate()
    for o in g.s.press:
        if o.kind==1 and o.title==group.name and o.status=="open":o.members=members.duplicate()
    group.cohesion=maxi(0,int(group.cohesion)-5)
    if group.has("chem"):
        for k in Business.CHEM:group.chem[k]=maxi(0,int(group.chem[k])-5)
    g.logit("團體成員異動",group.name+" · "+str(members.size())+" 人",0)
    return g.good("已更新團體成員")

static func group_reason(g,index,action):
    if index<0 or index>=g.s.meta.groups.size():return "請先成立團體"
    var group=g.s.meta.groups[index]
    for id in group.members:
        var why=g.reason(g.person(id),"job")
        if why!="":return g.label(g.person(id))+" 目前無法安排行程"
    if action=="practice" and g.person(group.members[0]).used==g.s.day:return "今天已排練"
    if action=="practice" and not g.settling and g.s.funds<12000:return "需要 $12,000 排練費"
    if action=="practice" and Business.chemistry(group).values().all(func(n):return n>=100):return "默契已滿"
    return ""

static func group_signing(size):
    return roundi((38000+size*12000)*0.35)

static func group_action(g,index,practice,contract={}):
    if practice and not g.settling:
        var why=group_reason(g,index,"practice")
        if why!="":return g.fail(why)
        var members=g.s.meta.groups[index].members
        for id in members:
            if g.person(id).used==g.s.day:return g.fail("今天已有行程")
        return g.Schedule.train(g,members,[0,1,5][clampi(int(contract.get("focus",0)),0,2)],g.s.meta.groups[index].name,int(contract.get("focus",0)))
    if not g.settling and index>=0 and index<g.s.meta.groups.size():
        for id in g.s.meta.groups[index].members:
            if g.person(id).used==g.s.day:return g.fail("今天已有行程")
    var why=group_reason(g,index,"practice" if practice else "show")
    if why!="":return g.fail(why)
    var group=g.s.meta.groups[index]
    var sum=0
    var focus=clampi(int(contract.get("focus",0)),0,2)
    for id in group.members:
        var a=g.person(id)
        sum+=g.score(a,0)
        a.used=g.s.day-1 if practice or g.settling else g.s.day
        a.place=2 if practice else 5
        a.last="團體排練" if practice else "團體演出"
        a.fatigue=mini(100,a.fatigue+(15 if practice else 25))
        a.mood=mini(100,a.mood+2)
        a.xp[0]+=5 if practice else 18
        if practice:
            g.gain_skill(a,[0,1,5][focus],18)
        else:
            g.gain_skill(a,0,24)
            g.gain_skill(a,1,12)
    if practice:
        for id in group.members:
            g.person(id).training_count+=1
            g.Talent.professional_gain(g.person(id),5)
        Business.improve(group,focus,12)
        g.logit("團體排練完成",group.name+" · "+Business.FOCUS[focus]+" 默契提升",0)
        mark(g,"trained")
        return g.good("團體排練完成，默契 +12")
    var avg=sum/float(group.members.size())
    var review=clampi(roundi(avg*0.75+group.cohesion*0.25+g.roll(8)),10,100)
    var signing=int(contract.get("signing",group_signing(group.members.size())))
    var royalty=roundi((38000+group.members.size()*12000)*0.85*pow(review/100.0,1.5))
    var gross=signing+royalty
    var settlement=royalty if contract.has("signing") else gross
    var fans=roundi(review*group.members.size()*3)
    group.shows+=1
    group.fans+=fans
    Business.improve(group,2,4)
    for id in group.members:
        var a=g.person(id)
        var share=int(fans/group.members.size())
        a.fans+=share
        a.fame[0]+=share
        a.credits[0]+=1
        a.earned+=int(gross/group.members.size())
        a.works.push_front({"ok":true,"id":id,"name":g.label(a),"msg":"團體演出《"+group.name+"》","day":g.s.day,"role":0,"partner":"","guest":group.name,"gross":gross,"fee":0,"pay":int(gross/group.members.size()),"fans":share,"score":review})
        Archive.record(g,id,a.works[0])
        if a.works.size()>64:a.works.pop_back()
    g.s.rep+=maxi(2,review/15)
    g.logit("團體演出結算",group.name+" 評價 "+str(review),settlement)
    mark(g,"group_shows")
    mark(g,"jobs")
    return {"ok":true,"msg":group.name+" 演出完成","score":review,"gross":gross,"signing":signing,"royalty":royalty,"settlement":settlement,"fans":fans,"members":group.members.duplicate(),"name":group.name}

static func disband(g,index):
    if index<0 or index>=g.s.meta.groups.size():return g.fail("找不到團體")
    var name=g.s.meta.groups[index].name
    if g.Projects.draft_group(g,name):return g.fail("團體有製作中的音樂企劃")
    for j in g.s.clock.active:
        if j.group==name:return g.fail("團體工作進行中，無法解散")
    for t in g.s.clock.get("training",[]):
        if t.group==name:return g.fail("團體排練進行中，無法解散")
    if g.s.press.any(func(o):return o.kind==1 and o.title==name and o.status=="booked"):return g.fail("團體發布會進行中")
    for o in g.s.press:
        if o.kind==1 and o.title==name and o.status=="open":o.status="skipped"
    g.s.meta.groups.remove_at(index)
    g.logit("團體解散",name,0)
    return g.good(name+" 已解散")

static func tick(g):
    mark(g,"days")
    var m=g.s.meta
    var active=[]
    for c in m.campaigns:
        var d=item(c.id)
        var a=g.person(c.who)
        if not a.is_empty() and not d.is_empty() and g.s.day<=c.end:
            a.fans+=int(d[7])
            g.logit("宣傳成效",g.label(a)+" · "+d[1]+"  粉絲 +"+str(d[7]),0)
            if g.s.day<c.end:active.append(c)
    m.campaigns=active
static func event_shift(g):
    var m=g.s.meta
    if not m.pending.is_empty() or g.own().is_empty():return
    if g.roll(100)>=22:return
    var negative=[1,3,8,13,18,26,41,42,43,44,48,50,51,52,53]
    var event_index=g.roll(EVENTS.size())
    if g.roll(100)<48:event_index=negative[g.roll(negative.size())]
    var a=g.own()[g.roll(g.own().size())]
    m.pending={"index":event_index,"who":a.id,"day":g.s.day,"shift":int(g.s.clock.tick)%3}

const EVENT_FALLBACK=["暫緩處理",0,0,-4,0,-1,0,-1]
static func event_options(g,index):
    var choices=EVENTS[index][2].duplicate()
    if choices.all(func(o):return int(o[1])<0 and g.s.funds < -int(o[1])):
        choices.append(EVENT_FALLBACK)
    return choices

static func resolve(g,choice):
    var m=g.s.meta
    if m.pending.is_empty():return g.fail("目前沒有待處理事件")
    var e=EVENTS[int(m.pending.index)]
    var choices=event_options(g,int(m.pending.index))
    if choice<0 or choice>=choices.size():return g.fail("無效選項")
    var o=choices[choice]
    var a=g.person(m.pending.who)
    if a.is_empty():return g.fail("事件人物不存在")
    if o[1]<0 and g.s.funds < -o[1]:return g.fail("資金不足")
    a.fans= maxi(0,a.fans+int(o[2]))
    a.mood=clampi(a.mood+int(o[3]),0,100)
    a.fatigue=clampi(a.fatigue+int(o[4]),0,100)
    if o[5]>=0:g.gain_skill(a,int(o[5]),maxi(0,int(o[6]))*12)
    g.s.rep=maxi(0,g.s.rep+int(o[7]))
    m.history.push_front({"day":g.s.day,"index":m.pending.index,"who":a.id,"choice":choice})
    if m.history.size()>100:m.history.pop_back()
    m.pending={}
    g.logit("隨機事件",e[0]+" · "+o[0],int(o[1]))
    mark(g,"events")
    return g.good("事件已處理")

static func valid(m,g,x):
    if not m is Dictionary:return false
    for k in ["claims","groups","campaigns","history"]:
        if not m.get(k) is Array:return false
    for k in ["metrics","trainees","inventory","boost_day","pending"]:
        if not m.get(k) is Dictionary:return false
    if m.claims.size()>TASKS.size() or m.groups.size()>4 or m.campaigns.size()>12 or m.history.size()>100 or m.trainees.size()>6:return false
    var task_ids=TASKS.map(func(t):return t[0])
    var seen={}
    for id in m.claims:
        if not id in task_ids or seen.has(id):return false
        seen[id]=true
    for k in m.metrics:
        if not g.bounded(m.metrics[k],0,100000000000):return false
    var people=x.people
    for id in m.trainees:
        var t=m.trainees[id]
        if not people.has(id) or people[id].kind!=3 or not t is Dictionary or not g.bounded(t.get("sessions"),0,1000000) or not g.bounded(t.get("joined"),1,1000000):return false
    var used={}
    for group in m.groups:
        if not group is Dictionary or not group.get("name") is String or group.name.length()>16 or not group.get("members") is Array:return false
        if group.members.size()<2 or group.members.size()>10 or not g.bounded(group.get("cohesion"),0,100) or not g.bounded(group.get("shows"),0,100000000) or not g.bounded(group.get("fans"),0,100000000000):return false
        for id in group.members:
            if not people.has(id) or people[id].kind!=3 or (people[id].role!=0 and people[id].sub!=0) or m.trainees.has(id) or used.has(id):return false
            used[id]=true
        if group.has("chem"):
            if not group.chem is Dictionary:return false
            for k in Business.CHEM:
                if not g.bounded(group.chem.get(k),0,100):return false
    for id in m.inventory:
        if item(id).is_empty() or not g.bounded(m.inventory[id],0,99):return false
    for c in m.campaigns:
        if not c is Dictionary or item(c.get("id","")).is_empty() or item(c.id)[4]!=-2 or not people.has(c.get("who","")) or not g.bounded(c.get("end"),1,1000000):return false
    for id in m.boost_day:
        if not people.has(id) or not g.bounded(m.boost_day[id],0,1000000):return false
    if not m.pending.is_empty():
        if not g.bounded(m.pending.get("index"),0,EVENTS.size()-1) or not people.has(m.pending.get("who","")) or not g.bounded(m.pending.get("day"),1,1000000):return false
    for h in m.history:
        if not h is Dictionary or not g.bounded(h.get("index"),0,EVENTS.size()-1) or not people.has(h.get("who","")) or not g.bounded(h.get("day"),1,1000000) or not g.bounded(h.get("choice"),0,2):return false
    return true

static func legacy_metrics(x):
    var m=fresh()
    if x.get("day") is int or x.get("day") is float:m.metrics["days"]=maxi(0,int(x.day)-1)
    if not x.get("log") is Array:return m
    var jobs=[]
    for row in [["小型駐唱","夏夜音樂祭","星光演唱會"],["電影客串","院線片配角","年度大片主演"],["短劇試鏡","影集常駐","黃金檔主演"],["商場主持","綜藝代班","年度盛典主持"]]:
        jobs.append_array(row)
    for entry in x.log:
        if not entry is Dictionary:continue
        var kind=entry.get("type","")
        var key=""
        if kind=="簽約":key="signed"
        elif kind=="培訓":key="trained"
        elif kind in jobs:key="jobs"
        elif kind in ["合作單曲","電影聯演","影集共演","雙人主持"]:
            m.metrics["jobs"]=int(m.metrics.get("jobs",0))+1
            key="joint"
        if key!="":m.metrics[key]=int(m.metrics.get(key,0))+1
    return m

static func group_rest(g,index):
    if index<0 or index>=g.s.meta.groups.size():return g.fail("請先成立團體")
    var group=g.s.meta.groups[index]
    var tick=int(g.s.clock.tick)
    var end=tick+3-tick%3
    for id in group.members:
        if g.reason(g.person(id),"rest")!="" or g.Showbiz.conflict(g,id,tick,end):return g.fail("團員已有行程")
    g.s.clock.training.append({"members":group.members.duplicate(),"skill":0,"group":group.name,"rest":true,"start":tick,"end":end})
    g.logit("團體休息",group.name+" 全員休息",0)
    return g.good("已安排全團休息")
