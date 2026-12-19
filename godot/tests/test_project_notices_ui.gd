extends SceneTree
const Main=preload("res://scenes/main.tscn")
const P=preload("res://scripts/projects.gd")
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
    ui.overlay=""
    ui.page=3
    var g=ui.model
    var ids=g.own().map(func(a):return a.id)
    ui.sel=ids[0]
    ui.cycle_activity_artist(1)
    check(ui.sel==ids[1],"next artist")
    ui.cycle_activity_artist(-1)
    check(ui.sel==ids[0],"previous artist")
    ui.cycle_activity_artist(-1)
    check(ui.sel==ids[-1],"wrap artist")
    var owner=""
    for a in g.own():
        if a.role==0 or a.sub==0:owner=a.id;break
    var created=P.create(g,owner,0,P.TITLES[0][0])
    check(created.ok,"create project")
    check(P.assign(g,created.id,0).ok,"assign stage")
    for i in 4:
        if not g.s.meta.pending.is_empty():g.Production.resolve(g,1)
        g.advance_shift()
    check(not P.next_notice(g).is_empty(),"pending after completion")
    var copy=load("res://scripts/studio.gd").new()
    check(copy.restore_data(JSON.stringify(g.s)) and not P.next_notice(copy).is_empty(),"notice persists")
    ui.overlay="profile"
    ui.focus_id=owner
    ui.render()
    check(ui.overlay=="project_notice","automatic popup from profile")
    ui.project_notice_open()
    check(ui.page==7 and ui.exp_tab==5 and ui.prod_id==created.id,"continue project")
    check(P.next_notice(g).is_empty(),"notice acknowledged")
    ui.queue_free()
    await process_frame
    await create_timer(0.4).timeout
    print("PROJECT NOTICE UI failures ",failed)
    quit(1 if failed else 0)
