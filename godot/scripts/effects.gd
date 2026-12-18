extends Control
var kind=-1
var time=0.0
var step=0.0
func _ready():
    mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(dt):
    time+=dt
    step+=dt
    if step>.033:
        step=0
        queue_redraw()
func _draw():
    var w=size.x
    var h=size.y
    if kind==-2:
        draw_rect(Rect2(0,0,1600,900),Color("171329"))
        for j in 16:
            for k in 8:
                draw_circle(Vector2(j*115+30,k*125+80),1.7,Color("cdb1ff13"))
        return
    if kind==0 or kind==3:
        for i in range(5):
            var x=w*(.125+.19*i)
            var target=x+sin(i*2+time*1.3)*w*.31
            var col=Color("ffc1e960") if i%2==0 else Color("89f7ff40")
            if kind==3:col.a*=.48
            draw_polygon(PackedVector2Array([Vector2(x-7,0),Vector2(x+7,0),Vector2(target+100,h),Vector2(target-100,h)]),PackedColorArray([col,col,Color(col,0.0),Color(col,0.0)]))
    if kind in [1,2]:
        var c=Color("fff1e7ae")
        for x in [26,w-26]:
            for y in [22,h-22]:
                draw_line(Vector2(x,y),Vector2(x+sign(w/2-x)*36,y),c,3)
                draw_line(Vector2(x,y),Vector2(x,y+sign(h/2-y)*36),c,3)
        draw_circle(Vector2(w-58,53),9,Color(1,.23,.33,.65+.33*sin(time*4)))
        if time<.36:
            draw_rect(Rect2(0,0,w,h),Color(1,.96,.95,.78-time*2.16))
    for i in (26 if kind==-1 else 45):
        var x=w*fmod((i*0.61803)+.03+.018*sin(i+time*.7),1)
        var y=h*fposmod((i*.3718)-time*(.036+i*.0005),1.0)
        var r=1.8+3.2*pow(sin(time*1.6+i*2.4),2)
        var alpha=(.5+.47*sin(i*.79+time*2))*(.65 if kind==-1 else .96)
        if kind in [1,2]:alpha*=.16
        var col=Color(1,.91,.72,alpha)
        draw_line(Vector2(x-r,y),Vector2(x+r,y),col,1.4,true)
        draw_line(Vector2(x,y-r*1.3),Vector2(x,y+r*1.3),col,1.35,true)
        draw_circle(Vector2(x,y),r*.45,col)

