extends Control
# Merchandise mockups use the selected artist's current portrait.
var product=0
var portraits:Array=[]
var backdrop:Texture2D

func setup(goods:int,faces:Array,base:Texture2D):
    product=goods
    portraits=faces
    backdrop=base
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    queue_redraw()

func panel(r:Rect2,fill:Color,edge:Color,radius:int=12,width:int=3):
    var style=StyleBoxFlat.new()
    style.bg_color=fill
    style.border_color=edge
    style.set_corner_radius_all(radius)
    style.set_border_width_all(width)
    draw_style_box(style,r)

func ellipse(center:Vector2,r:Vector2,c:Color):
    var scale_factor=size/Vector2(512,512)
    draw_set_transform(center*scale_factor,0,r*scale_factor)
    draw_circle(Vector2.ZERO,1,c,true,-1,true)
    draw_set_transform(Vector2.ZERO,0,scale_factor)

func print_face(r:Rect2):
    if portraits.is_empty():return
    draw_texture_rect(portraits[0],r,false)
    draw_rect(r,Color("e8c78e"),false,2,true)

func _draw():
    if backdrop==null:return
    draw_set_transform(Vector2.ZERO,0,size/Vector2(512,512))
    draw_texture_rect(backdrop,Rect2(0,0,512,512),false)
    if portraits.is_empty():return
    var gold=Color("e7bf80")
    var dark=Color("26182e")
    var glass=Color("8561aa")
    match product:
        0:
            print_face(Rect2(248,104,48,48))
        1:
            draw_rect(Rect2(0,0,512,512),dark)
            ellipse(Vector2(260,459),Vector2(174,30),Color("140e20"))
            ellipse(Vector2(256,445),Vector2(159,26),gold)
            ellipse(Vector2(256,439),Vector2(155,24),glass)
            panel(Rect2(111,28,290,399),Color("634b83"),gold,35,5)
            panel(Rect2(125,43,262,366),Color("392745"),Color("cdb0ef"),25,3)
            print_face(Rect2(147,70,218,265))
            draw_line(Vector2(167,363),Vector2(345,363),gold,3,true)
        2:
            draw_rect(Rect2(0,0,512,512),dark)
            draw_set_transform(Vector2(256,255)*size/Vector2(512,512),-0.12,size/Vector2(512,512))
            panel(Rect2(-165,-208,332,423),Color("52385c"),gold,12,4)
            panel(Rect2(-154,-208,320,408),glass,gold,10,3)
            print_face(Rect2(-133,-184,275,306))
            draw_line(Vector2(-98,149),Vector2(108,149),gold,3,true)
            draw_set_transform(Vector2.ZERO,0,size/Vector2(512,512))
        3:
            print_face(Rect2(225,92,61,61))
        4:
            print_face(Rect2(224,151,66,66))
        5:
            draw_rect(Rect2(0,0,512,512),dark)
            draw_set_transform(Vector2(256,256)*size/Vector2(512,512),0.07,size/Vector2(512,512))
            panel(Rect2(-175,-222,350,444),glass,gold,8,4)
            print_face(Rect2(-153,-198,306,335))
            draw_line(Vector2(-92,171),Vector2(110,171),gold,4,true)
            draw_set_transform(Vector2.ZERO,0,size/Vector2(512,512))
    if portraits.size()>1:
        var step=minf(46,440.0/portraits.size())
        var start=(512-step*portraits.size())/2
        for i in portraits.size():
            var r=Rect2(start+i*step,470,step-3,37)
            draw_texture_rect(portraits[i],r,false)
            draw_rect(r,gold,false,1)
