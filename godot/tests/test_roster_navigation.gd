extends SceneTree
const Main=preload("res://scenes/main.tscn")
var failed=0
func check(ok,msg):
    if not ok:
        failed+=1
        push_error("FAIL "+msg)
func _initialize():
    call_deferred("run")
func run():
    var ui=Main.instantiate()
    root.add_child(ui)
    await process_frame
    ui.flow=""
    var g=ui.model
    var members=g.own()
    var first=members[0].id
    var last=members[-1].id
    check(ui.roster_activity(g.person(first)).label=="待命中","idle")
    check(g.train(first,0).ok,"training booked")
    check(ui.roster_activity(g.person(first)).label.contains("練習") and ui.roster_activity(g.person(first)).detail.contains("剩餘"),"training status")
    check(g.rest(last).ok,"rest booked")
    check(ui.roster_activity(g.person(last)).label=="休息中","rest status")
    ui.page=2
    ui.open_person(first)
    ui.profile_turn(-1)
    check(ui.focus_id==last and ui.sel==last,"wrap previous")
    ui.profile_turn(1)
    check(ui.focus_id==first and ui.sel==first,"wrap next")
    ui.profile_turn(1)
    check(ui.focus_id==members[1].id,"next artist")
    ui.overlay=""
    ui.render()
    ui.queue_free()
    await process_frame
    await create_timer(0.3).timeout
    print("ROSTER NAVIGATION failures ",failed)
    quit(1 if failed else 0)
