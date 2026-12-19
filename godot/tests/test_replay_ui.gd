extends SceneTree
const Main=preload("res://scenes/main.tscn")
var failures=0
func check(ok,description):
    if not ok:
        failures+=1
        push_error("FAIL "+description)
func _initialize():
    call_deferred("run")
func run():
    var ui=Main.instantiate()
    root.add_child(ui)
    await process_frame
    ui.flow=""
    ui.focus_id="S01"
    var r={"day":1,"role":0,"msg":"測試歌曲","score":88,"pay":12345}
    ui.model.Archive.record(ui.model,"S01",r)
    ui.open_archive()
    var row=ui.model.Archive.for_person(ui.model,"S01")[0]
    for role in 4:
        row.role=role
        ui.open_replay(row)
        check(ui.overlay=="replay" and ui.replay_audio.stream!=null,"open "+str(role))
        ui.replay_toggle()
        check(not ui.replay_playing,"pause")
        ui.replay_seek(ui.replay_duration*0.6)
        check(ui.replay_scene==2,"seek")
        ui.replay_toggle()
        check(ui.replay_playing,"resume")
        ui.replay_sound_toggle()
        check(ui.replay_muted,"mute")
        ui.replay_seek(ui.replay_duration)
        ui.replay_toggle()
        check(ui.replay_elapsed==0 and ui.replay_playing,"restart")
        ui.close_replay()
        check(ui.overlay=="archive" and ui.replay_audio.stream==null,"close")
        await process_frame
    ui.queue_free()
    await process_frame
    await create_timer(0.5).timeout
    print("REPLAY UI failures ",failures)
    quit(1 if failures else 0)
