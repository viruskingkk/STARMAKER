extends RefCounted
const GENRES=[
 ["流行抒情","電子舞曲","爵士節奏","城市民謠"],
 ["概念專輯","現場專輯","跨界合輯","創作專輯"],
 ["喜劇","愛情劇情","懸疑奇幻","冒險動作"],
 ["職場喜劇","愛情生活","懸疑推理","奇幻冒險"],
 ["訪談談話","生活實境","益智競賽","大型綜藝"]
]
# Category assignments for the original titles, followed by new titles in groups of four.
const TAGS=[
 [0,0,3,0,3,1,0,1,2,1,2,1,3,0,0,0,3,3,0,2,1,0,3,1],
 [0,0,0,2,1,2,3,1,2,3,3,1],
 [0,3,2,0,1,1,2,2,1,0,0,2,3,3,1,2,0,3],
 [0,0,1,2,1,1,3,2,2,0,0,1,3,2],
 [0,3,2,3,1,1,3,1,3,0,2,0,0,3]
]
static func genre(type,index):
    if index<TAGS[type].size():return TAGS[type][index]
    return (index-TAGS[type].size())%4
static func titles(type,pool,category):
    var out=[]
    for i in pool.size():
        if genre(type,i)==category:out.append(pool[i])
    return out
