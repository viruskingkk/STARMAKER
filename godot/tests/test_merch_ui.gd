extends SceneTree
const Main=preload("res://scenes/main.tscn")
const B=preload("res://scripts/business.gd")
var failures=0
func check(ok,label):
    if not ok:
        failures+=1
        push_error("FAIL "+label)
func _initialize():
    call_deferred("run")
func run():
    var ui=Main.instantiate()
    root.add_child(ui)
    await process_frame
    ui.flow=""
    ui.overlay=""
    ui.page=7
    ui.exp_tab=6
    ui.biz_tab=1
    check(B.produce(ui.model,1,"S01",-1,100,90).ok,"create listing")
    ui.render()
    await process_frame
    await process_frame
    check(ui.overlay=="","listing preview")
    ui.model.s.biz.merch[0].stock=1
    B.day(ui.model)
    ui.render()
    check(ui.overlay=="merch_notice","sold-out dialog")
    ui.merch_notice_ack(true)
    check(ui.overlay=="" and ui.biz_tab==1 and B.next_notice(ui.model).is_empty(),"notice opens listings")
    ui.merch_delete_request()
    check(ui.overlay=="merch_delete","delete confirmation")
    ui.merch_delete_confirm()
    check(ui.overlay=="" and ui.model.s.biz.merch.is_empty(),"delete listing")
    ui.queue_free()
    await process_frame
    await create_timer(0.5).timeout
    print("MERCH UI failures ",failures)
    quit(1 if failures else 0)
