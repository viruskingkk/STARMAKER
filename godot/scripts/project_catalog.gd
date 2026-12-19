extends RefCounted
const Production=preload("res://scripts/projects.gd")
# Curated fictional commissions. Each option is a binding contract, not just a preview.
const TITLES=[
 ["月光把我靜音","你的已讀像副歌","便利商店的星星","失戀請按重播","凌晨三點的烏龍茶","銀河系已讀不回","雨傘忘在副歌裡","今天也想當主唱","冰箱裡的情歌","最後一班月球車","隔壁的貓在和聲","把夏天調成靜音"],
 ["我在片場當路人","這班車不去月球","房東是隻外星人","消失的便當盒","逆光的第三封信","海港沒有星期一","全城都在找鑰匙","雨夜便利店","最後一張電影票","我的導演是鄰居","阿嬤的超能力","有鬼請先抽號碼牌"],
 ["隔壁那位又遲到","總裁今天不加班","我們在第九集相遇","房東請回答","戀愛從電梯故障開始","雨停之前別下班","實習生不是外星人","週五的失憶日記","巷口偵探事務所","今天也在等開拍","全班都叫我班長","咖啡涼了才告白"],
 ["今晚誰來接話","主持人不要搶鏡","這題我真的不會","週末不打烊","明星來我家修電腦","廚房裡的秘密","全場笑到忘記廣告","一日總經理又來了","星光請就位","來賓請不要劇透","猜錯就請喝珍奶","我們先進廣告"]
]
const TASKS=[
 [["作詞",5],["作曲",5],["錄製單曲",0],["錄音室配唱",0]],
 [["專輯作詞",5],["專輯作曲",5],["專輯錄音",0],["和聲錄製",0]],
 [["本地現場演唱",0],["不插電演出",0],["音樂節演出",1],["舞台彩排",1]],
 [["巡演演唱",0],["巡演編排",1],["現場和聲",0],["巡演舞台",1]],
 [["亞洲巡演",0],["跨城舞台",1],["巡演特別場",0],["巡演排練",1]],
 [["環球演唱會",0],["全球音樂節",0],["跨洲巡演",1],["國際舞台",0]],
 [["體育場巡演",0],["全球開幕演唱",0],["體育場安可場",0],["世界巡演終場",1]]
]
const FILM_TASKS=[
 [["短場客串",2],["對白演出",2],["動作客串",2],["角色試演",2]],
 [["配角拍攝",2],["情緒演出",2],["對手戲拍攝",2],["配角補拍",2]],
 [["主演拍攝",2],["角色排練",5],["情緒演出",2],["動作拍攝",6]],
 [["長片拍攝",2],["對白排練",3],["動作拍攝",6],["角色演出",2]],
 [["跨國拍攝",2],["角色排練",5],["動作拍攝",6],["對手戲拍攝",2]],
 [["影展電影拍攝",2],["角色研究",5],["情緒演出",2],["對白排練",3]],
 [["大片拍攝",2],["動作拍攝",6],["角色演出",2],["跨國拍攝",2]]
]
const HOST_TASKS=[["棚內主持",3],["綜藝錄影",4],["現場主持",3],["訪談主持",3]]
static func options(role,tier):
    var out=[]
    var pool=TITLES[role].duplicate()
    for title in Production.TITLES[[0,2,3,4][role]]:
        if not pool.has(title):pool.append(title)
    var ordered=[]
    # Preserve the first four indices used by v0.8.6 saved bookings.
    for i in 4:ordered.append(TITLES[role][(tier*3+i)%TITLES[role].size()])
    for title in pool:
        if not ordered.has(title):ordered.append(title)
    for i in ordered.size():
        var n=i%4
        var task=TASKS[tier][n] if role==0 else (HOST_TASKS[n] if role==3 else FILM_TASKS[tier][n])
        if role==2:task=[task[0].replace("長片","長篇").replace("跨國拍攝","跨國影集").replace("大片拍攝","旗艦影集").replace("影展電影","影集"),task[1]]
        if role==3 and tier>=4:task=["盛典主持",3]
        out.append({"title":"《"+ordered[i]+"》","task":task[0],"skill":task[1]})
    return out
static func pick(role,tier,index):
    if role<0 or role>3 or tier<0 or tier>6 or index<0:return {}
    var opts=options(role,tier)
    return opts[index] if index<opts.size() else {}
