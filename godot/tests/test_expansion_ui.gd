extends SceneTree
const Main=preload("res://scenes/main.tscn")
var failures=0
func check(ok,msg):
    if not ok:
        failures+=1
        push_error("FAIL "+msg)
func _initialize():
    call_deferred("run")
func run():
    var ui=Main.instantiate()
    root.add_child(ui)
    await process_frame
    ui.flow=""
    ui.model.s.scouting.known["T003"]=4
    ui.open_person("T003")
    ui.open_popup("sign")
    check(ui.overlay=="sign" and not ui.contract_renew,"transfer modal")
    ui.contract_amount_changed("150000")
    ui.contract_year_changed(2)
    check(ui.contract_years==3 and ui.contract_summary.text.contains("150,000"),"offer terms displayed")
    ui.close_popup()
    ui.open_delegate("S01")
    ui.delegate_set_skill(2)
    ui.delegate_set_sessions(1)
    check(ui.overlay=="delegate" and ui.delegate_sessions==3,"delegation controls")
    ui.delegate_back()
    ui.overlay=""
    ui.open_music_library()
    check(ui.overlay=="replay" and ui.replay_library and ui.replay_duration==24,"music library")
    ui.replay_track_set(19)
    check(ui.replay_track==19 and ui.replay_audio.stream!=null,"last track")
    ui.close_replay()
    ui.overlay=""
    ui.model.Archive.record(ui.model,"S01",{"day":1,"role":1,"msg":"測試電影","score":80,"pay":5000})
    ui.render()
    check(ui.overlay=="replay" and ui.replay_auto and ui.replay_row.title=="測試電影","automatic preview")
    ui.skip_replays()
    check(ui.overlay=="" and ui.model.preview_queue.is_empty(),"close automatic preview")
    ui.queue_free()
    await process_frame
    await create_timer(0.5).timeout
    print("EXPANSION UI failures ",failures)
    quit(1 if failures else 0)
