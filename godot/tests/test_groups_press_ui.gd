extends SceneTree
const Main=preload("res://scenes/main.tscn")
var failed=0
func check(ok,msg):
    if not ok:
        failed+=1
        push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
    var ui=Main.instantiate()
    root.add_child(ui)
    await process_frame
    ui.qa_mode=true
    ui.flow=""
    ui.model.reset()
    var g=ui.model
    var ids=[]
    for i in 3:
        var a=g.new_draft()
        a.name="測試成員"+str(i)
        a.role=0
        a.sub=-1
        g.custom(a)
        ids.append(a.id)
    check(ui.Prod.create_group(g,"測試團",ids.slice(0,2)).ok,"create")
    ui.go_press()
    check(ui.page==7 and ui.exp_tab==7,"press center")
    ui.press_book()
    check(g.s.press[0].status=="booked","book")
    ui.exp_tab_set(1)
    ui.exp_group_select(1)
    ui.exp_group_edit()
    check(ui.group_edit and ui.exp_members.size()==2,"edit")
    ui.exp_group_toggle.bind(ids[2]).call()
    ui.exp_group_save()
    check(g.s.meta.groups[0].members.size()==2,"busy group protected")
    ui.Prod.disband(g,0)
    for i in 3:
        if not g.s.meta.pending.is_empty():ui.Prod.resolve(g,1)
        g.advance_shift()
    ui.exp_group_edit()
    ui.exp_group_toggle(ids[2])
    ui.exp_group_save()
    check(g.s.meta.groups[0].members.size()==3 and not ui.group_edit,"save roster")
    ui.goto(2)
    g.Press.offer(g,0,"新作品",[ids[0]])
    ui.render()
    check(ui.overlay=="press_prompt","completion prompt")
    ui.press_prompt_open()
    check(ui.exp_tab==7 and ui.overlay=="","open invite")
    ui.queue_free()
    await process_frame
    await create_timer(0.4).timeout
    print("GROUP PRESS UI failures ",failed)
    quit(1 if failed else 0)
