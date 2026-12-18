extends SceneTree
# Run with a graphical display. Outputs eight RGBA sheets for Unity, columns 12 x rows 9.
const Model=preload("res://scripts/studio.gd")
const Puppet=preload("res://scripts/puppet.gd")
func _initialize():
    call_deferred("capture")
func capture():
    var out=ProjectSettings.globalize_path("res://../UnityKit/Assets/Starmaker/Resources/Starmaker/")
    DirAccess.make_dir_recursive_absolute(out)
    var view=SubViewport.new()
    view.size=Vector2i(1536,1512)
    view.transparent_bg=true
    view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(view)
    var cast=Model.new()
    for data in cast.s.people.values():
        var c=Puppet.new()
        c.a=data
        c.size=Vector2(118,154)
        c.position=Vector2((data.face%12)*128+5,(data.face/12)*168+6)
        c.route=1
        c.mouse_filter=Control.MOUSE_FILTER_IGNORE
        view.add_child(c)
        c.set_process(false)
    for j in 8:
        for c in view.get_children():
            c.t=(j*TAU/8)/10
            c.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
        var err=view.get_texture().get_image().save_png(out+"walk%d.png"%j)
        if err!=OK:
            quit(1)
            return
    view.queue_free()
    print("Rendered 99 characters x 8 poses.")
    quit()
