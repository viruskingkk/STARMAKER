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

func require_layout(label):
    var rects=[]
    for b in ui.ui.find_children("*","BaseButton",true,false):
        if not b.is_visible_in_tree():continue
        var r=b.get_global_rect()
        check(Rect2(0,0,1601,901).encloses(r),label+" button offscreen "+str(r))
        for other in rects:
            if r.intersection(other).get_area()>80:check(false,label+" overlap "+str(r)+" "+str(other))
        rects.append(r)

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
    var first=g.own()[0].id
    var second=g.own()[1].id
    var third=g.own()[2].id
    var budget=g.s.funds
    await process_frame
    require_layout("desk")
    await click(686,226)
    check(g.Schedule.activity(g,first).type=="training" and g.s.funds==budget-6000,"train in one click")
    await click(818,333)
    check(g.Schedule.activity(g,second).type=="rest","rest in one click")
    await click(962,430)
    check(ui.page==3 and ui.sel==third,"correct artist from desk")
    require_layout("jobs")
    await click(1111,705)
    check(ui.overlay=="job_detail" and ui.detail_tier==6,"last tier visible without paging")
    ui.close_job_detail()
    await click(553,610)
    check(ui.overlay=="job_detail" and ui.detail_tier==0,"first job detail")
    await click(1026,762)
    check(ui.page==3 and ui.overlay=="" and g.Schedule.busy(g,third),"contract stays on schedule")
    await click(109,846)
    check(ui.page==ui.DESK,"return home")
    await click(1460,844)
    check(ui.overlay=="menu","open directory")
    await click(950,456)
    check(ui.page==7 and ui.exp_tab==6 and ui.biz_tab==1,"direct merchandise")
    ui.navigate("t5")
    check(ui.exp_tab==5 and ui.prod_id==-1,"project overview")
    g.reset()
    ui.goto(ui.DESK)
    g.person(first).fatigue=70
    g.rest(second)
    ui.open_batch()
    check(ui.overlay=="batch" and ui.batch_preview.size()==2 and Planner.cost(ui.batch_preview)==6000,"preview excludes reserved person")
    var old=g.s.funds
    ui.back()
    check(g.s.funds==old and not g.Schedule.occupied(g,first),"cancel without charge")
    ui.open_batch()
    g.s.funds=1
    ui.batch_confirm()
    check(g.s.funds==1 and not g.Schedule.occupied(g,first),"no partial batch")
    ui.open_batch()
    await click(1060,287)
    check(ui.batch_skip==[third],"skip one paid slot")
    await click(1010,737)
    check(g.s.funds==1 and not g.Schedule.occupied(g,third) and g.Schedule.activity(g,first).type=="rest","rest-only batch with low funds")
    g.reset()
    g.person(first).fatigue=70
    g.rest(second)
    g.s.funds=old
    ui.open_batch()
    check(ui.batch_skip.is_empty(),"fresh batch selection")
    ui.batch_confirm()
    check(g.s.funds==old-6000 and g.Schedule.activity(g,first).type=="rest" and g.Schedule.activity(g,third).type=="training","batch applies once")
    check(not Planner.apply(g,ui.batch_preview).ok,"repeat blocked")
    g.reset()
    var made=g.Projects.create(g,"S01",0,g.Projects.TITLES[0][0])
    check(not Planner.batch(g).any(func(r):return r.id=="S01"),"preserve draft owner")
    var p=g.Projects.find(g,made.id)
    for i in 2:
        p.steps[i].state="done"
        p.steps[i].who="S01"
        p.steps[i].notice="pending"
        p.steps[i].quality=70
    g.Press.offer(g,0,"試播",["S01"])
    ui.render()
    check(ui.overlay=="digest" and ui.digest.size()==3,"one summary for simultaneous notices")
    ui.digest_close(0)
    check(ui.overlay=="" and ui.prod_id==made.id and ui.prod_step==2,"continue at unlocked recording")
    check(g.s.press[0].status=="open" and Planner.priorities(g).size()==2,"digest retains offers")
    check(g.Projects.assign(g,made.id,2).ok,"recording")
    ui.goto(ui.DESK)
    await click(975,234)
    check(ui.page==7 and ui.prod_id==made.id and ui.prod_step==2,"direct running project")
    var copy=load("res://scripts/studio.gd").new()
    check(copy.restore_data(JSON.stringify(g.s)),"save and restore")
    g.reset()
    for i in 20:
        var a=g.new_draft()
        a.name="新人"+str(i)
        g.custom(a)
    ui.goto(ui.DESK)
    ui.desk_turn(3)
    check(ui.desk_page==3,"last roster page")
    ui.open_batch()
    check(ui.batch_preview.size()==23,"batch covers all pages")
    ui.back()
    for section in ui.NAV_GROUPS:
        for item in section[3]:
            ui.navigate(item[1])
            await process_frame
            check(is_instance_valid(ui.ui),str(item[0]))
    ui.queue_free()
    await process_frame
    await create_timer(0.4).timeout
    print("DAILY DESK ",tests," checks, ",errors," failures")
    quit(1 if errors else 0)
