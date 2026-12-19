extends Control
var points=[]
func _ready():
    mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw():
    var rect=Rect2(1,1,size.x-2,size.y-2)
    for i in 5:
        var y=rect.position.y+rect.size.y*i/4.0
        draw_line(Vector2(1,y),Vector2(size.x-1,y),Color("554463"),1)
    if points.is_empty():return
    var lo=float(points[0].value)
    var hi=lo
    for p in points:
        lo=minf(lo,float(p.value))
        hi=maxf(hi,float(p.value))
    var first=float(points[0].day)
    var span=maxf(1,float(points.back().day)-first)
    var range=maxf(1,hi-lo)
    var prev=Vector2.ZERO
    for i in points.size():
        var p=points[i]
        var pos=Vector2(5+(float(p.day)-first)/span*(size.x-10),size.y-5-(float(p.value)-lo)/range*(size.y-10))
        if i>0:draw_line(prev,pos,Color("83dfd1"),3,true)
        draw_circle(pos,3,Color("f7d48d"))
        prev=pos
