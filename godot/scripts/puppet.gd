extends Control
# Native 2D puppet. Foot placement, hair tips, blinking and props animate separately.
const HAIR=["30243b","704039","d9954e","df7199","3a518c","9c88c2","942f5e"]
const COAT=["bc8bf9","fff0dc","f67c8d","56bdad","8f94ea","484660","ecac50","57aae1"]
const SKIN=["ffdfcb","ffcea8","eaa379","a05b43","703e35"]
const EYE=["622f29","955725","265580","673e86"]
var a={}
var mode="idle"
var t=0.0
var route=0.0
var anchor=0.0
var base_y=0.0
var rate=1.0
var flip=1
var callback=Callable()
var letter=""
var textfont
var ink=Color("281b38")
var white=Color("fff8f3")
var hover=false
var accent=Color("ffdd8c")
var hz=0.0

func _ready():
    mouse_entered.connect(func():hover=true)
    mouse_exited.connect(func():hover=false)
func _gui_input(event):
    if event is InputEventMouseButton and event.pressed and event.button_index==1 and callback.is_valid():
        accept_event()
        callback.call()

func _process(delta):
    t+=delta*rate
    hz+=delta
    if hz<0.032:return
    hz=0
    if route>0:
        var off=sin(t*0.74)
        position.x=anchor+off*route
        flip=1 if cos(t*0.74)>=0 else -1
        position.y=base_y+4.0*cos(t*1.48)
    queue_redraw()

func egg(x,y,rx,ry,col):
    var points=PackedVector2Array()
    for i in 24:points.push_back(Vector2(x+rx*cos(i*TAU/24),y+ry*sin(i*TAU/24)))
    draw_colored_polygon(points,col)
func dot(x,y,r,col):
    draw_circle(Vector2(x,y),r,col,true,-1,true)
func line(x,y,u,v,c,w):
    draw_line(Vector2(x,y),Vector2(u,v),c,w,true)
    dot(u,v,w*.49,c)
    dot(x,y,w*.49,c)
func shape(arr,c):
    var pts=PackedVector2Array()
    for j in range(0,arr.size(),2):pts.push_back(Vector2(arr[j],arr[j+1]))
    draw_colored_polygon(pts,c)
func gem(x,y,r,c):
    shape([x,y-r,x+.25*r,y-r*.26,x+.86*r,y,x+.25*r,y+.26*r,x,y+r,x-.25*r,y+.26*r,x-.86*r,y,x-.25*r,y-.26*r],c)

func _draw():
    if a.is_empty():return
    var h=Color(HAIR[a.color])
    var skin=Color(SKIN[a.skin])
    var coat=Color(COAT[a.outfit])
    var female=a.gender==0
    var hair=a.hair
    var walk=route>0 and abs(cos(t*.74))>.16
    var live=mode!="idle"
    var beat=sin(t*6.0) if live else sin(t*2.4)
    var step=sin(t*10)*int(walk)
    var sway=step*1.7+beat*(3 if live else 0)
    var b=-abs(step)*3.6+beat*(2.3 if live else 1.1)
    var age=int(a.get("age",20))
    var growth=0.92 if age<16 else (0.96 if age<18 else 1.0)
    var v=size.x/120.0*growth
    var floor_offset=size.x/120.0*(1.0-growth)*153.0
    draw_set_transform(Vector2(60*size.x/120.0,floor_offset),0,Vector2(v*flip,v))
    egg(0,153,34,6,Color("210f364d"))
    if hover: egg(0,152,35,5,Color("ffe89699"))
    # Legs, socks, ankle boots
    for side in [-1,1]:
        var xf=side*10+step*side*8
        var yf=146-maxf(0,side*step*9)
        line(side*10,122+b,xf,yf,ink,14)
        line(side*10,120+b,xf,yf,skin if female else coat.darkened(.52),9)
        egg(xf+1,yf+1,9,6,ink)
        egg(xf+1,yf,7,4,Color("533853"))
        line(xf-3,yf-3,xf+2,yf-3,accent,1.8)
    draw_set_transform(Vector2(60*size.x/120.0+sway*.5*v,floor_offset+b*v),0,Vector2(v*flip,v))
    if hair in [2,3,4,5,6,8,10,11]:
        var length=124 if hair in [3,5,8,10] else (111 if hair in [4,6,11] else 102)
        for side in [-1,1]:
            line(33*side,60,38*side+beat*2,length-12,ink,27)
            line(33*side,60,38*side+beat*2,length-14,h.darkened(.17),22)
            if hair in [3,8,10]: egg(32*side+beat*2,104,15,23,h.darkened(.2))
        if hair in [5,6,11]:
            egg(-37,30 if hair==5 else 55,17,28 if hair==5 else 34,h.darkened(.2))
        if hair==10:
            for j in 5:egg(-35-j%2*4,42+j*12,9,11,h if j%2==0 else h.darkened(.15))
    # Articulated arms
    for side in [-1,1]:
        var hand=Vector2(26*side+step*side*6,117-step*side*4)
        if mode=="pop":
            if side==1: hand=Vector2(19,87)
            else:hand=Vector2(-38,81+beat*12)
        if mode=="host":
            if side==1:hand=Vector2(41,89+beat*9)
            else:hand=Vector2(-21,110)
        if mode=="film": hand=Vector2(35*side,101+sin(t*3+side)*11)
        if mode=="dance":hand=Vector2(37*side,78+beat*side*22)
        line(15*side,95,hand.x,hand.y,ink,17)
        line(15*side,95,hand.x,hand.y,coat.darkened(.10),12)
        dot(hand.x,hand.y,7.8,ink)
        dot(hand.x,hand.y,5.7,skin)
        if mode=="pop" and side==1:
            line(hand.x+4,hand.y+11,12,79,ink,6)
            dot(12,79,7,ink)
            dot(12,79,5,Color("d4c7ee"))
    shape([-16,85,16,85,23,128,-23,128],ink)
    shape([-14,87,14,87,19,126,-19,126],coat)
    shape([-11,86,12,86,0,107],white)
    line(0,105,0,125,coat.darkened(.27),2)
    for y in [109,116,122]:dot(4,y,1.9,accent)
    line(-17,118,17,118,ink,3)
    shape([-2,95,-10,91,-11,101,0,98,11,101,10,91,2,95],Color("b34966") if a.outfit!=5 else ink)
    dot(0,96,3.7,accent)
    if female:
        shape([-20,117,20,117,27,132,0,135,-27,132],ink)
        shape([-18,119,18,119,24,129,0,132,-24,129],coat.darkened(.36))
        for x in [-15,-5,5,15]:line(x,120,x*1.15,129,coat,2)
    if mode=="host":
        draw_rect(Rect2(-33,97,25,17),ink)
        gem(-21,105,6,accent)
    # Face and hair
    draw_set_transform(Vector2(60+sway,b+51)*v,(beat*.033 if live else .018*step),Vector2(v*flip,v))
    egg(0,0,47,44,ink)
    egg(0,-1,44.5,41.5,h)
    for side in [-1,1]:
        dot(side*39,15,9,ink)
        dot(side*39,15,7.3,skin)
        dot(side*40,17,4,skin.darkened(.1))
        if hair==4:
            dot(side*36,-28,17,ink)
            dot(side*36,-28,15,h)
            dot(side*39,-34,4,h.lightened(.33))
    egg(0,8,39.5,35,ink)
    egg(0,7,37.5,34,skin)
    egg(0,9,35.2,29.2,skin.lightened(.12))
    for d in [-1,1]:
        var x=d*17+2
        egg(x+d*6,24,7.8,3.8,Color(1,.33,.41,.38))
        for j in 3: line(x+d*(j*3+2),22,x+d*(j*3+1),25,Color("e98783"),1)
        if fmod(t+1.06,3.33)<.14 or (mode=="pop" and d<0 and beat>.45):
            line(x-5,11,x,8,ink,2.6)
            line(x,8,x+5,11,ink,2.6)
        else:
            egg(x,12,9.6,11.4,white)
            egg(x+.5,12,7.7,11,ink)
            egg(x+.5,14,6,8,Color(EYE[a.eyes]))
            egg(x+.6,10,5.8,7.5,ink)
            egg(x+.3,19,4.6,2.3,Color(EYE[a.eyes]).lightened(.4))
            dot(x-2.4,7,3.4,Color.WHITE)
            dot(x+3,13,1.75,Color.WHITE)
            line(x-6,3,x+6,3,ink,3.2)
            if female: line(x+d*6,3,x+d*11,0,ink,2.5)
        line(x-5,-4,x+5,-5,h.darkened(.34),2)
    if live and beat>.05:
        egg(2,29,4,4.3,ink)
        egg(2,31,2.5,1.8,Color("ff8098"))
    else:
        draw_arc(Vector2(2,24),5,.45,2.7,12,Color("883f56"),2,true)
    # Asymmetrical fringe, side locks, highlights
    shape([-44,-5,-39,-21,-14,-37,23,-33,42,-15,42,16,34,10,29,-10,16,-18,3,-12,-21,-13,-34,-6,-37,14,-42,17],h)
    if hair>=12:
        # Eight short styles with distinct silhouettes and fringe shapes.
        match hair:
            12: # textured crop
                shape([-41,-9,-42,-24,-28,-30,-19,-39,-5,-33,7,-42,20,-34,33,-32,41,-16,34,-8,22,-17,12,-8,2,-17,-10,-8,-20,-14,-31,-5],h)
            13: # quiff
                shape([-40,-8,-37,-26,-24,-34,-8,-38,7,-53,24,-45,37,-31,41,-13,26,-20,13,-29,0,-18,-16,-12,-29,-4],h)
            14: # center part
                shape([-42,-4,-37,-24,-21,-37,0,-39,22,-35,39,-22,42,-5,28,-9,12,-17,0,-32,-9,-16,-27,-7],h)
            15: # swept undercut
                shape([-40,-6,-33,-26,-15,-39,8,-43,30,-35,41,-20,34,-12,16,-20,-2,-24,-20,-13],h)
            16: # curls
                for k in 8:
                    dot(-33+k*9,-25-sin(k*.5)*11,11,h.darkened(.12))
                    dot(-33+k*9,-27-sin(k*.5)*11,9,h)
            17: # buzz cut
                shape([-40,-10,-34,-26,-20,-37,4,-40,25,-33,39,-21,40,-9,30,-18,9,-25,-13,-23,-30,-14],h)
                for k in 9:dot(-29+k*7,-25-sin(k*.4)*6,1.3,h.lightened(.3))
            18: # long side fringe
                shape([-42,-8,-32,-31,-9,-41,14,-39,35,-27,42,-8,28,-15,13,-29,0,-10,-18,3,-32,8,-24,-8],h)
            19: # modern slick back
                shape([-40,-7,-35,-26,-17,-39,4,-44,26,-38,39,-22,37,-12,22,-22,7,-28,-10,-24,-28,-12],h)
                for k in 4:line(-23+k*13,-23,-12+k*12,-36,h.lightened(.24),2)
    elif hair==0 or hair==3:
        shape([-29,-22,25,-31,17,-16,8,-6,-6,2,-1,-8,-26,0,-19,-8,-39,1],h)
        line(-2,-22,6,-39,h,8)
        if hair==0:
            shape([-38,-15,-48,-32,-29,-26,-26,-47,-8,-34,4,-51,18,-33,40,-36,36,-16],h)
    elif hair==7:
        shape([-38,-17,-26,-27,26,-27,38,-15,35,0,24,-5,12,-3,0,-5,-12,-3,-26,-5,-38,0],h)
    elif hair in [5,6,8,10,11]:
        shape([-39,-5,-30,-23,-6,-35,24,-31,39,-14,37,10,26,-8,10,-19,-4,-16,-22,-4,-35,7],h)
        if hair in [5,11]:dot(-18,-34,10,h.darkened(.1))
    elif hair==9:
        shape([-42,-9,-38,-27,-21,-31,-10,-42,0,-31,16,-41,27,-28,40,-20,42,-3,29,-10,17,-6,7,-16,-5,-8,-16,-16,-32,-5],h)
    elif hair==1 or hair==4:
        shape([-38,-7,-6,-24,-15,-5,10,-16,19,-6,23,-17,39,2,29,-26,-22,-33],h)
    else:
        shape([-34,-8,-20,-4,-10,-6,-7,-15,-4,-5,14,-5,18,-14,21,-6,34,-10,29,-26,-23,-30],h)
    draw_arc(Vector2(0,0),34,3.72,4.52,18,h.lightened(.25),4.2,true)
    draw_arc(Vector2(0,0),34,4.66,4.88,7,h.lightened(.35),3.6,true)
    for d in [-1,1]:
        line(35*d,-7,38*d,6,h.lightened(.16),2.5)
        if female: gem(42*d,23,4,accent)
    if female:gem(-34,-15,8,accent)
    else:dot(40,22,2.6,accent)
    if mode=="pop":
        line(26,46,11,33,ink,6)
        dot(11,33,7,ink)
        dot(11,33,5,Color("c2abd9"))
        dot(10,31,1.7,white)
    if letter!="" and textfont!=null:
        draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
        var w=maxf(66,textfont.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+21)
        var tag=StyleBoxFlat.new()
        tag.bg_color=Color("201733ea")
        tag.set_corner_radius_all(12)
        tag.border_color=accent if hover else Color("fff6e860")
        tag.set_border_width_all(1)
        draw_style_box(tag,Rect2(size.x/2-w/2,size.y-11,w,25))
        draw_string(textfont,Vector2((size.x-w)/2,size.y+8),letter,HORIZONTAL_ALIGNMENT_CENTER,w,16,accent if hover else white)

