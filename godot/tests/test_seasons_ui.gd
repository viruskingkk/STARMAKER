extends SceneTree
const Main=preload("res://scenes/main.tscn")
const Clock=preload("res://scripts/schedule.gd")
const Age=preload("res://scripts/aging.gd")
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
    g.s.day=1440
    g.s.clock=Clock.fresh(1440)
    for a in g.s.people.values():a.next_birthday=Age.first_birthday(a.id,1440)
    g.advance_day()
    ui.render()
    check(ui.overlay=="season_report" and ui.report_pending==0,"automatic report")
    ui.report_turn(1)
    check(ui.report_person==0,"artist page")
    ui.report_turn(-1)
    check(ui.report_person==-1,"company page")
    ui.report_close()
    check(g.s.seasons.reports[0].seen and ui.overlay!="season_report","acknowledged")
    ui.open_season_report()
    check(ui.overlay=="season_report" and ui.report_pending==-1,"history")
    ui.report_close()
    ui.page=7
    ui.exp_tab=0
    ui.render()
    check(g.Seasons.annual_tasks(g).size()>0,"annual board")
    ui.queue_free()
    await process_frame
    await create_timer(0.4).timeout
    print("SEASONS UI failures ",failed)
    quit(1 if failed else 0)
