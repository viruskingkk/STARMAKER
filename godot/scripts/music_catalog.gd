extends RefCounted
const NAMES=["月光把我靜音","你的已讀像副歌","便利商店的星星","失戀請按重播","凌晨三點的烏龍茶","銀河系已讀不回","雨傘忘在副歌裡","今天也想當主唱","冰箱裡的情歌","最後一班月球車","隔壁的貓在和聲","把夏天調成靜音","海風替你回信","秋天的耳機","沒有寄出的旋律","晚安之前再唱一次","一百種晚霞","車站最後一首歌","把雨唱成晴天","凌晨的空房間"]
const STYLES=["流行","抒情","電子","爵士"]
static func label(i):
    return NAMES[i]+" · "+STYLES[[0,1,2,3,0,1,2,3,2,0,3,1,0,2,1,3,1,0,2,3][i]] if i>=0 and i<NAMES.size() else ""
static func stream(i):
    return load("res://audio/songs/song_%02d.ogg"%clampi(i,0,19))
