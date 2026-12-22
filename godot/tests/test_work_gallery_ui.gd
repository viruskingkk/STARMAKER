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
    ui.overlay=""
    ui.model.reset()
    var g=ui.model
    var project=P.create(g,"S01",0,P.EXTRA_TITLES[0][0])
    check(project.ok,"new title")
    ui.page=7
    ui.exp_tab=5
    ui.prod_id=-1
    ui.render()
    ui.prod_gallery_pick(project.id)
    check(ui.prod_id==project.id and ui.prod_step==0,"open card")
    ui.prod_choose_step(1)
    check(ui.prod_step==1,"select composition")
    ui.prod_select(0)
    check(ui.prod_id==-1,"return to gallery")
    ui.queue_free()
    await process_frame
    await create_timer(0.4).timeout
    print("WORK GALLERY UI failures ",failed)
    quit(1 if failed else 0)
