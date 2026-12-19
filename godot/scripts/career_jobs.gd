extends RefCounted
# The first three indices retain v0.7 bookings and save compatibility.
const NAMES=[
 ["單曲錄製委託","專輯製作委託","本地演唱會","全台巡迴演唱會","亞洲巡迴演唱會","全球巡迴演唱會","全球體育場巡演"],
 ["電影客串","院線片配角","年度大片主演","院線電影主演","跨國合製電影","國際影展主演","全球大片主演"],
 ["短劇試鏡","影集常駐","黃金檔主演","長篇影集主演","亞洲串流影集","國際串流影集","全球旗艦影集"],
 ["棚內短節目","綜藝節目企劃","年度盛典主持","全台巡演主持","亞洲頒獎典禮","國際頒獎典禮","全球直播盛典"]
]
const DESCRIPTIONS=[
 ["接受外部單曲製作通告。","參與外部專輯製作。自主發表請至企劃中心。","在本地舞台演出，建立現場口碑。","跨城市巡演，檔期與曝光同步增加。","跨亞洲城市演出，需累積職涯知名度。","多洲巡演，長期占用檔期。","大型體育場巡演，適合國際級歌手。"],
 ["短場次演出，建立第一批電影作品。","參與院線電影配角拍攝。","年度製作的高曝光主演通告。","擔任院線長片核心角色。","參與跨國團隊製作的電影。","主演具影展曝光機會的藝術電影。","大規模國際製作的商業大片。"],
 ["短篇戲劇試鏡與演出。","參與多集影集拍攝。","擔任黃金時段的主要角色。","長篇影集需持續進組拍攝。","亞洲串流平台跨國製作。","國際串流影集主要角色。","全球旗艦影集的長期拍攝。"],
 ["短篇棚內節目與訪談。","參與綜藝企劃與棚內錄影。","主持年度大型盛典。","跨城市的現場節目活動。","主持亞洲藝能頒獎典禮。","主持國際級頒獎典禮。","主持全球同步直播盛典。"]
]
const ABILITY=[0,50,70,55,60,65,70]
const FAME=[0,0,0,2000,6000,14000,30000]
const PAY=[23500,52500,128000,180000,260000,380000,560000]
const DAYS=[
 [1,4,2,7,14,25,40],
 [2,6,12,14,21,30,45],
 [1,6,10,18,21,30,45],
 [1,3,7,10,14,21,30]
]
# Distinct project names for the larger commissions, rotated by completed credits.
const PROJECTS=[
 [["萬象巡光","城市回聲"],["星海航線","無界聲場"],["世界之聲","遠方來信"],["萬星體育場","燃亮地平線"]],
 [["浮光之城","海岸來客"],["跨海之約","兩座山之間"],["第七封信","逆光旅館"],["極光邊境","零時航班"]],
 [["長街的日子","暮色相逢"],["季風來時","海峽之間"],["時間旅店","冬日來信"],["群星之下","最後的花園"]],
 [["城市開麥","週末上路"],["亞洲星光夜","海港之夜"],["世界舞台獎","國際星光禮"],["全球開幕夜","星際直播夜"]]
]
static func project(role,tier,credits):
    if tier<3:return ""
    var options=PROJECTS[role][tier-3]
    return "《"+str(options[int(credits)%options.size()])+"》"
static func valid(role,tier):
    return role>=0 and role<4 and tier>=0 and tier<7
static func fame(a,role):
    # Career-specific recognition plus a small share of general audience reach.
    return int(a.fame[role])+int(a.fans/10.0)

# Contract advances are guaranteed. The remaining royalty depends on actual results.
static func signing(tier,joint=false):
    return int(round((61000 if joint else PAY[tier])*0.35/100.0))*100

static func metric_spec(role,tier):
    if role==0:
        if tier==0:return ["串流播放", "次", 180000]
        if tier==1:return ["專輯銷量", "張", 18000]
        return ["演唱會入場", "人次", [0,0,1200,9000,28000,85000,180000][tier]]
    if role==1:return ["電影票房", "元", [1500000,8000000,25000000,60000000,120000000,180000000,350000000][tier]]
    if role==2:return ["影集收視率", "%", [1.2,2.1,3.2,4.0,5.5,7.0,9.0][tier]]
    return ["節目收視率", "%", [1.0,1.8,2.6,3.5,4.8,6.0,8.0][tier]]

static func outcome(role,tier,review,roll_value,joint=false):
    var spec=metric_spec(role,tier)
    var ratio=clampf(0.42+review/125.0+roll_value*0.012,0.4,1.35)
    var value=snappedf(spec[2]*ratio,0.1) if spec[1]=="%" else roundi(spec[2]*ratio)
    var royalty=roundi((61000 if joint else PAY[tier])*0.85*pow(clampf(value/float(spec[2]),0.4,1.35),1.5))
    return {"metric_name":spec[0],"metric_unit":spec[1],"metric_value":value,"royalty":royalty}
