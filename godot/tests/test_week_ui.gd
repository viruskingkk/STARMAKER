extends SceneTree
const Main=preload("res://scenes/main.tscn")
const Planner=preload("res://scripts/day_planner.gd")
var errors=0
var tests=0
var ui
func check(ok,label):
    tests+=1
    if not ok:
        push_error("FAIL "+label)
        errors+=1
func click(x,y):
    await process_frame
    var pos=Vector2(x,y)
    var motion=InputEventMouseMotion.new()
    motion.position=pos
    root.push_input(motion,true)
    for down in [true,false]:
        var event=InputEventMouseButton.new()
        event.position=pos
        event.button_index=MOUSE_BUTTON_LEFT
        event.pressed=down
        root.push_input(event,true)
    await process_frame

func modal_layout(label):
    await process_frame
    var modal=ui.ui.get_child(-1)
    var rects=[]
    for b in modal.find_children("*","BaseButton",true,false):
        var r=b.get_global_rect()
        check(Rect2(0,0,1601,901).encloses(r),label+" offscreen "+str(r))
        for other in rects:
            if r.intersection(other).get_area()>90:check(false,label+" overlap "+str(r)+" "+str(other))
        rects.append(r)
    check(rects.size()>0,label+" buttons")
func _initialize():call_deferred("run")
func run():
    ui=Main.instantiate()
    root.add_child(ui)
    await process_frame
    ui.qa_mode=true
    ui.flow=""
    ui.overlay=""
    var g=ui.model
    g.reset()
    ui.goto(ui.DESK)
    var id=g.own()[0].id
    await click(1212,150)
    check(ui.overlay=="week","open calendar")
    await modal_layout("week")
    await click(399,254)
    check(ui.overlay=="slot" and ui.week_id==id and ui.week_day==2,"open grid cell")
    await modal_layout("slot")
    await click(1040,142)
    await click(370,263)
    check(ui.overlay=="week" and g.s.week.days.size()==7,"fill seven mornings")
    await click(399,254)
    await click(1168,729)
    check(ui.overlay=="week" and g.s.week.days.size()==6,"clear single slot")
    await click(1438,81)
    check(ui.overlay=="","close week")
    await click(1217,207)
    check(ui.overlay=="agent","assistant")
    await modal_layout("agent")
    await click(840,450)
    await click(860,740)
    check(ui.overlay=="" and g.s.week.staff.has(id) and g.s.week.staff[id].mode==1,"enable growth")
    await click(1209,207)
    await click(442,740)
    check(ui.overlay=="" and g.s.week.staff.is_empty(),"disable")
    await click(1501,614)
    check(ui.overlay=="pins","pin editor")
    await modal_layout("pins")
    await click(284,320)
    await click(1230,764)
    check(g.s.week.shortcuts[0]==0,"save shortcuts")
    await click(1214,660)
    check(ui.page==2,"shortcut goes to roster")
    ui.go_work(id)
    await click(1086,137)
    check(ui.overlay=="suggest","recommend")
    await modal_layout("recommend")
    await click(682,197)
    check(ui.rec_mode==2,"award priority")
    await click(1285,331)
    check(ui.overlay=="job_detail" and ui.job_options.size()>ui.project_index,"preselected job")
    ui.close_job_detail()
    ui.goto(ui.DESK)
    await click(1437,203)
    check(ui.overlay=="fast","fast forward")
    await modal_layout("fast")
    await click(608,573)
    check(g.s.clock.tick>0 and g.s.clock.tick<=9,"fast forward bounded")
    g.reset()
    g.s.week.yesterday[id]=-1
    ui.goto(ui.DESK)
    await click(1455,148)
    check(ui.overlay=="batch" and ui.repeating,"repeat yesterday")
    await click(942,739)
    check(g.Schedule.activity(g,id).type=="rest","confirm repeat")
    ui.queue_free()
    await process_frame
    await create_timer(.3).timeout
    print("WEEK UI ",tests," checks, ",errors," failures")
    quit(1 if errors else 0)
