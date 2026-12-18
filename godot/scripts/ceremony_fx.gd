extends Control
var t=0.0
var accum=0.0
func _ready():
    mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(dt):
    t+=dt
    accum+=dt
    if accum>.033:
        accum=0
        queue_redraw()
func _draw():
    var w=size.x
    var h=size.y
    for i in 5:
        var x=w*(.1+.2*i)
        var target=w*(.5+.34*sin(t*.85+i*1.7))
        var c=Color("ffd59055") if i%2==0 else Color("a3dfff48")
        draw_polygon(PackedVector2Array([Vector2(x-5,0),Vector2(x+5,0),Vector2(target+65,h),Vector2(target-65,h)]),PackedColorArray([c,c,Color(c,0),Color(c,0)]))
    for i in 58:
        var x=fposmod(i*.61803+sin(t*.6+i)*.025,1.0)*w
        var y=fposmod(i*.3719+t*(.035+(i%5)*.008),1.0)*h
        var c=Color("ffcf83") if i%3==0 else (Color("dbb6ff") if i%3==1 else Color("93e5ff"))
        c.a=.55+.4*sin(t*2+i)
        var r=1.5+(i%4)*.7
        draw_line(Vector2(x-r,y),Vector2(x+r,y),c,1.8,true)
        draw_line(Vector2(x,y-r*1.5),Vector2(x,y+r*1.5),c,1.5,true)
