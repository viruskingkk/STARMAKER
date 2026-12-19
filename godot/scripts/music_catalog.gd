extends RefCounted
const NAMES=["月光把我靜音","你的已讀像副歌","便利商店的星星","失戀請按重播","凌晨三點的烏龍茶","銀河系已讀不回","雨傘忘在副歌裡","今天也想當主唱","冰箱裡的情歌","最後一班月球車","隔壁的貓在和聲","把夏天調成靜音","海風替你回信","秋天的耳機","沒有寄出的旋律","晚安之前再唱一次","一百種晚霞","車站最後一首歌","把雨唱成晴天","凌晨的空房間","月台上的星光","日出前的我們","慢慢靠近地平線","重播你的名字","把月亮寄回家","霓虹倒影","公車站的銀河","星期一的彩虹","雲端散步","耳機裡的遠方","海鹽與咖啡","燈塔沒有睡"]
const STYLES=["流行","抒情","電子","爵士"]
static func label(i):
    return NAMES[i]+" · "+STYLES[[0,1,2,3,0,1,2,3,2,0,3,1,0,2,1,3,1,0,2,3,0,1,2,3,0,2,1,3,2,1,3,0][i]] if i>=0 and i<NAMES.size() else ""
static func stream(i):
    return load("res://audio/songs/song_%02d.ogg"%clampi(i,0,NAMES.size()-1))

# A work keeps its track IDs in the archive so future catalog additions do not change playback.
static func index_for(title):
    var text=str(title)
    for i in NAMES.size():
        if text.contains(NAMES[i]):return i
    return posmod(hash(text),NAMES.size())

static func tracks_for(title,album=false):
    var first=index_for(title)
    if album and not str(title).contains(NAMES[first]):
        first=posmod(hash(str(title)),NAMES.size())
    return [first,(first+7)%NAMES.size()] if album else [first]
