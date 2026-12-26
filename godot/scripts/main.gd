extends Control

const Talent=preload("res://scripts/talent.gd")
const Scout=preload("res://scripts/scouting.gd")
const Model=preload("res://scripts/studio.gd")
const Jobs=preload("res://scripts/career_jobs.gd")
const Press=preload("res://scripts/press.gd")
const Prod=preload("res://scripts/production.gd")
const Schedule=preload("res://scripts/schedule.gd")
const Awards=preload("res://scripts/awards.gd")
const Showbiz=preload("res://scripts/showbiz.gd")
const Business=preload("res://scripts/business.gd")
const Projects=preload("res://scripts/projects.gd")
const Catalog=preload("res://scripts/project_catalog.gd")
const Finance=preload("res://scripts/finance.gd")
const Archive=preload("res://scripts/career_archive.gd")
const WorkCategories=preload("res://scripts/work_categories.gd")
const FanChart=preload("res://scripts/fan_chart.gd")
const MusicCatalog=preload("res://scripts/music_catalog.gd")
const CeremonyFX=preload("res://scripts/ceremony_fx.gd")
const MerchPreview=preload("res://scripts/merch_preview.gd")
const STAGES=[preload("res://art/ceremony_0.png"),preload("res://art/ceremony_1.png"),preload("res://art/ceremony_2.png"),preload("res://art/ceremony_3.png"),preload("res://art/ceremony_4.png"),preload("res://art/ceremony_5.png"),preload("res://art/ceremony_6.png"),preload("res://art/ceremony_7.png"),preload("res://art/ceremony_8.png"),preload("res://art/ceremony_9.png"),preload("res://art/ceremony_10.png"),preload("res://art/ceremony_11.png")]
const VENUE_ART=[preload("res://art/venue0.png"),preload("res://art/venue1.png"),preload("res://art/venue2.png"),preload("res://art/venue3.png")]
const Puppet=preload("res://scripts/puppet.gd")
const FX=preload("res://scripts/effects.gd")
const F=preload("res://fonts/StageTC.otf")
const BG=preload("res://art/agency.png")
const HOME_BG=preload("res://art/headquarters.png")
const EMBLEM=preload("res://art/icon.svg")
const LOGO=preload("res://art/starmaker_logo.png")
const TRAINEE_FACES=preload("res://art/trainee_faces.webp")
const AGE_ART=[TRAINEE_FACES,preload("res://art/age_teen.webp"),preload("res://art/age_young.webp"),preload("res://art/age_mature.webp"),preload("res://art/age_trainee_senior.webp")]
const SENIOR_ART=[preload("res://art/age_senior0.webp"),preload("res://art/age_senior1.webp"),preload("res://art/age_senior2.webp"),preload("res://art/age_senior3.webp"),preload("res://art/age_senior4.webp"),preload("res://art/age_senior5.webp")]
const MATURE_ART=[preload("res://art/age_mature0.webp"),preload("res://art/age_mature1.webp"),preload("res://art/age_mature2.webp"),preload("res://art/age_mature3.webp"),preload("res://art/age_mature4.webp"),preload("res://art/age_mature5.webp")]
const SPECIAL_SENIOR=preload("res://art/age_special.webp")
const SPECIAL_MATURE=preload("res://art/age_special_mature.webp")
const EXTRA_FACES=[preload("res://art/faces4.png"),preload("res://art/faces5.png")]
const FACES=[preload("res://art/faces0.png"),preload("res://art/faces1.png"),preload("res://art/faces2.png"),preload("res://art/faces3.png")]
const TV_ART=preload("res://art/banner2.png")
const FOUNDER_ART=[preload("res://art/banner0.png"),preload("res://art/banner1.png")]
const STARS=[preload("res://art/singer.png"),preload("res://art/actor.png"),preload("res://art/host.png")]
const POP=preload("res://audio/stage.ogg")
const AMBIENT=preload("res://audio/studio.ogg")
const CLICK=preload("res://audio/click.wav")
const SUCCESS=preload("res://audio/success.wav")
const P=Color("251f3c")
const Q=Color("332a4c")
const DEEP=Color("18152e")
const LINE=Color("493d66")
const GOLD=Color("ffda95")
const ROSE=Color("ff9fa9")
const TEXT=Color("fff8f1")
const MUTED=Color("c6bad7")
const VIOLET=Color("bcafff")
const MINT=Color("8be8d1")
const INK=Color("361e39")
const CENTER=HORIZONTAL_ALIGNMENT_CENTER
const RIGHT=HORIZONTAL_ALIGNMENT_RIGHT
const LEFT=HORIZONTAL_ALIGNMENT_LEFT
const PAGES=["經紀公司","藝人市場","旗下藝人","培訓通告","設施建設","公司日誌","自訂藝人","企劃中心","工作現場","國際獎季","今日排程"]
const ICONS=[
"M3 20h18M5 20V6l7-3 7 3v14M9 9h1m4 0h1M9 13h1m4 0h1m-4 7v-3h2v3",
"M18 10a7 7 0 1 1-14 0 7 7 0 0 1 14 0m-2 5 5 6M8 10h6m-3-3v6",
"M15 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0m-12 12v-2a8 5 0 0 1 16 0v2M18 5c4 1 4 6 0 7m2 3q3 2 2 5",
"M3 7l17-4 1 4-17 4zM4 11h17v10H4zM7 6l3 3m2-4 3 3m1-4 3 3M8 15h5m-5 3h8",
"M4 18l10-10m-8 13-3-3m3 3 10-10M10 5l3-3 8 8-3 3zM13 21h8",
"M4 3h16v18H4zm4 14v-4m4 4V7m4 10v-7",
"M12 3l2.4 6.6L21 12l-6.6 2.4L12 21l-2.4-6.6L3 12l6.6-2.4zM18 2v4m-2-2h4",
"M5 4h12l3 4v12H4V4h1m3 0v6h8V4M8 20v-6h8v6",
"M6 17a3 2.5 0 1 1-6 0 3 2.5 0 0 1 6 0V6l13-3v12a3 2.5 0 1 1-6 0 3 2.5 0 0 1 6 0M6 10l13-3",
"M13 2L5 14h6l-1 8 9-13h-7z",
"M12 21C0 14 0 5 7 4c2.8-.4 4.2 1 5 3 1-2 2-3.4 5-3 7 1 7 10-5 17z",
"M12 2l3 6 7 1-5 5 1 7-6-3-6 3 1-7-5-5 7-1z",
"M2 5h20v14H2zM6 9h1m10 6h1M15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0",
"M12 3a9 9 0 1 0 0 18 9 9 0 1 0 0-18m0 4v5l4 2",
"M4 12h16M12 4l8 8-8 8",
"M4 4l16 16M4 20L20 4",
"M18 3L6 15m0-8v8h8m-10 4h16",
"M4 6h16M4 12h16M4 18h16"
]
var model=Model.new()
var S:Dictionary:
    get:return model.s
var ui
var page=DESK
var sel="S01"
var focus_id=""
var overlay=""
var kind_filter=0
var job_filter=-1
var region_filter=-1
var filter_text=""
var offset=0
var roster_page=0
var scout_agent=0
var scout_place=0
var scout_role=-1
var bank_page=0
var profile_from_bank=false
var hire_rank=1
var hire_role=-1
var offer_premium=0
var rename_name=""
var rename_stage=""
var rename_age=""
var rename_specialty=""
var rename_bio=""
var career_id=0
var detail_tier=0
var activity_page=0
var banner_index=0
var room_focus=0
var draft={}
var result={}
var handoff={}
var picker
var dialog
var js_cb
var msg_label
var last_msg=0
var music=AudioStreamPlayer.new()
var sound=AudioStreamPlayer.new()
var replay_audio=AudioStreamPlayer.new()
var replay_duration=16.0
var replay_track=0
var library_track=0
var library_return=""
var linked_work_index=0
var replay_return="archive"
var replay_library=false
var replay_auto=false
var contract_amount="10000"
var contract_years=1
var contract_renew=false
var contract_summary
var delegate_skill=0
var delegate_sessions=1
var delegate_id=""
const PREVIEW_NAMES=["錄音室","電影片場","影集外景","電視台","星光舞台","粉絲見面會","大型演唱會"]
const MALE_HAIR=["俐落短髮","側分","短鮑伯","長捲髮","雙丸子","高馬尾","低馬尾","齊瀏海","波浪長髮","層次短髮","側辮","髮髻","紋理短碎","蓬鬆飛機頭","中分窗簾","側梳漸層","自然捲","極短寸頭","斜長瀏海","油頭後梳"]
const BASE_HAIR=["俐落短髮","側分","短鮑伯","長捲髮","雙丸子","高馬尾","低馬尾","齊瀏海","波浪長髮","層次短髮","側辮","髮髻"]
var replay_row={}
var replay_elapsed=0.0
var replay_playing=false
var replay_muted=false
var replay_scene=-1
var replay_slider
var replay_dragging=false
var replay_clock
var icon_cache={}
var bold
var titlefont
var search_input
var cards
var qa_mode=false
var map_page=0
var target_index=0
var busy=false
var log_page=0
var journal_mode=0
var fin_mode=0
var fin_offset=0
var fin_filter=0
var fin_page=0
var archive_page=0
var exp_tab=0
var exp_page=0
var report_index=0
var report_person=-1
var report_pending=-1
var exp_group=-1
var group_edit=false
var press_index=0
var press_page=0
var press_prompt_index=-1
var group_focus=0
var biz_tab=0
var biz_kind=0
var biz_group=0
var biz_person=0
var biz_host=0
var biz_goods=0
var biz_qty=0
var biz_price="250"
var biz_target=0
var biz_listing=0
var merch_delete_id=0
var biz_new_group=false
var biz_people=[]
var biz_hosts=[]
var exp_members=[]
var exp_name=""
var exp_trainee_page=0
var exp_shop_cat_id=0
var exp_shop_page=0
var exp_target_id=""
var exp_result={}
var watch_id=-1
var auto_watch=false
var auto_elapsed=0.0
var preview_venue=0
var site_page=0
var award_tab=0
var award_list_page=0
var achievement_page=0
var ceremony_index=0
var ceremony_return=""
var ceremony_person=""
var project_index=0
var job_options=[]
var founder_look_page=0
var prod_type=0
var prod_title=0
var prod_owner=0
var prod_id=-1
var prod_step=0
var prod_gallery_page=0
var current_ceremony_notice={}
var ceremony_notice_return=""
var project_notice={}
var project_notice_return=""
var prod_helper=0
var prod_owners=[]
var prod_helpers=[]
var award_index=0
var award_page=0
var award_history=false
var flow=""
var founder_form={"name":"林星澄","company":"星途經紀公司","gender":0,"role":2,"mode":"custom","stats":[40,40,40,40,40,40,40,40],"portrait":99}
var lineup_return=false

func _ready():
    theme=Theme.new()
    theme.default_font=F
    theme.default_font_size=20
    bold=FontVariation.new()
    bold.base_font=F
    bold.variation_embolden=.54
    titlefont=FontVariation.new()
    titlefont.base_font=F
    titlefont.variation_embolden=.84
    titlefont.spacing_glyph=2
    add_child(music)
    add_child(sound)
    add_child(replay_audio)
    replay_audio.volume_db=-10
    music.volume_db=-12
    sound.volume_db=-6
    qa_mode=has_method("test_views") and OS.get_cmdline_user_args().has("--studio-check")
    if not OS.has_feature("web"): get_tree().auto_accept_quit=false
    if not qa_mode:model.resume()
    if not qa_mode and S.founder.id=="":flow="intro"
    sel=model.own()[0].id
    set_music()
    render()
    if model.storage_note!="":toast(model.storage_note)
    if qa_mode: call_deferred("test_views")

func _process(delta):
    if overlay=="replay" and replay_playing:
        replay_elapsed=minf(replay_duration,replay_elapsed+delta)
        if is_instance_valid(replay_slider):replay_slider.set_value_no_signal(replay_elapsed)
        if is_instance_valid(replay_clock):replay_clock.text="00:%02d / 00:%02d"%[int(replay_elapsed),int(replay_duration)]
        var scene=mini(3,int(replay_elapsed/(replay_duration/4)))
        if scene!=replay_scene:
            replay_scene=scene
            render()
        if replay_elapsed>=replay_duration:
            replay_playing=false
            replay_audio.stop()
            render()
    if not auto_watch:return
    if page!=8 or overlay!="" or not S.meta.pending.is_empty() or S.clock.active.is_empty():
        auto_watch=false
        return
    auto_elapsed+=delta
    if auto_elapsed>=3.0:
        auto_elapsed=0
        next_shift()
        if not S.meta.pending.is_empty() or S.clock.active.is_empty():auto_watch=false

func toggle_auto():
    auto_watch=not auto_watch
    auto_elapsed=0
    render()

func set_music():
    if overlay=="replay":
        music.stop()
        return
    if replay_audio.playing or replay_audio.stream_paused:
        replay_audio.stop()
        replay_audio.stream_paused=false
    if not S.sound:
        music.stop()
        return
    var stream=POP if overlay=="show" else AMBIENT
    if music.stream!=stream or (stream==AMBIENT and not music.playing):
        music.stream=stream
        music.play()

func beep(c=CLICK):
    if S.sound:
        sound.stream=c
        sound.play()

func put(parent,c,x,y,w,h):
    parent.add_child(c)
    c.position=Vector2(x,y)
    c.size=Vector2(w,h)
    return c

func style(bg,radius,border=Color.TRANSPARENT,bd=1):
    var st=StyleBoxFlat.new()
    st.bg_color=bg
    st.set_corner_radius_all(radius)
    st.corner_detail=12
    if border.a>0:
        st.border_color=border
        st.set_border_width_all(bd)
    return st

func box(parent,x,y,w,h,col=P,rad=19,edge=Color.TRANSPARENT):
    var p=Panel.new()
    p.mouse_filter=Control.MOUSE_FILTER_IGNORE
    p.add_theme_stylebox_override("panel",style(col,rad,edge))
    return put(parent,p,x,y,w,h)

func txt(parent,word,x,y,w,h,fs=20,col=TEXT,heavy=false,align=LEFT,wrap=false):
    var l=Label.new()
    l.text=str(word)
    l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    l.horizontal_alignment=align
    l.add_theme_color_override("font_color",col)
    l.add_theme_font_size_override("font_size",fs)
    if heavy:l.add_theme_font_override("font",bold)
    l.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if wrap:
        var s=""
        var line=""
        for ch in str(word):
            if ch=="\n" or F.get_string_size(line+ch,LEFT,-1,fs).x>w-5:
                s+=line+"\n"
                line=""
                if ch=="\n":continue
            line+=ch
        l.text=s+line
        l.clip_text=true
        l.add_theme_constant_override("line_spacing",2)
    else:
        l.clip_text=true
        l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
    return put(parent,l,x,y,w,h)

func icon(i,c):
    var key=str(i)+c.to_html()
    if icon_cache.has(key):return icon_cache[key]
    var svg='<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 24 24"><path fill="none" stroke="#'+c.to_html(false)+'" stroke-width="1.9" stroke-linejoin="round" stroke-linecap="round" d="'+ICONS[i]+'"/></svg>'
    var im=Image.new()
    im.load_svg_from_string(svg)
    icon_cache[key]=ImageTexture.create_from_image(im)
    return icon_cache[key]

func image_at(parent,tex,x,y,w,h):
    var c=TextureRect.new()
    c.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    c.texture=tex
    c.mouse_filter=Control.MOUSE_FILTER_IGNORE
    return put(parent,c,x,y,w,h)

func btn(parent,word,x,y,w,h,action,color=Q,fg=TEXT,fs=20,ic=-1):
    var c=Button.new()
    c.text=word
    c.clip_text=true
    var invisible=color.a==0
    var edge=LINE if color==Q or color==P else Color.TRANSPARENT
    var radius=mini(int(h*.40),15)
    c.add_theme_stylebox_override("normal",style(color,radius,edge))
    c.add_theme_stylebox_override("hover",style(color.lightened(.12) if not invisible else Color("ffffff0b"),radius,Color("ffdfbcbc")))
    c.add_theme_stylebox_override("pressed",style(color.darkened(.08),radius,GOLD))
    c.add_theme_stylebox_override("focus",style(Color.TRANSPARENT,radius,GOLD,2))
    c.add_theme_stylebox_override("disabled",style(Color("383047"),radius))
    for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:c.add_theme_color_override(k,fg)
    c.add_theme_color_override("font_disabled_color",Color("a89db9"))
    c.add_theme_font_override("font",bold)
    c.add_theme_font_size_override("font_size",fs)
    if ic>=0:
        c.icon=icon(ic,fg)
        c.expand_icon=true
        c.icon_alignment=CENTER if word=="" else LEFT
        c.add_theme_constant_override("icon_max_width",24)
        c.add_theme_constant_override("h_separation",9)
        if word!="":
            for st in ["normal","hover","pressed","disabled"]:
                c.get_theme_stylebox(st).content_margin_left=16
    c.disabled=not action.is_valid()
    c.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if not c.disabled else Control.CURSOR_ARROW
    c.pressed.connect(func(): beep();action.call())
    return put(parent,c,x,y,w,h)

func chip(p,word,x,y,w,col=GOLD,fill=Q,fs=16,h=32):
    box(p,x,y,w,h,fill,h/2)
    return txt(p,word,x,y-1,w,h,fs,col,true,CENTER)

func bar(p,x,y,w,f,col=ROSE,h=7):
    box(p,x,y,w,h,Color("544564"),h/2)
    if f>0: box(p,x,y,maxf(h,w*clampf(f,0,1)),h,col,h/2)

func number(n):
    var s=str(absi(int(n)))
    var out=""
    for i in s.length():
        if i>0 and (s.length()-i)%3==0:out+=","
        out+=s[i]
    return ("−" if n<0 else "")+out

func cash(n):
    return ("−$" if n<0 else "$")+number(abs(n))

func face(id):
    if id>=150 and id<166:
        var tile=AtlasTexture.new()
        tile.atlas=TRAINEE_FACES
        var k=id-150
        tile.region=Rect2((k%4)*256+3,(k/4)*256+3,250,250)
        tile.filter_clip=true
        return tile
    if id>=102 and id<150:
        var extra=AtlasTexture.new()
        extra.atlas=EXTRA_FACES[(id-102)/24]
        var k=(id-102)%24
        extra.region=Rect2((k%6)*256+3,(k/6)*256+3,250,250)
        extra.filter_clip=true
        return extra
    if id==101:return TV_ART
    if id>=99:return FOUNDER_ART[clampi(id-99,0,1)]
    if id>=96:return STARS[id-96]
    var a=AtlasTexture.new()
    a.atlas=FACES[id/24]
    a.region=Rect2((id%6)*256+3,((id%24)/6)*256+3,250,250)
    a.filter_clip=true
    return a

func portrait(person):
    var id=int(person.face)
    var age=int(person.get("age",20))
    if id>=150 and id<166:
        var tile=AtlasTexture.new()
        tile.atlas=AGE_ART[Model.Aging.stage(age)]
        var k=id-150
        tile.region=Rect2((k%4)*256+3,(k/4)*256+3,250,250)
        tile.filter_clip=true
        return tile
    if age>=23 and id>=96 and id<=101:
        var tile=AtlasTexture.new()
        var k=id-96
        tile.atlas=SPECIAL_SENIOR if age>=30 else SPECIAL_MATURE
        tile.region=Rect2((k%3)*256+3,(k/3)*256+3,250,250)
        tile.filter_clip=true
        return tile
    if age>=23 and ((id>=0 and id<96) or (id>=102 and id<150)):
        var k=id if id<96 else id-102
        var sheet=int(k/24)+(0 if id<96 else 4)
        var tile=AtlasTexture.new()
        tile.atlas=SENIOR_ART[sheet] if age>=30 else MATURE_ART[sheet]
        k%=24
        tile.region=Rect2((k%6)*256+3,(k/6)*256+3,250,250)
        tile.filter_clip=true
        return tile
    return face(id)

func doll(p,a,x,y,w,anim="idle",action=Callable(),caption="",walk=0.0):
    var c=Puppet.new()
    c.a=a
    c.mode=anim
    c.route=walk
    c.anchor=x
    c.base_y=y
    c.t=(a.face%7)*.83+1.1
    c.rate=1+(a.face%5-2)*.06
    c.letter=caption
    c.textfont=bold
    c.callback=action
    if action.is_valid(): c.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
    else: c.mouse_filter=Control.MOUSE_FILTER_IGNORE
    return put(p,c,x,y,w,w*1.30)

func toast(word):
    if is_instance_valid(msg_label): msg_label.queue_free()
    msg_label=box(self,315,737,970,58,Color("120f24fa"),20,GOLD)
    txt(msg_label,word,15,0,940,58,21,GOLD,true,CENTER)
    last_msg+=1
    var current=last_msg
    get_tree().create_timer(2.6).timeout.connect(func():
        if current==last_msg and is_instance_valid(msg_label):msg_label.queue_free())

func save_now():
    if not qa_mode and not model.store():toast("自動儲存失敗，請從上方儲存選單匯出備份")

func goto(i):
    page=i
    profile_from_bank=false
    if i!=8:auto_watch=false
    overlay=""
    if i==6: draft=model.new_draft()
    if i==1: offset=0
    if i==2: roster_page=0
    if i==3:
        if model.person(sel).get("kind",-1)!=3:sel=model.own()[0].id
        career_id=model.person(sel).role
    if i==5:
        log_page=0
        journal_mode=0
        fin_offset=0
        fin_page=0
    if i==7:exp_page=0
    if i==8 and Schedule.by_id(model,-1).is_empty():
        if not S.clock.active.is_empty():watch_id=S.clock.active[0].id
    render()

func redraw_later():
    call_deferred("render")
func render():
    if flow=="" and Model.Seasons.collect(model)>0:save_now()
    if not S.meta.pending.is_empty():overlay="event"
    elif flow=="" and overlay!="replay" and not model.preview_queue.is_empty():
        var next=model.preview_queue.pop_front()
        open_replay(next,true)
        return
    if flow=="" and overlay=="" and Model.Seasons.next_report(model)>=0:
        report_pending=Model.Seasons.next_report(model)
        report_index=report_pending
        report_person=-1
        overlay="season_report"
    if flow=="" and overlay in ["","profile","archive","delegate","job_detail","looks","scout","bank"]:
        var notices=collect_notices()
        if notices.size()>1:
            digest=notices
            digest_origin=overlay
            overlay="digest"
    if flow=="" and overlay in ["","profile","archive","delegate","job_detail","looks","scout","bank"]:
        var notice=Projects.next_notice(model)
        if not notice.is_empty():
            project_notice_return=overlay
            project_notice=notice
            overlay="project_notice"
    if flow=="" and overlay in ["","profile","archive","delegate","job_detail","looks","scout","bank"]:
        var ceremony_notice=Showbiz.next_notice(model)
        if not ceremony_notice.is_empty():
            ceremony_notice_return=overlay
            current_ceremony_notice=ceremony_notice
            overlay="ceremony_notice"
    if flow=="" and overlay=="" and not (page==7 and exp_tab==7):
        for i in S.press.size():
            var offer=S.press[i]
            if offer.status=="open" and not offer.get("prompted",false):
                offer["prompted"]=true
                press_prompt_index=i
                overlay="press_prompt"
                break
    if flow=="" and overlay=="" and not Business.next_notice(model).is_empty():
        overlay="merch_notice"
    if is_instance_valid(ui):
        remove_child(ui)
        ui.queue_free()
    if is_instance_valid(msg_label):
        msg_label.queue_free()
        msg_label=null
    ui=put(self,Control.new(),0,0,1600,900)
    var effects=FX.new()
    effects.kind=-2
    put(ui,effects,0,0,1600,900)
    set_music()
    if flow!="":
        if flow=="intro":intro_screen()
        elif flow=="founder":founder_screen()
        elif flow=="lineup":lineup_screen()
        elif flow=="portraits":founder_portraits()
        return
    header()
    if overlay=="profile":profile()
    elif overlay=="show":show_result()
    elif overlay=="looks":looks()
    elif overlay=="group_show":exp_group_show()
    elif overlay=="scout":scout_center()
    elif overlay=="bank":talent_bank()
    elif overlay=="ceremony":ceremony_view()
    elif overlay=="archive":archive_view()
    elif overlay=="replay":replay_view()
    elif overlay=="delegate":delegate_view()
    else:
        match page:
            0:home()
            1:market()
            2:roster()
            3:activities()
            4:buildings()
            5:journal()
            6:creator()
            7:exp_center()
            8:work_sites()
            9:award_center()
            DESK:desk()
    footer()
    if overlay in ["save","reset","sign","guide","import","advance","construct","event","disband"]: modal()
    if overlay=="cancel_project":cancel_project_dialog()
    if overlay=="ceremony_notice":ceremony_notice_dialog()
    if overlay=="project_notice":project_notice_dialog()
    if overlay=="press_prompt":press_prompt()
    if overlay=="job_detail":job_details()
    if overlay=="rename":rename_dialog()
    if overlay=="breakthrough":breakthrough_dialog()
    if overlay=="merch_notice":merch_notice_dialog()
    if overlay=="merch_delete":merch_delete_dialog()
    if overlay=="season_report":season_report_dialog()
    if overlay=="digest":digest_dialog()
    if overlay=="menu":menu_dialog()
    if overlay=="batch":batch_dialog()
    if overlay=="week":week_dialog()
    if overlay=="slot":slot_dialog()
    if overlay=="fast":fast_dialog()
    if overlay=="pins":pins_dialog()
    if overlay=="agent":agent_dialog()
    if overlay=="suggest":suggest_dialog()

func header():
    box(ui,0,0,1600,96,Color("211a37"),0)
    box(ui,0,94,1600,2,LINE,0)
    image_at(ui,EMBLEM,21,12,68,68)
    var l=txt(ui,"星途製作人",99,8,202,45,31,GOLD,true)
    l.add_theme_font_override("font",titlefont)
    l=txt(ui,"S T A R M A K E R",101,51,210,24,15,MUTED,true)
    var day=S.day-1
    var info=[["營運日期","第%d天 · %s"%[S.day,Schedule.SHIFTS[S.clock.tick%3]],13,VIOLET,306,223],["公司資金",cash(S.funds),12,GOLD,529,264],["累積粉絲",number(model.total_fans()),10,ROSE,793,209],["公司聲望",str(S.rep),11,MINT,1002,150]]
    for d in info:
        box(ui,d[4],23,1,46,LINE,0)
        image_at(ui,icon(d[2],d[3]),d[4]+21,30,31,31)
        txt(ui,d[0],d[4]+65,13,d[5]-70,25,16,MUTED)
        txt(ui,d[1],d[4]+65,37,d[5]-69,39,(18 if S.day>99 else 21) if d[2]==13 else 24,TEXT if S.funds>=0 or d[2]!=12 else ROSE,true)
    if overlay=="" and page!=6:
        btn(ui,"",306,10,223,73,open_week,Color.TRANSPARENT).tooltip_text="查看未來七天"
        btn(ui,"",529,10,264,73,navigate.bind(5),Color.TRANSPARENT).tooltip_text="查看收支報表"
        btn(ui,"",793,10,209,73,navigate.bind("t8"),Color.TRANSPARENT).tooltip_text="查看粉絲數據"
        btn(ui,"",1002,10,150,73,navigate.bind("titles"),Color.TRANSPARENT).tooltip_text="查看成就稱號"
    btn(ui,"",1170,22,50,50,toggle_sound,Q,GOLD if S.sound else MUTED,18,8).tooltip_text="關閉音樂與音效" if S.sound else "開啟音樂與音效"
    if not S.sound:txt(ui,"×",1201,42,25,22,20,ROSE,true)
    btn(ui,"",1230,22,50,50,open_popup.bind("save"),Q,TEXT,19,7).tooltip_text="存讀檔與設定"
    btn(ui,"?",1290,22,50,50,open_popup.bind("guide"),Q,TEXT,24)
    var next_btn=btn(ui,"下一天 ▶",1356,19,221,56,next_day,GOLD,INK,23)
    next_btn.tooltip_text="依序推進早、午、晚；遇事件先處理再繼續"
    if page==6 or overlay in ["show","group_show","event","ceremony","replay"]:
        next_btn.disabled=true
        pass

const Planner=preload("res://scripts/day_planner.gd")
const DESK=10
const PLAN_NAMES=["年度任務","歌唱團體","練習生","商店宣傳","事件簿","作品製作","粉絲商務","發布會","粉絲數據"]
const NAV_GROUPS=[
    ["人才管理",2,MINT,[["旗下藝人",2],["藝人市場",1],["星探搜尋","scout"],["人才庫","bank"],["練習生","t2"],["自訂藝人",6]]],
    ["演藝工作",3,GOLD,[["培訓通告",3],["工作現場",8],["作品製作","t5"],["歌唱團體","t1"],["頒獎典禮","awards"],["典禮邀約","invite"]]],
    ["粉絲經營",10,ROSE,[["發布會","t7"],["見面會與節目","biz"],["周邊販售","goods"],["粉絲數據","t8"],["商店宣傳","t3"],["音樂試聽","music"]]],
    ["公司管理",0,VIOLET,[["設施建設",4],["收支報表",5],["公司日誌","logs"],["年度任務","t0"],["成就稱號","titles"],["事件簿","t4"]]]
]
var desk_filter=0
var desk_page=0
var priority_page=0
var batch_preview=[]
var batch_skip=[]
var menu_origin=""

func footer():
    box(ui,0,805,1600,95,Color("211a37"),0)
    box(ui,0,805,1600,1,LINE,0)
    var tabs=[["今日排程",DESK,13],["公司地圖",0,0],["旗下藝人",2,2],["培訓通告",3,3],["作品製作","t5",6],["藝人市場",1,1],["全部功能","menu",17]]
    for i in tabs.size():
        var t=tabs[i]
        var active=(page==7 and exp_tab==5) if i==4 else (page==t[1] if i!=6 else overlay=="menu")
        var x=24+i*223
        var color=GOLD if active else (MINT if i==6 else MUTED)
        if active:
            box(ui,x,819,211,65,Color("493657"),17,Color("856070"))
            box(ui,x+63,805,85,4,GOLD,2)
        image_at(ui,icon(t[2],color),x+39,838,26,26)
        txt(ui,t[0],x+77,820,131,62,21,color,true)
        btn(ui,"",x,819,211,65,navigate.bind(t[1]),Color.TRANSPARENT).tooltip_text=t[0]

func navigate(dest):
    if str(dest)=="menu":
        menu_origin=overlay
        overlay="menu"
        render()
        return
    if overlay=="replay" or (overlay=="menu" and menu_origin=="replay"):
        replay_playing=false
        replay_audio.stop()
        replay_audio.stream=null
    overlay=""
    auto_watch=false
    if dest is int:
        if dest==DESK:
            desk_filter=0
            desk_page=0
            priority_page=0
        goto(dest)
        return
    if dest.begins_with("t") and dest.substr(1).is_valid_int():
        var tab=int(dest.substr(1))
        if tab==5:
            prod_gallery_page=0
            go_projects(int(model.person(sel).role))
        elif tab==7:go_press()
        else:
            page=7
            if tab==6:biz_tab=0
            exp_tab_set(tab)
        return
    match dest:
        "scout":page=1;open_scout()
        "bank":page=1;open_bank()
        "invite":go_invitations()
        "awards","titles":page=9;award_tab_pick(0 if dest=="awards" else 2)
        "biz","goods":page=7;biz_tab=1 if dest=="goods" else 0;exp_tab_set(6)
        "logs":page=5;journal_tab(1)
        "music":open_music_library()

func menu_close():
    overlay=menu_origin
    render()

func desk_modal(w,h):
    var dim=box(ui,0,0,1600,900,Color("0c081cde"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    return box(dim,(1600-w)/2,(900-h)/2,w,h,P,24,LINE)

# Multiple simultaneous notices share one review. Only acknowledge what was shown.
var digest=[]
var digest_origin=""
func collect_notices():
    var notices=[]
    for p in S.projects:
        if p.status!="draft":continue
        for i in p.steps.size():
            var t=p.steps[i]
            if t.get("notice","")=="pending" and t.state=="done":
                notices.append(["project",p.id,i,"《"+p.title+"》",Projects.project_stages(p)[i][0]+"完成  ·  品質 %d"%t.quality,"前往企劃"])
    for n in S.showbiz.notices:
        if not n.seen:
            notices.append(["invite",n.series,n.due,Awards.SERIES[int(n.series)][0],"第 %d 天頒獎  ·  "%(int(n.due)+5)+("、".join(n.nominees) if not n.nominees.is_empty() else "留意嘉賓與主持邀約"),"典禮邀約"])
    for i in S.press.size():
        var o=S.press[i]
        if o.status=="open" and not o.get("prompted",false):
            notices.append(["press",i,0,Press.LABELS[int(o.kind)],str(o.title)+"  ·  預算 "+cash(Press.FEES[int(o.kind)]),"查看邀請"])
    for n in S.biz.notices:
        notices.append(["goods",n.id,0,Business.GOODS[int(n.goods)]+"已售完","第 %d 天  ·  售出 %d 件"%[n.day,n.sold],"查看周邊"])
    return notices

func digest_dialog():
    var p=desk_modal(1036,660)
    txt(p,"今日快訊  ·  %d 則"%digest.size(),32,17,951,61,30,GOLD,true)
    txt(p,"前往任一項會將本頁快訊全部標為已讀。待辦企劃與邀約仍可在今日排程查看。",33,80,950,41,20,MUTED)
    var sc=ScrollContainer.new()
    sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    put(p,sc,31,139,977,412)
    var body=Control.new()
    body.custom_minimum_size=Vector2(949,digest.size()*100)
    sc.add_child(body)
    for i in digest.size():
        var n=digest[i]
        var row=box(body,0,i*100,945,90,Q,13)
        txt(row,n[3],18,5,684,40,22,TEXT,true)
        txt(row,n[4],18,45,684,37,18,MUTED)
        btn(row,n[5],711,17,215,56,digest_close.bind(i),P,MINT,20)
    btn(p,"全部已讀，繼續",32,575,970,60,digest_close,GOLD,INK,22)

func digest_close(index=-1):
    var selected=[] if index<0 else digest[index]
    for item in digest:
        match item[0]:
            "project":Projects.acknowledge(model,item[1],item[2])
            "invite":Showbiz.acknowledge(model,item[1],item[2])
            "press":S.press[item[1]]["prompted"]=true
            "goods":Business.acknowledge(model)
    digest=[]
    overlay=digest_origin
    save_now()
    if selected.is_empty():render();return
    match selected[0]:
        "project":desk_project(selected[1])
        "invite":go_invitations()
        "press":press_prompt_index=selected[1];press_prompt_open()
        "goods":
            for i in S.biz.merch.size():
                if int(S.biz.merch[i].id)==int(selected[1]):biz_listing=i;break
            navigate("goods")

func menu_dialog():
    var p=desk_modal(1340,658)
    txt(p,"全部功能",33,18,650,60,32,TEXT,true)
    btn(p,"返回",1160,26,148,48,menu_close,Q,GOLD)
    for i in NAV_GROUPS.size():
        var group=NAV_GROUPS[i]
        var x=32+323*i
        image_at(p,icon(group[1],group[2]),x+4,105,27,27)
        txt(p,group[0],x+45,94,252,48,23,group[2],true)
        for j in group[3].size():
            var item=group[3][j]
            btn(p,item[0],x,157+j*79,304,65,navigate.bind(item[1]),Q,TEXT,21)

func desk_filter_set(i):
    desk_filter=i
    desk_page=0
    render()

func desk_turn(delta,priority=false):
    if priority:priority_page+=delta
    else:desk_page+=delta
    render()

func desk_quick(id,skill):
    var r=model.rest(id) if skill<0 else model.train(id,skill)
    finish(r)

func desk_project(id):
    page=7
    exp_tab=5
    overlay=""
    prod_gallery_pick(int(id))

func desk_watch(id):
    var p=Planner.active_project(model,id)
    if not p.is_empty():desk_project(p.id)
    else:go_work(id)

func desk_action(row):
    match row[2]:
        "publish","stage":desk_project(row[3])
        "press":
            press_prompt_index=int(row[3])
            press_prompt_open()
        "invite":go_invitations()

func desk_row(a,y):
    var st=Schedule.activity(model,a.id)
    var free=Planner.available(model,a)
    var line=box(ui,26,y,1050,91,P,15,LINE)
    var photo=box(line,10,9,73,73,Q,12)
    photo.clip_children=CanvasItem.CLIP_CHILDREN_AND_DRAW
    image_at(photo,portrait(a),0,0,73,73)
    txt(line,model.label(a),100,9,210,37,22,TEXT,true)
    txt(line,("練習生 · " if S.meta.trainees.has(a.id) else "")+a.job,100,47,210,32,17,MUTED)
    btn(line,"",4,4,300,83,open_person.bind(a.id),Color.TRANSPARENT).tooltip_text="查看 "+model.label(a)+" 的檔案"
    var warning=a.fatigue>=65
    txt(line,"疲勞  %d"%a.fatigue,311,13,103,33,17,ROSE if warning else MUTED)
    bar(line,312,55,95,a.fatigue/100.0,ROSE if warning else VIOLET,7)
    if free:
        var skill=Planner.suggested_skill(model,a)
        var can=skill>=0 and model.reason(a,"train")=="" and S.funds>=6000
        txt(line,"建議休息" if warning else "可安排",446,23,123,44,19,ROSE if warning else MINT,true)
        var word="練"+Model.SKILLS[skill]+"  $6,000" if can else ("主項已滿" if skill<0 else ("疲勞過高" if a.fatigue>=80 else "預算不足"))
        btn(line,word,571,19,201,53,desk_quick.bind(a.id,skill) if can else Callable(),Q,MINT,18)
        btn(line,"休息",781,19,95,53,desk_quick.bind(a.id,-1),GOLD if warning else Q,INK if warning else TEXT,19)
        btn(line,"培訓" if S.meta.trainees.has(a.id) else "通告 ›",885,19,149,53,go_work.bind(a.id),Q,GOLD,20)
    else:
        var status=roster_activity(a)
        txt(line,status.label if st.type!="idle" or a.used==S.day else "已預約典禮",445,8,414,38,20,status.color,true)
        txt(line,status.detail,445,45,409,34,17,MUTED)
        var action=open_person.bind(a.id)
        var word="看檔案"
        match st.type:
            "production":action=desk_watch.bind(a.id);word="看企劃"
            "work","ceremony":action=watch_person.bind(a.id);word="看現場"
            "press":action=go_press.bind(a.id);word="看發布會"
            "training":action=go_work.bind(a.id);word="看進度"
        btn(line,word,885,19,149,53,action,Q,MINT,19)

func desk():
    var owned=model.own()
    var free=owned.filter(func(a):return Planner.available(model,a))
    var rows=owned if desk_filter==0 else (free if desk_filter==1 else owned.filter(func(a):return not Planner.available(model,a)))
    var pages=maxi(1,ceili(rows.size()/6.0))
    desk_page=clampi(desk_page,0,pages-1)
    txt(ui,"今日排程",28,112,202,59,33,TEXT,true)
    for i in 3:
        var label=["全部","待安排","已安排"][i]+"  "+str([owned.size(),free.size(),owned.size()-free.size()][i])
        btn(ui,label,230+i*151,120,140,49,desk_filter_set.bind(i),GOLD if desk_filter==i else Q,INK if desk_filter==i else MUTED,19)
    btn(ui,"批次安排",868,118,207,53,open_batch,Q,MINT,21,2)
    for i in mini(6,rows.size()-desk_page*6):desk_row(rows[desk_page*6+i],187+i*99)
    if rows.is_empty():
        txt(ui,"今天都安排好了" if desk_filter==1 else "還沒有安排的行程",26,344,1050,65,29,GOLD,true,CENTER)
        btn(ui,"查看全部藝人",424,436,256,55,desk_filter_set.bind(0),Q,MINT)
    if pages>1:
        btn(ui,"‹",687,120,46,48,desk_turn.bind(-1) if desk_page>0 else Callable(),Q,GOLD)
        txt(ui,"%d/%d"%[desk_page+1,pages],731,120,75,48,18,TEXT,true,CENTER)
        btn(ui,"›",807,120,46,48,desk_turn.bind(1) if desk_page+1<pages else Callable(),Q,GOLD)
    var p=box(ui,1096,116,478,658,P,20,LINE)
    var hero=box(p,1,1,476,123,Q,19)
    hero.clip_contents=true
    var art=image_at(hero,HOME_BG,0,0,476,123)
    art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
    box(hero,0,0,476,123,Color("17112bba"),0)
    for i in 4:
        var label=["七日行事曆","重複昨日","專屬助理","自動推進  ›"][i]
        if i==0 and not S.week.missed.is_empty():label+="  !"
        btn(hero,label,13+(i%2)*229,9+(i/2)*55,218,49,[open_week,open_repeat,open_staff,open_fast][i],P,[GOLD,TEXT,VIOLET,MINT][i],20)
    var items=Planner.priorities(model)
    var count=maxi(1,ceili(items.size()/3.0))
    priority_page=clampi(priority_page,0,count-1)
    txt(p,"待辦事項  %d"%items.size(),22,134,256,48,23,TEXT,true)
    if count>1:
        btn(p,"‹",296,139,44,40,desk_turn.bind(-1,true) if priority_page>0 else Callable(),Q,GOLD)
        txt(p,"%d/%d"%[priority_page+1,count],340,139,70,40,16,TEXT,true,CENTER)
        btn(p,"›",410,139,44,40,desk_turn.bind(1,true) if priority_page+1<count else Callable(),Q,GOLD)
    if items.is_empty():
        var tasks=Model.Seasons.annual_tasks(model)
        txt(p,"目前沒有待處理的企劃或邀約",23,204,432,40,19,MINT)
        if not tasks.is_empty():
            var task=tasks[0]
            txt(p,"年度任務  ·  "+task[1],23,265,434,41,21,GOLD,true)
            txt(p,task[2],23,307,431,66,19,TEXT,false,LEFT,true)
            bar(p,24,384,426,clampf(Model.Seasons.progress(model,task)/float(task[4]),0,1),MINT)
            btn(p,"前往安排  ›",22,412,210,54,task_go.bind(task[3]),Q,MINT,19)
        btn(p,"全部任務",242,412,211,54,go_task_board,Q,TEXT,19)
    for i in mini(3,items.size()-priority_page*3):
        var item=items[priority_page*3+i]
        var row=box(p,19,192+i*95,440,84,Q,13)
        txt(row,item[0],14,5,374,38,20,TEXT,true)
        txt(row,item[1],15,43,380,32,17,GOLD if item[2]=="publish" else MINT)
        txt(row,"›",391,13,38,55,27,GOLD,true,CENTER)
        btn(row,"",0,0,440,84,desk_action.bind(item),Color.TRANSPARENT)
    var pins=pin_catalog()
    txt(p,"常用功能",22,478,208,38,18,MUTED,true)
    btn(p,"自訂",353,479,105,35,open_pins,Q,VIOLET,17)
    for i in 4:
        var item=pins[S.week.shortcuts[i]]
        btn(p,item[0],19+(i%2)*226,522+(i/2)*62,214,53,navigate.bind(item[1]),Q,[MINT,VIOLET,ROSE,GOLD][i],19)
    
var repeating=false
func open_repeat():
    batch_skip=[]
    repeating=true
    batch_preview=Week.repeatable(model)
    if batch_preview.is_empty():
        toast("昨天沒有可沿用的個人訓練、休息或單日通告，或藝人已另有安排")
        return
    overlay="batch"
    render()

func open_batch():
    repeating=false
    batch_skip=[]
    batch_preview=Planner.batch(model)
    if batch_preview.is_empty():
        toast("沒有可批次安排的人選。進行中的企劃、委託與行程會自動保留。")
        return
    overlay="batch"
    render()

func batch_confirm():
    var r=Week.repeat_today(model,batch_preview,batch_skip) if repeating else Planner.apply(model,batch_preview,batch_skip)
    overlay=""
    finish(r)

func update_batch_summary(summary,confirm):
    var chosen=batch_preview.filter(func(row):return row.id not in batch_skip)
    var cost=Week.fees(chosen)
    summary.text="已選 %d / %d 人   ·   訓練費 %s   ·   點選姓名可保留空檔"%[chosen.size(),batch_preview.size(),cash(cost)]
    confirm.disabled=chosen.is_empty() or (cost>0 and cost>S.funds)
    confirm.text="至少選擇一人" if chosen.is_empty() else ("訓練預算不足" if confirm.disabled else "確認安排")

func toggle_batch_artist(id,cell,summary,confirm):
    if id in batch_skip:batch_skip.erase(id)
    else:batch_skip.append(id)
    cell.text="加入" if id in batch_skip else "略過"
    cell.get_parent().modulate.a=0.64 if id in batch_skip else 1.0
    update_batch_summary(summary,confirm)

func batch_dialog():
    var p=desk_modal(1060,696)
    txt(p,"重複昨日安排" if repeating else "確認今日排程",33,16,710,58,30,GOLD,true)
    txt(p,"沿用個人訓練與休息。單日通告會改簽同類新作品，簽約金另計。已有行程、委託及企劃的藝人會略過。" if repeating else "優先練主職能力，疲勞達 65 或主項已滿時休息。已有行程、委託或負責企劃的藝人會保留原安排。",34,79,986,71,19,MUTED,false,LEFT,true)
    var list=ScrollContainer.new()
    list.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    put(p,list,31,158,999,382)
    var body=Control.new()
    body.custom_minimum_size=Vector2(960,ceili(batch_preview.size()/2.0)*65)
    list.add_child(body)
    var summary=txt(p,"",33,545,993,48,21,GOLD,true)
    btn(p,"取消",33,608,320,58,back,Q,TEXT)
    var confirm=btn(p,"確認安排",370,608,656,58,batch_confirm,GOLD,INK,22)
    for i in batch_preview.size():
        var row=batch_preview[i]
        var line=box(body,(i%2)*490,(i/2)*65,480,57,Q,12)
        txt(line,model.label(model.person(row.id)),16,0,198,57,19,TEXT,true)
        txt(line,Week.title(model,row.skill)+("  $6,000" if row.skill in range(8) else ""),217,0,173,57,18,MINT,true,RIGHT)
        var cell=txt(line,"加入" if row.id in batch_skip else "略過",394,0,85,57,17,GOLD,true,CENTER)
        line.modulate.a=0.64 if row.id in batch_skip else 1.0
        btn(line,"",0,0,480,57,toggle_batch_artist.bind(row.id,cell,summary,confirm),Color.TRANSPARENT)
    update_batch_summary(summary,confirm)

func toggle_sound():
    S.sound=not S.sound
    if overlay=="replay":
        replay_muted=not S.sound
        replay_audio.volume_db=-80 if replay_muted else -10
    save_now()
    render()
func open_popup(code):
    handoff["return"]=overlay
    if code=="sign":
        offer_premium=0
        contract_renew=false
        contract_years=1
        contract_amount=str(model.Contracts.suggested(model,model.person(focus_id)))
    overlay=code
    if code in ["save","advance","guide","construct","sign","reset","import"]:
        modal()
    else: render()
func close_popup():
    overlay=handoff.get("return","")
    render()
func next_day(n=1):
    var old=S.funds
    var r=model.next_full_day() if n==1 else model.advance(n)
    if overlay=="show":overlay=""
    render()
    if not S.week.missed.is_empty():r.msg+=" · 有預排未執行，請看行事曆"
    toast(r.msg+("  ·  資金變動 "+cash(S.funds-old) if old!=S.funds else ""))
    save_now()

# Opening and founder selection
func reset_founder_form():
    founder_form={"name":"林星澄","company":"星途經紀公司","gender":0,"role":2,"mode":"custom","stats":[40,40,40,40,40,40,40,40],"portrait":99}

func opening_bg():
    image_at(ui,HOME_BG,0,0,1600,900)
    box(ui,0,0,1600,900,Color("181329df"),0)

func intro_screen():
    opening_bg()
    var p=box(ui,310,130,980,640,Color("251d3af4"),30,Color("b68c67"))
    image_at(p,EMBLEM,40,35,72,72)
    txt(p,"星途製作人  /  STARMAKER",132,37,792,68,28,GOLD,true)
    txt(p,"新的舞台，即將揭幕",40,115,900,65,42,TEXT,true)
    txt(p,"早已在演藝圈闖出名號的你，決定帶著多年累積的舞台經驗與人脈，創立自己的經紀公司。從今天起，你將同時站上舞台，也帶領新一代明星走向星途。",42,187,894,105,23,MUTED,false,LEFT,true)
    txt(p,"創辦人姓名",43,304,215,48,21,TEXT,true)
    input(p,founder_form.name,"輸入姓名",266,300,650,55,founder_text.bind("name"))
    txt(p,"公司名稱",43,382,215,48,21,TEXT,true)
    input(p,founder_form.company,"輸入經紀公司名稱",266,378,650,55,founder_text.bind("company"))
    txt(p,"下一步選擇創建老闆角色，或使用職涯預設。",43,466,870,52,20,MINT)
    btn(p,"選擇老闆角色   ›",43,540,874,69,intro_next,GOLD,INK,24)

func founder_text(value,key):
    founder_form[key]=value

func intro_next():
    if founder_form.name.strip_edges().length()<2 or founder_form.company.strip_edges().length()<2:
        toast("姓名與公司名稱至少需要 2 個字")
        return
    flow="founder"
    render()

func founder_screen():
    opening_bg()
    var p=box(ui,25,35,1550,827,Color("251d3af5"),25,LINE)
    txt(p,"創辦人形象設定",28,15,690,65,35,GOLD,true)
    txt(p,"自創角色每項起始 40，總配點 320。預設角色擁有較高的主職能力。",28,78,1450,46,21,MUTED)
    poster(p,{"face":founder_form.portrait,"age":27},30,137,333,500)
    txt(p,founder_form.name,33,643,370,48,29,TEXT,true,CENTER)
    btn(p,"女",31,700,113,52,founder_gender.bind(0),GOLD if founder_form.gender==0 else Q,INK if founder_form.gender==0 else TEXT)
    btn(p,"男",151,700,113,52,founder_gender.bind(1),GOLD if founder_form.gender==1 else Q,INK if founder_form.gender==1 else TEXT)
    btn(p,"選形象",271,700,133,52,open_founder_portraits,Q,GOLD)
    var q=box(p,425,137,1086,615,P,20,LINE)
    for i in 2:
        btn(q,["自創角色","職涯預設"][i],18+i*261,15,245,53,founder_mode.bind(["custom","preset"][i]),GOLD if founder_form.mode==["custom","preset"][i] else Q,INK if founder_form.mode==["custom","preset"][i] else TEXT)
    txt(q,"主職",19,79,83,49,20,MUTED,true)
    for i in 4:
        btn(q,Model.ROLES[i],102+i*240,78,226,50,founder_role.bind(i),GOLD if founder_form.role==i else Q,INK if founder_form.role==i else TEXT,20)
    var custom=founder_form.mode=="custom"
    var remain=320-founder_form.stats.reduce(func(a,b):return a+b,0)
    txt(q,("剩餘配點 %d / 320  ·  先降低其他項目即可調高，每次 5 點"%remain) if custom else "預設主職能力 74 / 65 / 61，其他能力 45–55。",20,138,1040,46,20,MINT,true)
    for i in 8:
        var x=19+(i%2)*527
        var y=193+(i/2)*91
        var cell=box(q,x,y,512,80,Q,14)
        var val=int(founder_form.stats[i]) if custom else int(founder_preset()[i])
        txt(cell,Model.SKILLS[i],14,8,99,40,20,TEXT,true)
        txt(cell,val,115,8,65,40,22,GOLD,true,CENTER)
        bar(cell,15,59,274,val*.01,VIOLET)
        if custom:
            btn(cell,"−",325,13,78,51,founder_tune.bind(i,-5) if val>30 else Callable(),P,TEXT,22)
            btn(cell,"＋",414,13,78,51,founder_tune.bind(i,5) if val<55 and remain>=5 else Callable(),P,TEXT,22)
    btn(p,"‹ 返回開場",427,766,250,49,founder_back,Q,TEXT)
    btn(p,"成立公司，查看四大將   ›",702,766,809,49,founder_confirm,GOLD,INK,22)

func founder_preset():
    var a=[48,48,48,48,48,55,45,48]
    var core=Model.CORE[founder_form.role]
    for i in 3:a[core[i]]=[74,65,61][i]
    return a

func founder_gender(g):
    founder_form.gender=g
    founder_form.portrait=99+g
    render()
func founder_mode(m):
    founder_form.mode=m
    render()
func founder_role(r):
    founder_form.role=r
    render()
func founder_tune(i,n):
    founder_form.stats[i]+=n
    render()
func founder_back():
    flow="intro"
    render()
func open_founder_portraits():
    founder_look_page=0
    flow="portraits"
    render()
func founder_portraits():
    opening_bg()
    txt(ui,"選擇創辦人形象",33,15,900,61,32,GOLD,true)
    btn(ui,"‹ 返回設定",1325,18,240,55,founder_back_from_portraits,Q,TEXT)
    image_at(ui,FOUNDER_ART[founder_form.gender],34,109,365,487)
    btn(ui,"使用專屬形象",35,629,365,62,founder_pick.bind(99+founder_form.gender),Q,GOLD)
    var choices=[]
    for a in model.catalog.artists:
        if a.face not in [96,97,98,99,100,101] and a.gender==founder_form.gender:choices.append(int(a.face))
    choices=Array(choices.reduce(func(out,id):
        if not out.has(id):out.append(id)
        return out,[]))
    var pages=maxi(1,ceili(choices.size()/30.0))
    founder_look_page=clampi(founder_look_page,0,pages-1)
    for j in mini(30,choices.size()-founder_look_page*30):
        var id=choices[founder_look_page*30+j]
        var x=430+(j%10)*112
        var y=108+(j/10)*157
        box(ui,x-3,y-3,108,137,GOLD if founder_form.portrait==id else Q,8)
        image_at(ui,face(id),x,y,102,126)
        btn(ui,"",x,y,102,126,founder_pick.bind(id),Color.TRANSPARENT)
    txt(ui,"選取後返回角色設定。  %d / %d"%[founder_look_page+1,pages],432,610,700,51,22,MUTED)
    btn(ui,"‹",1190,610,130,51,founder_look_turn.bind(-1) if founder_look_page>0 else Callable(),Q,GOLD)
    btn(ui,"›",1330,610,130,51,founder_look_turn.bind(1) if founder_look_page+1<pages else Callable(),Q,GOLD)
func founder_look_turn(d):
    founder_look_page+=d
    render()
func founder_pick(id):
    founder_form.portrait=id
    flow="founder"
    render()
func founder_back_from_portraits():
    flow="founder"
    render()
func founder_confirm():
    var r=model.found_company(founder_form.name,founder_form.company,founder_form.gender,founder_form.role,founder_form.mode,founder_form.stats,founder_form.portrait)
    if not r.ok:toast(r.msg);return
    sel="BOSS"
    flow="lineup"
    lineup_return=false
    banner_index=0
    save_now()
    render()

func show_lineup():
    banner_index=0
    lineup_return=true
    flow="lineup"
    render()
func close_lineup():
    flow=""
    overlay=""
    page=0 if lineup_return else DESK
    render()
    save_now()
func poster(p,a,x,y,w,h):
    var frame=box(p,x,y,w,h,Color("302642"),15,GOLD)
    frame.clip_contents=true
    var pic=image_at(frame,portrait(a),0,0,w,h)
    pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    if a.face>=96 and a.face<=101:
        if int(a.get("age",20))<30:pic.texture=face(a.face)
        else:pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
    if a.face>=99 and a.face<=101:
        var logo_w=w*.45
        image_at(frame,LOGO,w-logo_w-9,10,logo_w,logo_w*91.0/195.0)
    return frame

func banner_pick(i):
    banner_index=i
    render()

func lineup_screen():
    opening_bg()
    txt(ui,"明星名鑑  /  人物立繪",34,22,950,67,38,GOLD,true)
    txt(ui,S.founder.company+"  ·  四大將與創辦人",36,88,1180,44,21,MUTED)
    var ids=model.featured()
    if ids.is_empty():return
    banner_index=clampi(banner_index,0,ids.size()-1)
    var a=model.person(ids[banner_index])
    poster(ui,a,85,137,425,637)
    for i in ids.size():
        var b=model.person(ids[i])
        var thumb=box(ui,531,137+i*126,101,117,Color("332a4c"),11,GOLD if i==banner_index else LINE)
        var im=image_at(thumb,portrait(b),5,5,91,107)
        im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        btn(thumb,"",0,0,101,117,banner_pick.bind(i),Color.TRANSPARENT)
    var p=box(ui,670,137,875,637,Color("261e3bef"),23,LINE)
    chip(p,"創辦人兼藝人" if a.id=="BOSS" else "四大將 · "+Model.ROLES[a.role],30,27,231,GOLD,Color("43334e"),19,40)
    txt(p,model.label(a),30,83,800,78,43,TEXT,true)
    txt(p,Model.ROLES[a.role]+"   ·   "+a.region+"   ·   "+a.specialty,32,160,800,45,24,MINT,true)
    txt(p,a.bio,32,218,790,91,23,TEXT,false,LEFT,true)
    box(p,31,323,810,1,LINE,0)
    txt(p,"主職綜合能力  "+str(model.score(a,a.role)),32,341,780,47,25,GOLD,true)
    txt(p,"職涯知名度  "+number(Jobs.fame(a,a.role))+"   ·   粉絲 "+number(a.fans),32,395,790,43,22,MUTED)
    for i in 4:
        var cell=box(p,32+i%2*400,454+(i/2)*63,382,52,Q,11)
        txt(cell,Model.SKILLS[i]+"  "+str(a.stats[i]),13,3,345,46,20,TEXT,true)
    btn(p,"查看完整檔案",32,587,382,43,lineup_profile.bind(a.id),Q,GOLD,19)
    btn(ui,"返回經紀公司   ›" if lineup_return else "開始安排今日行程   ›",1000,798,545,66,close_lineup,GOLD,INK,23)

func lineup_profile(id):
    flow=""
    page=2
    open_person(id)
    save_now()

func home():
    var owned=model.own()
    txt(ui,S.founder.company+"   /   總部",29,101,345,40,20,TEXT,true)
    txt(ui,("製作人稱號 · "+Showbiz.title_name(model)) if Showbiz.title_name(model)!="" else "點選小人查看檔案，點選房間管理設施",380,101,490,40,17,MUTED,false,CENTER)
    var page_count=ceili(owned.size()/6.0)
    map_page=clampi(map_page,0,page_count-1)
    if page_count>1:
        btn(ui,"‹",961,103,44,36,map_turn.bind(-1),Q,MUTED,25)
        txt(ui,"%d / %d"%[map_page+1,page_count],1006,101,96,40,19,TEXT,true,CENTER)
        btn(ui,"›",1101,103,44,36,map_turn.bind(1),Q,MUTED,25)
    else:
        chip(ui,"1F + 2F    ·    %d 人在館"%mini(6,owned.size()+3),930,107,216,MINT,Q,16,30)
    box(ui,22,144,1128,642,Q,15,Color("a77966"))
    var stage=box(ui,26,149,1120,632,DEEP,12)
    stage.clip_contents=true
    image_at(stage,HOME_BG,0,0,1120,632)
    var assigned={}
    var visitors=[]
    for i in 6:
        var xx=373*(i%3)
        var yy=311*(i/3)
        btn(stage,"",xx+4,yy+4,368,303,open_room.bind(i),Color.TRANSPARENT)
        var level=S.rooms[i]
        var width=[154,154,154,202,202,176][i]
        var tag=box(stage,xx+16,yy+17,width,36,Color("1b142ced"),12,Color("ffffff37"))
        txt(tag,Model.ROOM[i],12,0,width-68,36,17,TEXT,true)
        txt(tag,("Lv."+str(level) if level else "外租"),width-64,0,55,36,15,GOLD if level else MUTED,true,CENTER)
    var fx=FX.new()
    put(stage,fx,0,0,1120,632)
    var crew=owned.slice(map_page*6,map_page*6+6).filter(func(a):return not Schedule.busy(model,a.id))
    crew.sort_custom(func(a,b):return a.used==S.day and b.used!=S.day)
    for a in crew:
        var tr=Schedule.training(model,a.id)
        var room=5 if a.fatigue>=45 else [1,3,3,4][a.role]
        if not tr.is_empty():room=2 if tr.group!="" else [1,2,3,4,4,5,1,2][int(tr.skill)]
        while assigned.has(room):room=(room+1)%6
        assigned[room]=a
    for i in 6:
        var a=assigned.get(i,{})
        var visit=false
        if a.is_empty():continue
        var x=373*(i%3)+136
        var y=311*(i/3)+135
        var busy_now=false
        var training=not Schedule.training(model,a.id).is_empty()
        var anim=["idle","pop","dance","film","host","idle"][i] if training else "idle"
        var who=model.label(a)
        if who.length()>8:who=who.split(" ")[0].left(8)
        var c=doll(stage,a,x,y,100,anim,open_person.bind(a.id),who,0.0 if training else 91.0)
        c.accent=GOLD if not visit else MINT
        if visit:
            var v=chip(c,["新人","合作","他社"][a.kind],27,-20,50,MINT,Color("211d36ea"),13,23)
        elif training:chip(c,"休息中" if Schedule.training(model,a.id).get("rest",false) else "練習中",14,-22,72,ROSE,Color("211d36ea"),14,25)
        c.tooltip_text=Model.LABELS[a.kind]+"  ·  "+a.name+"  ·  "+a.job
    var pane=box(ui,1170,113,407,674,P,22,LINE)
    var ready=owned.filter(func(a):return not Schedule.occupied(model,a.id) and a.used!=S.day and a.fatigue<80)
    txt(pane,"藝人動態",23,13,193,47,26,TEXT,true)
    chip(pane,"%d / %d 可安排"%[ready.size(),owned.size()],236,12,150,MINT)
    var ids=model.featured()
    for a in owned:
        if not ids.has(a.id):ids.append(a.id)
    var pages=maxi(1,ceili(ids.size()/4.0))
    activity_page=clampi(activity_page,0,pages-1)
    if pages>1:
        btn(pane,"‹",263,51,35,23,activity_turn.bind(-1),Q,GOLD,15)
        txt(pane,"%d/%d"%[activity_page+1,pages],300,51,43,23,13,MUTED,true,CENTER)
        btn(pane,"›",345,51,35,23,activity_turn.bind(1),Q,GOLD,15)
    for i in mini(4,ids.size()-activity_page*4):
        var a=model.person(ids[activity_page*4+i])
        var st=Schedule.activity(model,a.id)
        var y=77+i*70
        var p=box(pane,16,y,375,65,Q,13,GOLD if a.id=="BOSS" else Color.TRANSPARENT)
        doll(p,a,9,0,47)
        txt(p,model.label(a),71,1,194,27,18,TEXT,true)
        if st.type!="idle":
            txt(p,st.label,71,27,197,20,15,MINT if st.type=="work" else ROSE)
            txt(p,"剩餘 "+st.left,71,46,197,18,13,MUTED)
        else:
            txt(p,"今日已安排" if a.used==S.day else ("創辦人 · "+a.job if a.id=="BOSS" else a.job),71,31,197,29,15,MUTED)
        var action=go_press.bind(a.id) if st.type=="press" else (watch_person.bind(a.id) if st.type in ["work","ceremony"] else (desk_watch.bind(a.id) if st.type=="production" else go_work.bind(a.id)))
        btn(p,"現場" if st.type=="work" else ("練習" if st.type=="training" else ("休息中" if st.type=="rest" else ("製作中" if st.type=="production" else "安排"))),278,11,84,43,action,Color("554268"),GOLD,18)
    btn(pane,"✦  四大將與創辦人",23,364,361,47,show_lineup,Q,GOLD,19)
    box(pane,23,421,361,1,LINE,0)
    var tasks=Model.Seasons.annual_tasks(model)
    txt(pane,"年度任務",24,432,240,33,18,MUTED,true)
    txt(pane,"第 %d 年"%int(S.seasons.year),282,432,96,34,18,GOLD,true,RIGHT)
    var completed=S.meta.claims.size() if int(S.seasons.year)==1 else S.seasons.claims.size()
    var total=Model.Production.TASKS.size() if int(S.seasons.year)==1 else completed+tasks.size()
    bar(pane,24,469,355,float(completed)/maxi(1,total),GOLD,6)
    var task=tasks[0] if not tasks.is_empty() else ["本年任務已完成","","本年度獎勵已全部領取。"]
    txt(pane,task[1]+"   ›",24,483,362,39,23,GOLD,true)
    txt(pane,task[2],25,524,360,36,17,TEXT)
    btn(pane,"",12,480,383,82,go_task_board,Color.TRANSPARENT)
    box(pane,23,572,361,1,LINE,0)
    txt(pane,"公司快訊",24,580,200,38,18,ROSE,true)
    if S.log.size()>0:txt(pane,S.log[0].text,24,617,357,65,17,TEXT,false,LEFT,true)

func activity_turn(d):
    var pages=maxi(1,ceili(model.own().size()/4.0))
    activity_page=posmod(activity_page+d,pages)
    render()

func map_turn(d):
    map_page=posmod(map_page+d,ceili(model.own().size()/6.0))
    render()

func task_go(key):
    match key:
        "signed":go_market(0)
        "joint":go_market(1)
        "trainees","graduated":navigate("t2")
        "campaigns","purchases","fans":navigate("t3")
        "group_shows":navigate("t1")
        "trained","days":navigate(DESK)
        _:
            var role=int(key.substr(4)) if key.begins_with("role") else -1
            for a in model.own():
                if Planner.available(model,a) and not S.meta.trainees.has(a.id) and (role<0 or role in [a.role,a.sub]):
                    sel=a.id
                    break
            if role<0:go_work(sel)
            else:
                page=3
                career_id=role
                overlay=""
                render()

func go_task_board():
    page=7
    exp_tab=0
    exp_page=0
    overlay=""
    render()

func open_room(i):
    room_focus=i
    goto(4)

func go_work(id):
    sel=id
    goto(3)

func open_person(id):
    profile_from_bank=overlay=="bank"
    focus_id=id
    var a=model.person(id)
    if a.kind==3: sel=id
    elif model.person(sel).used==S.day:
        for member in model.own():
            if member.used!=S.day:
                sel=member.id
                break
    overlay="profile"
    render()

func go_market(k):
    kind_filter=k
    job_filter=-1
    region_filter=-1
    filter_text=""
    goto(1)

func section(title,desc):
    txt(ui,title,33,105,480,58,31,TEXT,true)
    txt(ui,desc,490,109,1075,48,19,MUTED,false,RIGHT)

func select_field(p,names,idx,x,y,w,h,cb):
    var c=OptionButton.new()
    c.fit_to_longest_item=false
    c.clip_text=true
    c.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
    c.add_theme_font_size_override("font_size",19)
    c.add_theme_constant_override("arrow_margin",12)
    for k in ["normal","pressed","hover","focus"]:
        var st=style(Q if k!="hover" else LINE,13,LINE)
        st.content_margin_left=16
        c.add_theme_stylebox_override(k,st)
    var pop=c.get_popup()
    pop.add_theme_stylebox_override("panel",style(DEEP,8,LINE))
    pop.add_theme_font_override("font",F)
    pop.add_theme_font_size_override("font_size",19)
    pop.add_theme_constant_override("v_separation",12)
    for word in names:c.add_item(word)
    c.select(idx)
    c.item_selected.connect(cb)
    return put(p,c,x,y,w,h)

func input(p,value,hint,x,y,w,h,cb,max_len=24):
    var c=LineEdit.new()
    c.text=value
    c.placeholder_text=hint
    c.max_length=max_len
    c.clear_button_enabled=true
    c.add_theme_font_size_override("font_size",19)
    for k in ["normal","focus"]:
        var st=style(DEEP,12,GOLD if k=="focus" else LINE)
        st.content_margin_left=16
        st.content_margin_right=12
        c.add_theme_stylebox_override(k,st)
    c.text_changed.connect(cb)
    return put(p,c,x,y,w,h)

func market():
    txt(ui,"藝人市場",33,105,480,58,31,TEXT,true)
    btn(ui,"人才庫 · "+str(S.scouting.shortlist.size()),890,110,260,49,open_bank,Q,MINT,20)
    btn(ui,"星探中心  ›",1177,110,391,49,open_scout,Q,GOLD,22)
    for i in 3:
        var n=S.people.values().filter(func(a):return a.kind==i and Scout.stage(model,a.id)>0).size()
        var active=i==kind_filter
        btn(ui,["新人簽約","業界合作","他社挖角"][i]+"   "+str(n),28+185*i,176,172,54,filter_by.bind(i,-2,-2),[GOLD,MINT,ROSE][i] if active else Q,INK if active else TEXT,20)
    select_field(ui,["全部職涯"]+Model.ROLES,job_filter+1,629,176,225,54,filter_job)
    select_field(ui,["全部市場"]+model.catalog.regions,region_filter+1,869,176,218,54,filter_region)
    search_input=input(ui,filter_text,"搜尋姓名、公司、作品或專長",1102,176,468,54,search)
    draw_cards()

func filter_job(i):
    filter_by(-2,i-1,-2)
func filter_region(i):
    filter_by(-2,-2,i-1)
func filter_by(k,j,r):
    if k!=-2:kind_filter=k
    if j!=-2:job_filter=j
    if r!=-2:region_filter=r
    offset=0
    render()
func search(word):
    filter_text=word
    offset=0
    draw_cards()

func person_card(parent,a,x,y,w,h):
    var p=box(parent,x,y,w,h,P,18,LINE)
    box(p,10,10,107,h-20,Q,14)
    doll(p,a,12,14,103)
    var col=[GOLD,MINT,ROSE,VIOLET][a.kind]
    txt(p,model.label(a),135,10,w-150,38,22,TEXT,true)
    txt(p,a.region+"   ·   "+a.job,135,45,w-145,28,17,col)
    var intel=Scout.stage(model,a.id)
    if a.kind==3:
        var st=roster_activity(a)
        var status=txt(p,st.label,135,75,w-148,32,17,st.color,true)
        status.tooltip_text=st.label
        txt(p,st.detail if st.detail!="" else "粉絲  "+number(a.fans),135,111,w-148,32,16,MUTED)
    else:
        txt(p,("情報 · "+Scout.STAGES[intel]) if intel<4 else a.specialty,135,81,w-148,27,15,MUTED)
        var line=["簽約  "+cash(model.price(a)),"合作  "+cash(a.price),"默契 %d  ·  "%a.bond+("可轉會" if a.bond>=40 or S.day>=a.expiry else "約剩 %d 天"%(a.expiry-S.day)),"粉絲  "+number(a.fans)][a.kind]
        if intel<3:line="天賦與報價待評估"
        txt(p,line,135,114,w-153,30,17,TEXT,true)
    var hit=btn(p,"",0,0,w,h,open_person.bind(a.id),Color.TRANSPARENT)
    hit.tooltip_text=(roster_activity(a).label+" · "+roster_activity(a).detail) if a.kind==3 else a.agency+"   /   "+a.name

# Shared by roster cards and their tooltips.
func roster_activity(a):
    var st=Schedule.activity(model,a.id)
    if st.type!="idle":
        return {"label":st.label,"detail":"剩餘 "+st.left,"color":MINT if st.type=="rest" else GOLD}
    if int(a.used)==int(S.day):
        return {"label":"今日已完成","detail":str(a.last),"color":VIOLET}
    var detail="粉絲  "+number(a.fans)
    if S.delegations.has(a.id):detail="委託訓練尚餘 %d 次"%int(S.delegations[a.id].remaining)
    return {"label":"待命中","detail":detail,"color":MINT}

func draw_cards():
    if is_instance_valid(cards):cards.queue_free()
    cards=put(ui,Control.new(),0,240,1600,555)
    var result_list=[]
    for a in S.people.values():
        if a.kind!=kind_filter or Scout.stage(model,a.id)==0:continue
        if region_filter>=0 and a.region!=model.catalog.regions[region_filter]:continue
        if job_filter>=0 and a.role!=job_filter:continue
        if filter_text.strip_edges()!="" and (a.name+a.agency+a.specialty+a.title).findn(filter_text.strip_edges())<0:continue
        result_list.append(a)
    var total=result_list.size()
    if offset>=total:offset=maxi(0,offset-12)
    if total==0:
        txt(cards,"這組條件下沒有藝人",300,130,1000,66,30,MUTED,true,CENTER)
        btn(cards,"清除篩選",702,220,200,56,go_market.bind(kind_filter),GOLD,INK)
    for i in mini(12,total-offset):
        person_card(cards,result_list[i+offset],28+i%4*390,3+i/4*169,374,157)
    txt(cards,"共 %d 位  ·  %s"%[total,["支付簽約金後可立即安排訓練。","邀請對方與旗下藝人同台，演出後各自維持原合約。","合作累積 40 默契或等合約到期，再談轉會。"][kind_filter]],33,506,1050,48,18,MUTED)
    pager(cards,offset/12,total,12,506,change_market)

func change_market(n):
    offset=n*12
    draw_cards()
func pager(p,n,total,per,y,cb):
    var pages=maxi(1,ceili(total/float(per)))
    btn(p,"上一頁",1205,y,105,46,cb.bind(n-1) if n>0 else Callable(),Q,GOLD,18)
    txt(p,"%d / %d"%[n+1,pages],1316,y,133,46,19,TEXT,true,CENTER)
    btn(p,"下一頁",1460,y,106,46,cb.bind(n+1) if n<pages-1 else Callable(),Q,GOLD,18)

func roster():
    var own=model.own()
    section("旗下藝人     %d / 24"%own.size(),"卡片顯示目前行程與剩餘時間 · 點選查看藝人檔案")
    for i in mini(12,own.size()-roster_page*12):
        person_card(ui,own[roster_page*12+i],28+i%4*390,199+i/4*176,374,157)
    if own.size()<12:
        var j=own.size()
        btn(ui,"＋   招募藝人",28+j%4*390,199+j/4*176,374,157,go_market.bind(0),P,GOLD,23)
    pager(ui,roster_page,own.size(),12,735,roster_flip)
func roster_flip(n):
    roster_page=n
    render()

func profile_turn(direction):
    var members=model.own()
    var ids=members.map(func(a):return a.id)
    var ix=ids.find(focus_id)
    if ix<0 or ids.is_empty():return
    var next=posmod(ix+direction,ids.size())
    focus_id=ids[next]
    sel=focus_id
    roster_page=next/12
    render()

func back():
    if overlay=="profile" and profile_from_bank:
        profile_from_bank=false
        overlay="bank"
    else:overlay=""
    render()

func profile():
    var a=model.person(focus_id)
    if a.kind!=3:
        scout_profile(a)
        return
    var col=[GOLD,MINT,ROSE,VIOLET][a.kind]
    var members=model.own()
    var ix=members.map(func(member):return member.id).find(a.id)
    if ix>=0:
        btn(ui,"‹ 上一位",508,114,105,48,profile_turn.bind(-1) if members.size()>1 else Callable(),Q,GOLD,18)
        txt(ui,"%d / %d"%[ix+1,members.size()],618,115,82,46,18,MUTED,true,CENTER)
        btn(ui,"下一位 ›",704,114,105,48,profile_turn.bind(1) if members.size()>1 else Callable(),Q,GOLD,18)
    btn(ui,"‹   返回"+PAGES[page],27,113,207,49,back,Q,TEXT,19)
    txt(ui,"藝人檔案  /  "+a.id,258,115,244,44,21,MUTED)
    btn(ui,"姓名／藝名與資料",825,114,200,48,open_rename,Q,VIOLET,18)
    if not Schedule.busy(model,a.id):btn(ui,"修改造型",1035,114,135,48,edit_person.bind(a),Q,VIOLET,18)
    if a.has("deal"):btn(ui,"合約／續約",1180,114,160,48,open_renewal,Q,MINT,18)
    var activity=Schedule.activity(model,a.id)
    if activity.type in ["work","ceremony"]:btn(ui,"觀看工作現場",1350,114,218,48,watch_person.bind(a.id),Q,MINT,19)
    elif activity.type=="press":btn(ui,"發布會現場",1350,114,218,48,go_press.bind(a.id),Q,MINT,19)
    elif activity.type=="production":btn(ui,"製作企劃",1350,114,218,48,desk_watch.bind(a.id),Q,MINT,19)
    var card=box(ui,28,179,449,600,P,20,LINE)
    if a.face>=99 and a.face<=101:
        poster(card,a,3,4,443,591)
    elif a.face>=96 and a.face<=101:
        image_at(card,portrait(a),3,4,443,591)
    else:
        image_at(card,portrait(a),10,10,429,429)
        txt(card,a.name,24,449,401,49,30,TEXT,true,CENTER)
        txt(card,a.agency+"   /   "+a.region,22,505,405,37,20,MUTED,false,CENTER)
        chip(card,a.job+"    ·    "+a.specialty,32,551,385,col,Q,18,36)
    var bio=box(ui,496,179,557,600,P,19,LINE)
    txt(bio,model.label(a),24,15,406,56,34,TEXT,true)
    chip(bio,Model.LABELS[a.kind],425,28,103,col,Q,19,35)
    txt(bio,"%s    ·    %s    ·    %d 歲    ·    %s"%[a.region,a.job,a.age,Model.TRAITS[a.trait]],26,78,512,39,20,col)
    var sub_text="   /   副職 "+Model.ROLES[int(a.sub)] if a.get("sub",-1)>=0 else ""
    var agency_text=a.agency if a.get("former","") in ["","自由身"] else "轉自 "+str(a.former)
    txt(bio,("本名 "+a.name+"  ·  " if a.stage!="" else "")+agency_text+"  ·  "+a.specialty+sub_text,25,121,508,35,19,MUTED)
    txt(bio,"Lv.%d %s  ·  口碑 %d  ·  敬業度 %d (%s)"%[Talent.level(a)+1,Talent.TITLES[Talent.level(a)],a.reputation,a.professional,Talent.GRADES[a.professional_grade]],25,158,506,48,18,MINT,false,LEFT,true)
    txt(bio,Model.Aging.label(a.age)+"  ·  距生日 "+str(int(a.next_birthday)-int(S.day))+" 天",25,207,506,34,17,MUTED)
    box(bio,24,251,506,1,LINE,0)
    txt(bio,("試鏡作品" if a.kind==0 else "代表作品")+"     《"+a.title+"》",24,262,510,45,20,GOLD,true)
    txt(bio,"粉絲   "+number(a.fans)+"    /    累積收入   "+cash(a.earned),25,313,505,38,18,MUTED)
    for i in 8:
        var x=25+i%2*261
        var y=369+(i/2)*53
        txt(bio,Model.SKILLS[i]+" "+Talent.GRADES[a.grades[i]],x,y,105,33,16,TEXT)
        bar(bio,x+107,y+10,76,a.stats[i]/float(Talent.cap(a,i)),col)
        bar(bio,x+107,y+22,76,a.skill_xp[i]*.01,MINT,4)
        txt(bio,str(a.stats[i])+"/"+str(Talent.cap(a,i)),x+183,y,72,33,15,TEXT,true,RIGHT)
        bio.tooltip_text="紫色為能力，綠色為下一點的經驗進度"
    var right=box(ui,1071,179,502,600,P,19,LINE)
    match a.kind:
        0:
            txt(right,"邀請簽約",25,19,460,55,28,TEXT,true)
            txt(right,"簽約後可安排各職涯通告。工作依時段進行，外出時無法在公司訓練。",26,96,450,100,21,MUTED,false,LEFT,true)
            doll(right,a,186,212,125)
            txt(right,"公司名額    %d / 24    ·    每週薪資  $3,800"%model.own().size(),24,407,454,44,19,TEXT,true)
            offer_button(right,a)
        1,2:
            var rival=a.kind==2
            txt(right,"轉會洽談" if rival else "共演邀約",24,14,448,51,27,TEXT,true)
            txt(right,("合約已到期，可直接提出簽約" if a.expiry<=S.day else "合約到期    第 %d 天  ·  還有 %d 天"%[a.expiry,a.expiry-S.day]) if rival else "單次合作  ·  演出結束後保留原經紀約",25,69,457,35,19,col)
            txt(right,"合作默契     %d / 100"%a.bond,25,116,277,35,20,TEXT,true)
            txt(right,"可再約" if S.day>=a.next else "第 %d 天開放"%a.next,291,116,182,35,17,MINT,false,RIGHT)
            bar(right,26,163,448,a.bond/100.0,col)
            txt(right,"選擇我方搭檔",26,189,438,29,18,MUTED)
            choose_own(right,24,230,451)
            var me=model.person(sel)
            var reason=model.work_reason(me,a.role,0,a)
            var fee=a.price if not rival else 26000
            btn(right,"邀請共演   ·   "+cash(fee),24,302,452,63,perform.bind(a.role,0,a.id) if reason=="" else Callable(),MINT,INK,22)
            txt(right,reason if reason!="" else "共演後默契 +%d，對方休息一天。"%(30 if me.trait==4 else 25),26,375,449,39,18,ROSE if reason!="" else MUTED)
            if rival: offer_button(right,a)
            else:
                txt(right,"合作會擴大曝光，也能替我方累積作品與粉絲。酬勞結算會扣除合作費。",27,448,441,110,20,MUTED,false,LEFT,true)
        3:
            txt(right,"職涯紀錄",25,11,240,57,26,TEXT,true)
            btn(right,"全部作品",297,17,177,45,open_archive,Q,MINT,18)
            for i in 4:
                txt(right,Model.ROLES[i],26,68+42*i,145,39,18,TEXT,true)
                txt(right,"Lv.%d   ·   %d 作   ·   %s 人氣"%[model.rank_of(a,i),a.credits[i],number(a.fame[i])],175,68+i*42,301,39,17,MUTED,false,RIGHT)
            box(right,25,246,450,1,LINE,0)
            txt(right,"近期作品",25,259,255,40,19,GOLD,true)
            if a.works.size()==0:txt(right,"還沒有作品，先安排一次通告吧。",25,329,455,60,19,MUTED)
            for j in mini(3,a.works.size()):
                var rec=a.works[j]
                txt(right,rec.msg,25,305+j*62,450,32,18,TEXT)
                txt(right,"第 %d 天   %s   %s   %s"%[rec.day,rec.guest,str(rec.score)+" 分" if rec.score>0 else "",cash(rec.pay)],25,335+j*62,449,25,16,MUTED)
            txt(right,"成長潛力  "+(str(a.potential) if Talent.hidden_open(a) else "待培養解鎖"),25,501,450,43,18,MINT)
            btn(right,"天賦突破",25,545,145,48,open_breakthrough,Q,VIOLET,17)
            btn(right,"委託訓練",177,545,141,48,open_delegate.bind(a.id),Q,MINT,17)
            btn(right,"培訓通告",325,545,149,48,go_work.bind(a.id),GOLD,INK,17)
            if Talent.hidden_open(a):right.tooltip_text="隱藏天賦 · "+Model.SKILLS[int(a.hidden_skill)]+" 經驗加成 10%"

func offer_button(p,a):
    var reason=model.offer_reason(a)
    var amount=cash(model.price(a))
    var label="簽下新人" if a.kind==0 else "提出轉會"
    txt(p,reason if reason!="" else ("簽約金已含經紀部折扣" if a.kind==0 else "已符合轉會條件"),24,449,454,43,19,ROSE if reason!="" else MINT)
    btn(p,label+"    "+amount,24,513,452,63,open_popup.bind("sign") if reason=="" else Callable(),GOLD,INK,22)

func choose_own(p,x,y,w):
    var people=model.own()
    var ids=people.map(func(a):return a.id)
    var items=people.map(func(a):return model.label(a)+"  ·  "+Schedule.activity(model,a.id).label)
    select_field(p,items,ids.find(sel),x,y,w,53,change_own.bind(ids))
func cycle_activity_artist(direction):
    var ids=model.own().map(func(a):return a.id)
    if ids.is_empty():return
    var ix=ids.find(sel)
    change_own(posmod(ix+direction,ids.size()),ids)

func change_own(i,ids):
    sel=ids[i]
    career_id=model.person(sel).role
    render()

func activities():
    var a=model.person(sel)
    section("培訓與通告","")
    btn(ui,"專屬助理",745,110,207,48,open_staff.bind(sel),Q,VIOLET,20)
    btn(ui,"工作推薦  ›",966,110,238,48,open_suggest,GOLD,INK,20)
    btn(ui,"典禮通告與邀約",1220,110,350,48,go_invitations,Q,MINT,20)
    var p=box(ui,27,179,412,606,P,21,LINE)
    choose_own(p,18,18,374)
    doll(p,a,127,85,158,"idle",open_person.bind(a.id))
    var multi=model.own().size()>1
    txt(p,model.label(a),83,293,246,45,26,TEXT,true,CENTER)
    btn(p,"‹",19,296,57,39,cycle_activity_artist.bind(-1) if multi else Callable(),Q,GOLD,22)
    btn(p,"下一位 ›",331,296,69,39,cycle_activity_artist.bind(1) if multi else Callable(),Q,GOLD,15)
    txt(p,a.job+"   /   "+a.specialty,20,339,370,35,18,MUTED,false,CENTER)
    for i in 2:
        var n=[a.fatigue,a.mood][i]
        txt(p,["疲勞","心情"][i],26,391+i*40,58,33,18)
        bar(p,88,404+i*40,232,n*.01,[ROSE,MINT][i])
        txt(p,n,329,391+i*40,48,33,19,TEXT,true,RIGHT)
    var st=Schedule.activity(model,a.id)
    txt(p,st.label+" · 剩餘 "+st.left if st.type!="idle" else ("今日 · "+a.last if a.used==S.day else "今日尚未安排行程"),22,467,369,43,18,GOLD,true,CENTER)
    var action=do_rest
    var caption="安排休息"
    match st.type:
        "press":action=go_press.bind(a.id);caption="發布會"
        "production":action=desk_watch.bind(a.id);caption="看企劃"
        "work","ceremony":action=watch_person.bind(a.id);caption="看現場"
        "training","rest":action=Callable();caption="練習中" if st.type=="training" else "休息中"
        _:
            if a.used==S.day:action=Callable();caption="今日已安排"
    btn(p,caption,18,527,183,56,action,Q,MINT,19)
    btn(p,"委託訓練",210,527,183,56,open_delegate.bind(a.id),Q,VIOLET,19)
    p=box(ui,455,179,1118,247,P,20,LINE)
    txt(p,"能力訓練",22,9,315,49,23,TEXT,true)
    txt(p,"每次 $6,000 · 練習至今日結束 · 100% 提升 1 點",390,14,703,38,18,MUTED,false,RIGHT)
    var why=model.reason(a,"train")
    for i in 8:
        var x=20+(i%4)*272
        var y=66+(i/4)*83
        var cell=box(p,x,y,258,72,Q,13)
        var can=why=="" and S.funds>=6000 and a.stats[i]<Talent.cap(a,i)
        txt(cell,Model.SKILLS[i],16,6,102,38,21,TEXT if can else MUTED,true)
        txt(cell,str(a.stats[i])+" · "+str(a.skill_xp[i])+"%",103,7,141,36,18,GOLD if can else MUTED,true,RIGHT)
        bar(cell,16,53,224,a.skill_xp[i]*.01,MINT)
        if can:btn(cell,"",0,0,258,72,do_train.bind(i),Color.TRANSPARENT)
    p=box(ui,455,442,1118,337,P,20,LINE)
    for i in 4:
        var on=i==career_id
        btn(p,Model.ROLES[i],19+i*186,18,176,49,choose_role.bind(i),GOLD if on else Q,INK if on else MUTED)
    var skill=model.score(a,career_id)
    txt(p,"綜合能力  %d   /   Lv.%d"%[skill,model.rank_of(a,career_id)],784,18,311,48,19,MINT,true,RIGHT)
    var k=Model.CORE[career_id]
    var fame=Jobs.fame(a,career_id)
    txt(p,"職涯知名度  "+number(fame)+"   ·   "+Model.SKILLS[k[0]]+" / "+Model.SKILLS[k[1]]+" / "+Model.SKILLS[k[2]],22,76,720,42,18,MINT,true)
    txt(p,"點選通告查看合約與作品",728,76,364,42,17,MUTED,false,RIGHT)
    var past=Archive.for_person(model,a.id)
    for t in Jobs.ABILITY.size():
        var x=18+(t%4)*272
        var y=121+int(t/4)*100
        var why_job=Planner.job_block(model,a,career_id,t)
        if why_job=="" and unused_jobs(career_id,t,past).is_empty():why_job="此類作品已完成"
        var card=box(p,x,y,259,92,Q,13,Color("557a78") if why_job=="" else LINE)
        txt(card,Jobs.NAMES[career_id][t],12,4,234,30,18,TEXT if why_job=="" else MUTED,true)
        txt(card,"%d 天   ·   簽約金 %s"%[Jobs.DAYS[career_id][t],cash(Jobs.signing(t))],12,33,235,25,16,GOLD if why_job=="" else MUTED)
        var status=why_job
        if status=="綜合能力不足":status="需能力 %d  ·  差 %d"%[Jobs.ABILITY[t],Jobs.ABILITY[t]-skill]
        if status=="職涯知名度不足":status="知名度差 "+number(Jobs.FAME[t]-fame)
        txt(card,"可簽約  ›" if status=="" else status,12,59,236,26,16,MINT if status=="" else ROSE,true)
        btn(card,"",0,0,259,92,open_job_detail.bind(t),Color.TRANSPARENT).tooltip_text=Jobs.DESCRIPTIONS[career_id][t]
    btn(p,"自主製作  ›",834,221,259,92,go_projects.bind(career_id),Q,GOLD,20)

func unused_jobs(role,t,past):
    return Rec.options(model,model.person(sel),role,t,past)

func open_job_detail(t):
    detail_tier=t
    project_index=0
    job_options=unused_jobs(career_id,t,Archive.for_person(model,sel))
    overlay="job_detail"
    render()

func close_job_detail():
    overlay=""
    render()

func project_pick(i):
    project_index=i
    render()

func book_project():
    var record=model.book(sel,career_id,detail_tier,"",job_options[project_index])
    if not record.ok:
        toast(record.msg)
        return
    watch_id=record.job
    site_page=(S.clock.active.size()-1)/4
    overlay=""
    render()
    toast(record.msg+" · 可從藝人狀態觀看現場")
    save_now()

func job_details():
    var t=detail_tier
    var a=model.person(sel)
    var dim=box(ui,0,0,1600,900,Color("070412d9"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,350,95,900,710,P,25,LINE)
    txt(p,Model.ROLES[career_id]+"  /  "+Jobs.NAMES[career_id][t],32,17,755,55,32,GOLD,true)
    btn(p,"×",827,22,48,48,close_job_detail,Q,MUTED,24)
    txt(p,Jobs.DESCRIPTIONS[career_id][t],33,74,834,48,21,TEXT,false,LEFT,true)
    var opts=Catalog.options(career_id,t)
    var names=[]
    for ix in job_options:
        var opt=opts[ix]
        names.append(opt.task+"  ·  "+opt.title)
    if names.is_empty():
        txt(p,"本類企劃已全部完成，可建立自主製作或選擇其他類型。",33,130,829,65,21,MUTED)
        btn(p,"返回",33,641,180,51,close_job_detail,Q,TEXT,20)
        btn(p,"自主製作",224,641,240,51,go_projects.bind(career_id),Q,MINT,20)
        return
    txt(p,"選擇企劃",33,128,135,48,19,MINT,true)
    select_field(p,names,project_index,170,124,694,53,project_pick)
    var chosen=opts[job_options[project_index]]
    txt(p,"主攻能力  "+Model.SKILLS[chosen.skill]+"  ·  完工額外獲得能力經驗",33,182,829,39,19,MINT,true)
    box(p,32,229,836,1,LINE,0)
    var spec=Jobs.metric_spec(career_id,t)
    var metric=spec[0]+" 目標 "+(str(spec[2]) if spec[1]=="%" else number(spec[2]))+" "+spec[1]
    if career_id==0 and ("作詞" in chosen.task or "作曲" in chosen.task):metric="詞曲評價 0 至 100 分，分潤依評價計算"
    var lines=[
        ["簽約時間","確認後立即簽約，支付保證簽約金"],
        ["工作時間","%d 天 · %d 個時段"%[Jobs.DAYS[career_id][t],Schedule.duration(career_id,t)]],
        ["簽約金",cash(Jobs.signing(t))+" · 保證支付"],
        ["成果分潤",metric+" · 完工依實績支付"],
        ["能力門檻","綜合能力 %d · 職涯知名度 %s"%[Jobs.ABILITY[t],number(Jobs.FAME[t])]]
    ]
    for i in lines.size():
        var y=239+i*47
        txt(p,lines[i][0],34,y,146,44,19,MUTED,true)
        txt(p,lines[i][1],185,y,678,44,20,TEXT)
    box(p,32,481,836,1,LINE,0)
    var k=Model.CORE[career_id]
    var gains=[]
    for i in 3:gains.append(Model.SKILLS[k[i]]+" +"+str((14+t*3) if i==0 else (8+t*2))+"%")
    txt(p,"完工經驗  ·  "+" / ".join(gains)+"  +  "+Model.SKILLS[chosen.skill]+" 經驗",33,487,834,51,19,MINT,true)
    txt(p,"每滿 100% 能力 +1。工作期間無法再安排練習或其他工作。",33,537,831,45,19,MUTED)
    var why=Planner.job_block(model,a,career_id,t)
    txt(p,why if why!="" else "可安排 · "+model.label(a),33,590,405,43,19,ROSE if why!="" else MINT,true)
    btn(p,"返回",33,641,180,51,close_job_detail,Q,TEXT,20)
    btn(p,"自主製作",224,641,240,51,go_projects.bind(career_id),Q,MINT,20)
    btn(p,"簽約並排入工作" if why=="" else why,482,638,385,58,book_project if why=="" else Callable(),GOLD if why=="" else Q,INK if why=="" else MUTED,21)

func choose_role(i):
    career_id=i
    render()

func finish(r):
    render()
    toast(r.msg)
    if r.ok:
        beep(SUCCESS)
        save_now()

func do_train(i):
    finish(model.train(sel,i))

func do_rest():
    finish(model.rest(sel))

func perform(r,t,guest):
    var record=model.book(sel,r,t,guest)
    if not record.ok:
        toast(record.msg)
        return
    watch_id=record.job
    site_page=(S.clock.active.size()-1)/4
    overlay=""
    render()
    toast(record.msg+" · 可從藝人狀態觀看現場")
    save_now()

func end_show():
    overlay="profile" if result.partner!="" else ""
    render()

func show_result():
    var a=model.person(result.id)
    var i=result.role
    var room=[5,3,3,4][i]
    var anim=["pop","film","film","host"][i]
    var both=result.partner!=""
    section(result.msg,"演出實況      /      "+["現場演唱","電影拍攝","影集拍攝","棚內錄影"][i]+"      /      第 %d 天"%S.day)
    var p=box(ui,26,181,944,598,P,20,LINE)
    p.clip_contents=true
    var pic=room_pic(p,room,0,0,944,598)
    pic.pivot_offset=Vector2(472,299)
    var zoom=create_tween().bind_node(pic).set_loops()
    zoom.tween_property(pic,"scale",Vector2(1.085,1.085),4.5).set_trans(Tween.TRANS_SINE)
    zoom.tween_property(pic,"scale",Vector2.ONE,4.5).set_trans(Tween.TRANS_SINE)
    var effects=FX.new()
    effects.kind=i
    put(p,effects,0,0,944,598)
    var person=doll(p,a,185 if both else 379,224,219,anim)
    if both:
        var partner=doll(p,model.person(result.partner),558,216,223,anim)
        partner.flip=-1
    var stamp=chip(p,"●   "+["LIVE","REC   /   FILM","REC   /   TV","ON AIR"][i],36,33,179,TEXT,Color("b82b57"),17,38)
    var status=box(p,0,522,944,76,Color("171129db"),0)
    txt(status,result.name+("   ×   "+result.guest if both else ""),21,0,895,76,26,TEXT,true,CENTER)
    p=box(ui,988,181,585,598,P,20,LINE)
    txt(p,"本場成績",26,22,275,55,28,TEXT,true)
    chip(p,["演唱評價","電影口碑","戲劇評價","主持評價"][i],376,33,182,VIOLET)
    txt(p,"%d 分"%result.score,27,81,302,87,59,GOLD,true)
    txt(p,"粉絲  +"+number(result.fans),270,103,285,47,23,ROSE,true,RIGHT)
    bar(p,28,183,525,result.score*.01,GOLD,10)
    var rows=[["簽約金",result.get("signing",0)],["成果分潤",result.get("royalty",result.gross)],["合作費",-result.fee],["公司總收入",result.pay]]
    for k in rows.size():
        txt(p,rows[k][0],28,211+k*43,214,41,20,MUTED)
        txt(p,cash(rows[k][1]),257,211+k*43,292,41,21,MINT if k==3 else TEXT,true,RIGHT)
    if result.has("metric_name"):
        txt(p,str(result.metric_name)+"  "+(str(result.metric_value) if result.metric_unit=="%" else number(result.metric_value))+" "+result.metric_unit,28,389,526,40,19,GOLD,true)
    if result.has("skill_gain"):
        var gains=[]
        for k in result.skill_gain:gains.append(str(k)+" +"+str(result.skill_gain[k])+"%")
        txt(p,"能力經驗  "+" / ".join(gains),28,430,530,42,17,MINT)
    if both:
        var g=model.person(result.partner)
        txt(p,"與 "+g.name+" 默契提升至 "+str(g.bond),26,405,532,55,20,MINT,true,CENTER)
    else:txt(p,"已收錄到 "+result.name+" 的職涯作品中",23,405,539,55,20,MUTED,true,CENTER)
    if result.has("merch"):
        txt(p,"周邊 %d 件 · 收入 %s · 淨利 %s"%[result.merch.sold,cash(result.merch.revenue),cash(result.merch.net)],28,465,530,32,17,GOLD)
    btn(p,"回到邀約" if both else "回到通告",26,498,252,66,end_show,Q,TEXT,21)
    btn(p,"返回公司",295,498,263,66,goto.bind(0),GOLD,INK,21)

func room_pic(p,i,x,y,w,h):
    var tex=AtlasTexture.new()
    tex.atlas=BG
    var tw=540.0
    var th=427.0
    if tw/th>w/float(h):tw=th*w/h
    else:th=tw*h/w
    tex.region=Rect2(279+(i%3)*553-tw/2,443+441*(i/3)-th,tw,th)
    return image_at(p,tex,x,y,w,h)

func home_room_pic(p,i,x,y,w,h):
    var tex=AtlasTexture.new()
    tex.atlas=HOME_BG
    var tw=535.0
    var th=435.0
    if tw/th>w/float(h):tw=th*w/h
    else:th=tw*h/w
    tex.region=Rect2(278+(i%3)*558-tw/2,235+(i/3)*468-th/2,tw,th)
    return image_at(p,tex,x,y,w,h)

func edit_person(a):
    draft=a.duplicate(true)
    draft.sub=int(a.get("sub",-1))
    page=6
    overlay=""
    render()

func buildings():
    section("設施建設","未購置的場地可以外租使用   ·   自有設施每級每週維護費 $2,400   ·   最高 Lv.3")
    for i in 6:
        var x=28+(i%3)*518
        var y=176+(i/3)*309
        var p=box(ui,x,y,505,295,P,19,GOLD if i==room_focus else LINE)
        home_room_pic(p,i,11,11,483,144)
        chip(p,Model.ROOM[i],23,24,164,TEXT,Color("20182de9"),19,38)
        var level=S.rooms[i]
        chip(p,"Lv."+str(level) if level>0 else "外租中",383,24,96,GOLD,Color("20182de9"),18,38)
        txt(p,Model.INFO[i],20,163,464,42,20,TEXT,true)
        txt(p,cash(model.upgrade_price(i)) if level<3 else "已滿級",22,215,204,54,23,GOLD,true)
        var enabled=level<3 and S.funds>=model.upgrade_price(i)
        var word=["購置場地","升至 Lv.2","升至 Lv.3","設備完善"][level]
        if level<3 and not enabled:word="資金不足"
        btn(p,word,240,215,242,55,construct.bind(i) if enabled else Callable(),GOLD,INK,21)
func construct(i):
    room_focus=i
    open_popup("construct")

func journal_log():
    # The journal header and tabs are drawn by journal().
    var p=box(ui,27,177,482,601,P,20,LINE)
    txt(p,"公司現金",22,19,425,42,23,TEXT,true)
    txt(p,cash(S.funds),22,64,435,69,43,GOLD if S.funds>=0 else ROSE,true)
    for i in 5:
        var vals=[cash(20000),cash(3800*model.own().size()),cash(model.weekly()-20000-3800*model.own().size()),cash(model.weekly()),str(S.deals)+"  /  "+str(S.scouts)]
        txt(p,["租金","藝人薪資","設施維護","每週固定支出","共演場次 / 轉會數"][i],22,159+48*i,214,37,19,MUTED)
        txt(p,vals[i],250,159+48*i,206,37,21,ROSE if i==3 else TEXT,true,RIGHT)
    txt(p,"近 42 天結餘",23,413,250,43,20,TEXT,true)
    if S.balance.is_empty():txt(p,"推進日期後開始記錄",20,477,441,68,18,MUTED,false,CENTER)
    else:
        var ma=maxf(1.0,maxf(abs(S.balance.min()),abs(S.balance.max())))
        for i in S.balance.size():
            var h=100.0*abs(S.balance[i])/ma
            box(p,25+i*10,574-h,7,maxf(1,h),MINT if S.balance[i]>=0 else ROSE,3)
    p=box(ui,528,177,1044,539,P,20,LINE)
    txt(p,"事件紀錄",22,15,460,44,24,TEXT,true)
    txt(p,"收支",801,19,216,40,17,MUTED,false,RIGHT)
    for i in mini(8,S.log.size()-log_page*8):
        var rec=S.log[log_page*8+i]
        var y=71+i*57
        box(p,22,y,993,1,LINE,0)
        txt(p,"第 %d 天"%rec.day,21,y+7,110,40,17,MUTED)
        chip(p,rec.type,128,y+13,120,VIOLET,Q,15)
        txt(p,rec.text,268,y+6,569,41,18,TEXT)
        txt(p,cash(rec.money) if rec.money!=0 else "—",826,y+7,190,40,19,MINT if rec.money>0 else ROSE if rec.money<0 else MUTED,true,RIGHT)
    pager(ui,log_page,S.log.size(),8,734,flip_log)
func flip_log(n):
    log_page=n
    render()

func creator():
    var editing=draft.id!=""
    section("編輯檔案" if editing else "自訂藝人","正式形象照與公司內的 Q 版造型可分開選擇。")
    var p=box(ui,27,174,413,607,P,20,LINE)
    txt(p,"形象照",20,12,203,45,22,TEXT,true)
    if draft.face<96 or draft.face>=102:image_at(p,portrait(draft),39,64,334,334)
    else:image_at(p,portrait(draft),81,64,251,334)
    doll(p,draft,159,398,94)
    btn(p,"切換形象照",22,537,367,50,open_looks,Q,GOLD,20)
    p=box(ui,456,174,566,607,P,20,LINE)
    txt(p,"個人資料與公司造型",20,9,509,51,22,TEXT,true)
    var fields=[
        ["本名","name",[]],["藝名","stage",[]],
        ["性別","gender",["女","男","非二元"]],["年齡","age",[]],
        ["市場","region",model.catalog.regions],["性格","trait",Model.TRAITS],
        ["主職","role",Model.ROLES],["副職","sub",["未指定"]+Model.ROLES],
        ["髮型","hair",MALE_HAIR if draft.gender==1 else BASE_HAIR],
        ["髮色","color",["墨黑","栗棕","蜂蜜金","櫻粉","霧藍","紫藤","莓紅"]],
        ["瞳色","eyes",["深棕","琥珀","海藍","紫羅蘭"]],["膚色","skin",["米白","暖杏","小麥","褐色","深棕"]]]
    for i in fields.size():
        var d=fields[i]
        var x=17+i%2*272
        var y=65+i/2*76
        txt(p,d[0],x,y,61,52,18,MUTED)
        if d[2].is_empty():
            if i==3:
                var age=input(p,str(draft.age),"13–90",x+59,y,196,52,set_text.bind("age"))
                age.max_length=2
            else:input(p,draft[d[1]],"2–24 個字" if i==0 else "可留空",x+59,y,196,52,set_text.bind(d[1]))
        else:
            var idx=draft[d[1]]
            if d[1]=="region":idx=model.catalog.regions.find(idx)
            elif d[1]=="sub":idx=int(idx)+1
            select_field(p,d[2],idx,x+59,y,196,52,set_choice.bind(d[1]))
    txt(p,"服裝",17,522,61,51,18,MUTED)
    for i in 8:
        var c=Color(Puppet.COAT[i])
        btn(p,"✓" if draft.outfit==i else "",79+i*58,526,46,43,set_choice.bind(i,"outfit"),c,TEXT if i==5 else INK,22)
    p=box(ui,1038,174,535,607,P,20,LINE)
    txt(p,"能力配置",21,10,208,55,24,TEXT,true)
    chip(p,("保留養成成果" if editing else "還有 %d / 18 點"%model.remaining(draft)),293,21,221,MINT)
    txt(p,"編輯外觀不會重置經驗。" if editing else "13–17 歲以練習生身分加入。",20,69,503,40,18,MUTED)
    for i in 8:
        var y=118+i*50
        var n=draft.stats[i]
        txt(p,Model.SKILLS[i],24,y,69,40,19,TEXT,true)
        bar(p,92,y+17,206,n*.01,ROSE)
        txt(p,n,303,y,64,40,20,GOLD,true,CENTER)
        if not editing:
            btn(p,"−",394,y,47,40,tune.bind(i,-5) if n>25 else Callable(),Q,TEXT,22)
            btn(p,"＋",452,y,47,40,tune.bind(i,5) if n<65 and model.remaining(draft)>0 else Callable(),Q,TEXT,22)
    btn(p,"確認修改" if editing else "簽約加入公司",21,531,492,57,commit_draft,GOLD,INK,21)
func tune(i,k):
    draft.stats[i]+=k
    render()
func set_text(value,k):
    draft[k]=int(value) if k=="age" else value
func set_choice(value,k):
    if k=="region":draft.region=model.catalog.regions[value]
    elif k=="sub":draft.sub=value-1
    else:draft[k]=value
    if draft.sub==draft.role:draft.sub=-1
    if k=="gender" and draft.gender!=1 and draft.hair>=12:draft.hair=0
    render()
func commit_draft():
    var r=model.custom(draft)
    if r.ok:
        sel=draft.id
        page=2
        roster_page=model.own().find(model.person(sel))/12
        finish(r)
    else:toast(r.msg)
func open_looks():
    overlay="looks"
    target_index=6 if draft.face>=150 or int(draft.age)<18 else (int(draft.face/24) if draft.face<96 else (4+int((draft.face-102)/24) if draft.face>=102 else 0))
    render()
func looks():
    section("挑選形象照","點選造型後會同步建議的 Q 版髮型與配色，可再自由調整。")
    for i in 7:
        if int(draft.age)<18 and i!=6:continue
        btn(ui,(Model.ROLES+["新增頭像 I","新增頭像 II","練習生頭像"])[i],30,177+i*48,232,43,look_page.bind(i),GOLD if target_index==i else Q,INK if target_index==i else TEXT)
    if int(draft.age)>=18:
        btn(ui,"專屬女創辦人",30,500,232,60,choose_look.bind(99),Q,GOLD)
        btn(ui,"專屬男創辦人",30,572,232,60,choose_look.bind(100),Q,GOLD)
    btn(ui,"‹  返回創角",30,688,232,62,back,Q,TEXT,21)
    for j in (16 if target_index==6 else 24):
        var x=414+j%6*156
        var y=171+j/6*155
        var id=150+j if target_index==6 else (target_index*24+j if target_index<4 else 102+(target_index-4)*24+j)
        box(ui,x-3,y-3,148,148,GOLD if id==draft.face else Q,6)
        image_at(ui,face(id),x,y,142,142)
        btn(ui,"",x,y,142,142,choose_look.bind(id),Color.TRANSPARENT)
func look_page(n):
    if int(draft.age)<18 and n!=6:return
    target_index=n
    render()
func choose_look(id):
    if id>=99 and id<102:
        draft.face=id
        overlay=""
        render()
        return
    var ref={}
    for a in model.catalog.artists:
        if a.face==id:
            ref=a
            break
    if ref.is_empty():return
    for k in ["hair","color","eyes","skin","outfit","face"]:draft[k]=int(ref[k])
    overlay=""
    render()

func modal():
    var dim=box(ui,0,0,1600,900,Color("070412cd"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,415,151,770,598,P,26,LINE)
    var titles={"event":"突發事件","disband":"確認解散","save":"存檔與設定","reset":"開始新遊戲","sign":"確認合約","guide":"製作人手冊","import":"讀取備份","advance":"推進至下一天","construct":"設施投資"}
    txt(p,titles[overlay],33,24,550,60,31,TEXT,true)
    if overlay!="event":btn(p,"",683,27,54,52,close_popup,Q,MUTED,22,15)
    box(p,34,101,700,1,LINE,0)
    var message=""
    var agree=Callable()
    var confirm_text="確認"
    match overlay:
        "event":
            exp_event_modal(p)
            return
        "disband":
            message="確定解散 "+str(S.meta.groups[exp_group].name)+"？\n成員會保留個人能力與作品。"
            agree=exp_disband
            confirm_text="確認解散"
        "guide":
            var items=[["公司","公司供練習與休息。點小人查看檔案。"],["簽約","市場新人支付簽約金即可加入，旗下最多 24 人。"],["合作","選擇我方搭檔。每次合作加 25 默契，隔天對方休息。"],["挖角","可設定簽約金與年限提出轉會。默契與聲望會影響接受機率。"],["現場","通告可能跨日，完成後結算。可觀看現場。"],["排程","點日期預排七天。週計畫優先於委託訓練與助理。"]]
            for i in items.size():
                txt(p,items[i][0],34,126+61*i,90,45,20,GOLD,true)
                txt(p,items[i][1],132,126+61*i,608,45,19,TEXT)
            btn(p,"開始安排",31,509,706,59,close_popup,GOLD,INK)
            return
        "save":
            txt(p,"第 %d 天   /   %d 位旗下藝人   /   餘額 %s"%[S.day,model.own().size(),cash(S.funds)],35,119,703,68,23,GOLD,true)
            txt(p,"進度會自動儲存在目前裝置。換電腦、移動網頁檔或清除瀏覽器資料前，請先匯出 JSON 備份。",35,191,698,88,20,MUTED,false,LEFT,true)
            btn(p,"匯出備份",32,297,340,63,export_data,GOLD,INK)
            btn(p,"讀取備份",395,297,340,63,read_data,Q,TEXT)
            btn(p,"音樂與音效    "+("開" if S.sound else "關"),32,385,340,63,toggle_sound,Q,MINT)
            btn(p,"開始新遊戲",395,385,340,63,ask_reset,Q,ROSE)
            txt(p,"排程、助理設定與常用功能會一併存入備份。",33,475,702,52,18,MUTED)
            txt(p,"STARMAKER    /    0.8.23     ·     Godot Engine    /    Noto Sans CJK",33,533,700,33,16,MUTED)
            return
        "advance":
            message="推進至第 %d 天。期間工作會依時段結算，遇到事件時暫停。每週支出約 %s。"%[S.day+1,cash(model.weekly())]
            agree=confirm_week
            confirm_text="推進至下一天"
        "sign":
            var a=model.person(focus_id)
            txt(p,("與 " if contract_renew else "邀請 ")+model.label(a)+" 簽約",34,117,695,47,23,TEXT,true)
            txt(p,"公司提出的簽約金",34,169,330,38,19,MUTED)
            input(p,contract_amount,"1000–5000000",34,210,340,51,contract_amount_changed,7)
            txt(p,"合約年限",397,169,330,38,19,MUTED)
            select_field(p,["1 年","2 年","3 年","4 年","5 年"],contract_years-1,397,210,336,51,contract_year_changed)
            contract_summary=txt(p,contract_summary_text(),34,278,700,140,21,MINT,false,LEFT,true)
            txt(p,"每週薪資 $3,800。藝人依報價、年限、默契與公司聲望決定是否接受。",34,414,695,52,17,MUTED,false,LEFT,true)
            btn(p,"取消",35,481,329,71,close_popup,Q,TEXT)
            btn(p,"提出合約",394,481,338,71,confirm_sign,GOLD,INK)
            return
        "construct":
            message=Model.ROOM[room_focus]+"   /   新等級 Lv."+str(S.rooms[room_focus]+1)+"\n\n"+Model.INFO[room_focus]+"\n本次支付     "+cash(model.upgrade_price(room_focus))+"\n每週維護費增加     $2,400"
            agree=confirm_build
            confirm_text="確認投資"
        "reset":
            message="新遊戲將取代目前的本機自動存檔。若想保留現有進度，請先返回設定頁並匯出備份。"
            agree=reset_game
            confirm_text="重新開始"
        "import":
            message="已驗證備份。\n\n將切換到第 %d 天，旗下藝人 %d 位。\n讀取後會取代目前自動存檔。"%[picker.s.day,picker.own().size()]
            agree=import_now
            confirm_text="確認讀取"
    txt(p,message,42,121,685,329,23,TEXT,false,LEFT,true)
    btn(p,"取消",35,481,329,71,close_popup,Q,TEXT)
    btn(p,confirm_text,394,481,338,71,agree,GOLD,INK)

func confirm_build():
    overlay=""
    finish(model.upgrade(room_focus))
func confirm_week():
    overlay=handoff.get("return","")
    next_day(1)
func confirm_sign():
    var amount=int(contract_amount) if contract_amount.is_valid_int() else 0
    var r=model.sign_offer(focus_id,amount,contract_years,contract_renew)
    if not r.ok:
        toast(r.msg)
        return
    overlay="profile"
    sel=focus_id
    if not contract_renew:go_press()
    finish(r)
func ask_reset():
    overlay="reset"
    render()
func reset_game():
    model.reset()
    reset_founder_form()
    flow="intro"
    sel="S01"
    offset=0
    map_page=0
    goto(DESK)
    save_now()
    toast("新的經紀公司成立了")

func file_dialog(writing):
    if is_instance_valid(dialog):dialog.queue_free()
    dialog=FileDialog.new()
    dialog.access=FileDialog.ACCESS_FILESYSTEM
    dialog.file_mode=FileDialog.FILE_MODE_SAVE_FILE if writing else FileDialog.FILE_MODE_OPEN_FILE
    dialog.filters=PackedStringArray(["*.json ; STARMAKER JSON"])
    dialog.title="匯出存檔" if writing else "選取存檔"
    dialog.use_native_dialog=true
    add_child(dialog)
    dialog.current_dir=OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
    if writing:dialog.current_file="STARMAKER_day%d.json"%S.day
    dialog.file_selected.connect(save_path if writing else load_path)
    dialog.popup_centered_ratio(.72)
func save_path(path):
    var f=FileAccess.open(path,FileAccess.WRITE)
    if f==null:
        toast("無法寫入，請另選存檔位置")
        return
    f.store_string(JSON.stringify(S))
    f.flush()
    toast("已匯出存檔" if f.get_error()==OK else "無法完成存檔")
    f.close()
func load_path(path):
    var f=FileAccess.open(path,FileAccess.READ)
    if f==null or f.get_length()>5000000:
        toast("讀取失敗，請選擇小於 5 MB 的 JSON 存檔")
        return
    receive([f.get_as_text()])
func export_data():
    if OS.has_feature("web"):
        JavaScriptBridge.download_buffer(JSON.stringify(S).to_utf8_buffer(),"STARMAKER_day%d.json"%S.day,"application/json")
    else:file_dialog(true)
func read_data():
    if OS.has_feature("web"):
        var window=JavaScriptBridge.get_interface("window")
        js_cb=JavaScriptBridge.create_callback(receive)
        window.starOpen(js_cb)
    else:file_dialog(false)
func receive(args):
    picker=Model.new()
    if not picker.restore_data(args[0]):
        toast("存檔不完整或版本不相容，原進度已保留")
        return
    overlay="import"
    render()
func import_now():
    model.s=picker.s
    sel=model.own()[0].id
    offset=0
    map_page=0
    picker=null
    flow="intro" if S.founder.id=="" else ""
    goto(DESK)
    save_now()
    toast("已匯入存檔")
func _unhandled_key_input(event):
    if event.is_action_pressed("ui_cancel"):
        if overlay in ["save","guide","sign","reset","construct","advance","import"]:close_popup()
        elif overlay=="slot":show_week()
        elif overlay=="digest":digest_close()
        elif overlay=="menu":menu_close()
        elif overlay=="delegate":delegate_back()
        elif overlay=="replay":close_replay()
        elif overlay=="archive":close_archive()
        elif overlay=="project_notice":project_notice_later()
        elif overlay=="ceremony_notice":ceremony_notice_ack(false)
        elif overlay=="press_prompt":press_prompt_later()
        elif overlay=="merch_notice":merch_notice_ack(false)
        elif overlay=="season_report":report_close()
        elif overlay!="":back()
        elif page==7 and exp_tab==5 and prod_id>=0:prod_select(0)
        elif page!=DESK:goto(DESK)
        else:open_popup("save")

var closing=false
func _notification(what):
    if what==NOTIFICATION_WM_CLOSE_REQUEST and not OS.has_feature("web"):
        graceful_quit()

func graceful_quit():
    if closing:return
    closing=true
    # Allow the audio mixer to release its in-flight buffers before teardown.
    sound.stop()
    music.stop()
    replay_audio.stop()
    await get_tree().create_timer(.16).timeout
    get_tree().quit()

func _exit_tree():
    sound.stop()
    music.stop()
    replay_audio.stop()
    replay_audio.stream=null
    sound.stream=null
    music.stream=null


# Production center

func exp_center():
    var related=[5,1,7] if exp_tab in [5,1,7] else ([6,3,8] if exp_tab in [6,3,8] else ([2,1,"scout"] if exp_tab==2 else [0,4,"logs"]))
    section("製作企劃" if exp_tab in [5,1,7] else ("粉絲經營" if exp_tab in [6,3,8] else ("人才培育" if exp_tab==2 else "經營紀錄")),"")
    btn(ui,"全部功能",1095,110,185,48,navigate.bind("menu"),Q,TEXT,19,17)
    btn(ui,"音樂試聽 · %d 首"%MusicCatalog.NAMES.size(),1300,110,268,48,open_music_library,Q,MINT,19)
    for k in related.size():
        var i=related[k]
        var caption=PLAN_NAMES[i] if i is int else ("星探搜尋" if i=="scout" else "公司日誌")
        var target="t"+str(i) if i is int else i
        var selected=(i is int and i==exp_tab)
        btn(ui,caption,28+k*518,170,506,52,navigate.bind(target),GOLD if selected else Q,INK if selected else TEXT,21)
    match exp_tab:
        0:exp_tasks()
        1:exp_groups()
        2:exp_trainees()
        3:exp_shop()
        4:exp_events()
        5:project_center()
        6:business_center()
        7:press_center()
        8:fan_center()

var fan_person=0
var fan_period=1
const FAN_PERIODS=[7,30,90,365]
func fan_select(i):
    fan_person=i
    render()
func fan_period_set(i):
    fan_period=i
    render()
func fan_center():
    Model.Fans.snapshot(model)
    var people=model.own()
    fan_person=clampi(fan_person,0,people.size())
    var ids=[""]
    var names=["公司合計"]
    for a in people:
        ids.append(str(a.id))
        names.append(model.label(a))
    var id=ids[fan_person]
    var series=Model.Fans.series(model,id,FAN_PERIODS[fan_period])
    var total=model.total_fans() if id=="" else int(model.person(id).fans)
    var left=box(ui,28,239,1014,546,P,20,LINE)
    txt(left,"粉絲成長趨勢",23,12,600,48,26,GOLD,true)
    for i in 4:
        btn(left,str(FAN_PERIODS[i])+" 天",23+i*242,67,229,44,fan_period_set.bind(i),GOLD if fan_period==i else Q,INK if fan_period==i else TEXT,19)
    var chart=FanChart.new()
    chart.points=series
    put(left,chart,32,153,947,300)
    if series.is_empty():txt(left,"尚無歷史資料",30,245,900,50,20,MUTED,false,CENTER)
    else:
        var vals=series.map(func(p):return int(p.value))
        txt(left,"最高 "+number(vals.max()),32,116,430,31,17,MUTED)
        txt(left,"最低 "+number(vals.min()),530,116,450,31,17,MUTED,false,RIGHT)
        txt(left,"第 %d 天 — 第 %d 天"%[series[0].day,series.back().day],32,461,947,37,18,MUTED,false,CENTER)
    txt(left,"資料依遊戲日記錄，簽約與離社也會影響公司合計。",23,506,962,32,17,MUTED)
    var right=box(ui,1063,239,510,546,P,20,LINE)
    select_field(right,names,fan_person,22,19,466,49,fan_select)
    txt(right,"目前粉絲",22,78,466,40,19,MUTED)
    txt(right,number(total),22,115,466,57,32,GOLD,true)
    var diff="尚無前期資料" if series.size()<2 else ("期間變化 "+("%+d"%(total-int(series[0].value))))
    txt(right,diff,22,176,466,43,19,MINT,true)
    txt(right,"旗下人氣排行",22,226,466,42,22,TEXT,true)
    var ranked=people.duplicate()
    ranked.sort_custom(func(a,b):return int(a.fans)>int(b.fans))
    for i in mini(5,ranked.size()):
        txt(right,"%d. %s"%[i+1,model.label(ranked[i])],22,273+i*49,245,44,19,TEXT)
        txt(right,number(ranked[i].fans),267,273+i*49,221,44,19,MINT,false,RIGHT)

func exp_tab_set(i):
    group_edit=false
    exp_tab=i
    exp_page=0
    exp_group=-1
    exp_members=[]
    exp_shop_page=0
    exp_trainee_page=0
    render()

func open_season_report():
    if S.seasons.reports.is_empty():
        toast("第 1 次四年結算將於第 %d 天開啟" % (Model.Seasons.CYCLE+1))
        return
    report_pending=-1
    report_index=S.seasons.reports.size()-1
    report_person=-1
    overlay="season_report"
    render()

func report_index_set(i):
    report_index=i
    report_person=-1
    render()

func report_turn(d):
    var count=S.seasons.reports[report_index].people.size()
    report_person=clampi(report_person+d,-1,count-1)
    render()

func season_report_dialog():
    if S.seasons.reports.is_empty():return
    report_index=clampi(report_index,0,S.seasons.reports.size()-1)
    var r=S.seasons.reports[report_index]
    var dim=box(ui,0,0,1600,900,Color("070412df"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,220,74,1160,752,P,27,LINE)
    txt(p,"四年星途回顧",35,20,680,58,34,GOLD,true)
    txt(p,"第 %d 至 %d 天  ·  第 %d 屆" % [r.start,r.end,int((int(r.start)-1)/Model.Seasons.CYCLE)+1],35,76,710,38,21,MINT)
    if report_pending<0:
        var names=[]
        for item in S.seasons.reports:names.append("第 %d 屆" % (int((int(item.start)-1)/Model.Seasons.CYCLE)+1))
        select_field(p,names,report_index,861,28,263,49,report_index_set)
    box(p,35,125,1090,1,LINE,0)
    if report_person<0:
        txt(p,"公司篇  ·  下一個四年的起點",35,143,1070,47,27,TEXT,true)
        txt(p,r.story,35,196,1070,92,23,TEXT,false,LEFT,true)
        var labels=["期間收入","期間支出","淨收益","公司聲望"]
        var values=[cash(r.income),cash(r.expense),cash(r.net),str(int(r.rep))]
        for i in 4:
            var q=box(p,35+i*275,307,263,105,Q,15)
            txt(q,labels[i],15,8,231,32,18,MUTED)
            txt(q,values[i],15,40,231,53,24,GOLD,true)
        txt(p,"旗下藝人  ·  %d 位" % r.people.size(),35,433,1050,42,23,MINT,true)
        var preview=[]
        for person in r.people.slice(0,8):preview.append(str(person.name)+" · "+Model.Seasons.ROLES[int(person.role)])
        txt(p,"、".join(PackedStringArray(preview)) if not preview.is_empty() else "本期尚無旗下藝人紀錄。",35,480,1070,94,21,TEXT,false,LEFT,true)
        if r.partial:txt(p,"舊存檔僅能回顧已保留的紀錄。",35,575,1050,32,17,MUTED)
    elif report_person<r.people.size():
        var a=r.people[report_person]
        var person=model.person(a.id)
        if not person.is_empty():image_at(p,portrait(person),35,151,232,232)
        txt(p,a.name+"  ·  "+Model.Seasons.ROLES[int(a.role)],290,148,826,49,28,GOLD,true)
        txt(p,a.achievement,290,203,826,75,22,TEXT,false,LEFT,true)
        txt(p,"作品 %d  ·  平均 %d 分  ·  獎項 %d 座" % [a.works,a.average,a.wins],290,279,826,43,21,MINT,true)
        txt(p,"代表作  "+(str(a.best) if a.best!="" else "尚無"),290,329,826,46,20,TEXT)
        var parts=[]
        for i in 4:parts.append(Model.Seasons.ROLES[i]+" "+str(int(a.roles[i])))
        txt(p,"  ·  ".join(PackedStringArray(parts)),35,410,1080,43,21,MUTED)
        txt(p,"未來展望",35,477,1070,40,23,GOLD,true)
        txt(p,a.future,35,522,1070,67,22,TEXT,false,LEFT,true)
    box(p,35,621,1090,1,LINE,0)
    btn(p,"‹ 上一頁",35,645,228,66,report_turn.bind(-1) if report_person>=0 else Callable(),Q,MUTED,21)
    txt(p,"公司篇" if report_person<0 else "藝人 %d / %d" % [report_person+1,r.people.size()],277,649,255,56,19,MUTED,true,CENTER)
    if report_person+1<r.people.size():
        btn(p,"下一位 ›",545,645,230,66,report_turn.bind(1),GOLD,INK,21)
    btn(p,"繼續經營" if report_pending>=0 else "返回",791,645,333,66,report_close,GOLD,INK,21)

func report_close():
    if report_pending>=0 and report_pending<S.seasons.reports.size():
        S.seasons.reports[report_pending].seen=true
    report_pending=-1
    overlay=""
    model.resume_day()
    render()
    save_now()

func exp_tasks():
    var tasks=Model.Seasons.annual_tasks(model)
    var maxpage=maxi(1,ceili(tasks.size()/8.0))
    exp_page=clampi(exp_page,0,maxpage-1)
    txt(ui,"第 %d 年任務   ·   完成後自動領獎並移除，每 360 天更新"%int(S.seasons.year),31,227,940,39,20,MINT,true)
    btn(ui,"四年回顧",1300,226,268,42,open_season_report,Q,GOLD,19)
    if tasks.is_empty():txt(ui,"本年度任務獎勵已全部領取。下一年將開放新任務。",35,298,1200,70,24,GOLD,true)
    for j in mini(8,tasks.size()-exp_page*8):
        var t=tasks[exp_page*8+j]
        var st=Model.Seasons.state(model,t)
        var val=Model.Seasons.progress(model,t)
        var x=28+(j%2)*778
        var y=271+(j/2)*121
        var p=box(ui,x,y,765,111,P,17,LINE)
        var col=GOLD if st=="ready" else MINT if st=="claimed" else MUTED
        txt(p,t[1],19,7,503,38,22,col,true)
        txt(p,t[2],19,46,507,30,17,TEXT)
        bar(p,20,92,335,clampf(val/float(t[4]),0,1),col,6)
        txt(p,"%d / %d   ·   $%s"%[mini(val,t[4]),t[4],number(t[5])],365,79,165,27,15,MUTED,false,RIGHT)
        var word={"ready":"領取獎勵","claimed":"已領取","locked":"未解鎖","progress":"前往安排  ›"}[st]
        var action=exp_claim.bind(t[0]) if st=="ready" else (task_go.bind(t[3]) if st=="progress" else Callable())
        btn(p,word,543,28,205,56,action,GOLD if st=="ready" else Q,INK if st=="ready" else MINT,20)
    pager(ui,exp_page,tasks.size(),8,758,exp_page_set)

func exp_page_set(n):
    exp_page=n
    render()

func exp_claim(id):
    finish(Model.Seasons.claim(model,id))

func go_press(person_id=""):
    page=7
    overlay=""
    exp_tab=7
    press_page=0
    press_index=0
    for offer in S.press:
        if offer.status=="open":offer["prompted"]=true
    if person_id!="":
        for i in S.press.size():
            if S.press[i].status=="booked" and person_id in S.press[i].members:
                press_index=i
                press_page=int(i/5)
                break
    render()

func press_prompt():
    if press_prompt_index<0 or press_prompt_index>=S.press.size():return
    var o=S.press[press_prompt_index]
    var dim=box(ui,0,0,1600,900,Color("070412cd"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,415,183,770,534,P,26,LINE)
    txt(p,Press.LABELS[int(o.kind)],34,25,690,58,31,GOLD,true)
    txt(p,str(o.title),34,101,690,65,25,TEXT,true)
    txt(p,"是否舉辦發布會？\n預算 "+cash(Press.FEES[int(o.kind)])+" · 佔用 3 個時段。完成後可增加人氣。",34,178,692,122,22,MUTED,false,LEFT,true)
    btn(p,"稍後決定",34,406,218,70,press_prompt_later,Q,TEXT,21)
    btn(p,"略過",264,406,203,70,press_prompt_skip,Q,TEXT,21)
    btn(p,"查看發布會",480,406,254,70,press_prompt_open,GOLD,INK,22)

func press_prompt_later():
    overlay=""
    render()
    save_now()

func press_prompt_skip():
    var r=Press.skip(model,press_prompt_index)
    overlay=""
    finish(r)

func press_prompt_open():
    var ix=press_prompt_index
    go_press()
    press_index=ix
    press_page=int(ix/5)
    render()
    save_now()

func press_select(i):
    press_index=i
    render()

func press_turn(i):
    press_page=i
    press_index=i*5
    render()

func press_book():
    finish(Press.book(model,press_index))

func press_skip():
    finish(Press.skip(model,press_index))

func press_center():
    var rows=S.press
    var pages=maxi(1,ceili(rows.size()/5.0))
    press_page=clampi(press_page,0,pages-1)
    press_index=clampi(press_index,0,maxi(0,rows.size()-1))
    var list=box(ui,28,239,755,546,P,20,LINE)
    txt(list,"發布會邀請與紀錄",21,13,705,48,25,GOLD,true)
    if rows.is_empty():txt(list,"完成作品、成立團體或簽約後，會在此收到發布會邀請。",23,87,705,90,21,MUTED,false,LEFT,true)
    for i in mini(5,rows.size()-press_page*5):
        var ix=press_page*5+i
        var o=rows[ix]
        var c=box(list,18,66+i*84,719,76,Q,13,GOLD if ix==press_index else LINE)
        txt(c,Press.LABELS[int(o.kind)]+" · "+str(o.title),15,3,520,36,21,TEXT,true)
        txt(c,{"open":"待決定","booked":"進行中","done":"已完成","skipped":"已略過","expired":"已逾期"}[o.status],15,39,520,30,17,MINT)
        btn(c,"查看",552,14,148,47,press_select.bind(ix),P,GOLD,18)
    btn(list,"‹",22,493,72,40,press_turn.bind(press_page-1) if press_page>0 else Callable(),Q,GOLD,18)
    txt(list,"%d / %d"%[press_page+1,pages],103,493,120,40,18,TEXT,true,CENTER)
    btn(list,"›",232,493,72,40,press_turn.bind(press_page+1) if press_page+1<pages else Callable(),Q,GOLD,18)
    var panel=box(ui,804,239,768,546,P,20,LINE)
    if rows.is_empty():return
    var o=rows[press_index]
    txt(panel,Press.LABELS[int(o.kind)]+" · "+str(o.title),20,12,727,48,25,GOLD,true)
    var stage=box(panel,20,67,728,246,Q,14,LINE)
    stage.clip_contents=true
    venue_image(stage,false,0,0,728,246)
    var fx=FX.new()
    fx.kind=0
    put(stage,fx,0,0,728,246)
    var count=o.members.size()
    for i in count:
        var a=model.person(o.members[i])
        if count<=5:
            doll(stage,a,45+i*128,39,110)
        else:
            doll(stage,a,49+(i%5)*137,4+int(i/5)*119,95)
    var names=o.members.map(func(id):return model.label(model.person(id)))
    txt(panel,"出席  "+", ".join(names),21,319,726,66,19,TEXT,false,LEFT,true)
    if o.status=="open":
        txt(panel,"預算 "+cash(Press.FEES[int(o.kind)])+" · 3 個時段 · 完成後增加人氣",21,386,728,39,19,MUTED)
        var why=Press.reason(model,o)
        btn(panel,"舉辦發布會" if why=="" else why,21,449,455,63,press_book if why=="" else Callable(),GOLD,INK,22)
        btn(panel,"略過",490,449,256,63,press_skip,Q,TEXT,21)
    else:
        txt(panel,("剩餘 "+Schedule.remaining(o,S.clock.tick)) if o.status=="booked" else "新增粉絲 +"+number(o.fans),21,390,728,70,22,MINT,true)

func exp_group_select(i):
    group_edit=false
    exp_group=i-1
    exp_members=[]
    exp_page=0
    render()

func exp_group_toggle(id):
    if exp_members.has(id):exp_members.erase(id)
    elif exp_members.size()<10:exp_members.append(id)
    else:
        toast("每團最多 10 位成員")
        return
    render()

func exp_group_name(value):
    exp_name=value

func exp_groups():
    var groups=S.meta.groups
    if exp_group>=groups.size():exp_group=-1
    var names=["＋ 建立新團"]
    for g in groups:names.append(g.name+"  ·  默契 "+str(g.cohesion))
    var p=box(ui,28,239,1002,546,P,20,LINE)
    select_field(p,names,exp_group+1,18,16,444,53,exp_group_select)
    if exp_group<0 or group_edit:
        var choices=Prod.candidates(model).filter(func(a):return not S.meta.groups.any(func(other):return other.members.has(a.id) and (exp_group<0 or other.name!=groups[exp_group].name)))
        txt(p,"選擇 2 至 10 位歌手  ·  已選 %d 位"%exp_members.size(),20,79,700,39,21,MINT,true)
        var pages=maxi(1,ceili(choices.size()/8.0))
        exp_page=clampi(exp_page,0,pages-1)
        for i in mini(8,choices.size()-exp_page*8):
            var a=choices[exp_page*8+i]
            var x=18+(i%4)*244
            var y=126+(i/4)*171
            var c=box(p,x,y,233,160,Q,14, GOLD if exp_members.has(a.id) else LINE)
            doll(c,a,7,15,72)
            txt(c,model.label(a),81,12,145,43,19,TEXT,true)
            txt(c,"歌唱 "+str(a.stats[0]),81,54,142,35,16,MUTED)
            btn(c,"已選" if exp_members.has(a.id) else "加入",81,97,138,46,exp_group_toggle.bind(a.id),GOLD if exp_members.has(a.id) else P,INK if exp_members.has(a.id) else TEXT,18)
        if choices.is_empty():txt(p,"請先簽下歌手或設定副職為歌手。",22,145,860,60,22,MUTED)
        btn(p,"‹",670,482,74,45,exp_page_set.bind(exp_page-1) if exp_page>0 else Callable(),Q,GOLD)
        txt(p,"%d / %d"%[exp_page+1,pages],745,482,110,45,18,TEXT,true,CENTER)
        btn(p,"›",856,482,74,45,exp_page_set.bind(exp_page+1) if exp_page+1<pages else Callable(),Q,GOLD)
    else:
        var g=groups[exp_group]
        txt(p,g.name+"   /   團體名單",20,79,850,43,25,GOLD,true)
        for i in g.members.size():
            var a=model.person(g.members[i])
            var x=20+(i%5)*194
            var y=131+int(i/5)*151
            var card=box(p,x,y,185,143,Q,12,LINE)
            doll(card,a,53,0,70)
            txt(card,model.label(a),6,74,173,35,19,TEXT,true,CENTER)
            txt(card,"歌唱 "+str(a.stats[0]),6,109,173,28,16,MUTED,false,CENTER)
        txt(p,"累積演出 %d 次    ·    團體粉絲 +%s"%[g.shows,number(g.fans)],22,450,850,50,20,MINT)
    var side=box(ui,1048,239,524,546,P,20,LINE)
    if group_edit:
        txt(side,"調整團體成員",22,15,478,50,26,GOLD,true)
        txt(side,"可加入或移除歌手，保留團體演出紀錄。\n異動後默契下降 5 點。",22,81,478,105,20,TEXT,false,LEFT,true)
        btn(side,"儲存成員",22,215,480,60,exp_group_save,GOLD,INK,22)
        btn(side,"取消調整",22,291,480,55,exp_group_edit_cancel,Q,TEXT,20)
    elif exp_group<0:
        txt(side,"成立歌唱團體",22,15,478,50,26,GOLD,true)
        txt(side,"團名",23,72,470,35,18,MUTED)
        var field=input(side,exp_name,"輸入團名",22,111,480,53,exp_group_name)
        field.max_length=16
        txt(side,"成立費 $25,000\n每團 2 至 10 人，每位歌手只能加入一團。\n練習生出道後才可加入。",23,182,474,142,20,TEXT,false,LEFT,true)
        btn(side,"確認成立",22,342,480,60,exp_create,GOLD,INK,23)
        btn(side,"前往招募歌手",22,415,480,55,exp_recruit_singer,Q,MINT,20)
    else:
        var g=groups[exp_group]
        txt(side,"團體企劃",22,12,475,45,26,GOLD,true)
        txt(side,"整體默契  %d / 100"%g.cohesion,22,58,475,36,20,TEXT,true)
        var chem=Business.chemistry(g)
        for i in 3:
            var y=99+i*42
            txt(side,Business.FOCUS[i],23,y,155,35,17,MUTED)
            bar(side,180,y+13,230,float(chem[Business.CHEM[i]])/100.0,MINT,7)
            txt(side,str(chem[Business.CHEM[i]]),416,y,80,35,17,TEXT,true,RIGHT)
        txt(side,"共同訓練項目",23,230,470,32,17,MUTED)
        select_field(side,Business.FOCUS,group_focus,22,264,480,46,group_focus_set)
        var why=Prod.group_reason(model,exp_group,"practice")
        btn(side,"全員訓練 · $12,000",22,318,480,48,exp_group_action.bind(true) if why=="" else Callable(),Q,TEXT,20)
        btn(side,"團體活動",22,370,235,40,go_group_business,GOLD,INK,18)
        btn(side,"製作團體歌曲",267,370,235,40,go_group_project,Q,MINT,18)
        btn(side,"團體演唱會",22,415,235,40,exp_group_action.bind(false),Q,MINT,18)
        btn(side,"全員休息",267,415,235,40,group_rest_action,Q,MINT,18)
        btn(side,"調整成員",22,463,235,50,exp_group_edit,Q,GOLD,19)
        btn(side,"解散團體",267,463,235,50,exp_disband_ask,Q,ROSE,19)

func exp_group_edit():
    group_edit=true
    exp_members=S.meta.groups[exp_group].members.duplicate()
    exp_page=0
    render()

func exp_group_edit_cancel():
    group_edit=false
    exp_members=[]
    exp_page=0
    render()

func exp_group_save():
    var r=Prod.update_group(model,exp_group,exp_members)
    if r.ok:
        group_edit=false
        exp_members=[]
        exp_page=0
    finish(r)

func group_focus_set(i):
    group_focus=i
    render()

var prod_group_target=""
var prod_preferred=""
func go_group_project():
    if exp_group<0 or exp_group>=S.meta.groups.size():return
    var name=str(S.meta.groups[exp_group].name)
    go_projects(0)
    prod_group_target=name
    render()

func go_group_business():
    biz_kind=1
    biz_group=maxi(0,exp_group)
    biz_tab=0
    exp_tab=6
    render()

func exp_create():
    var r=Prod.create_group(model,exp_name,exp_members)
    if r.ok:
        exp_group=S.meta.groups.size()-1
        exp_members=[]
        exp_name=""
        exp_page=0
        go_press()
    finish(r)

func exp_group_action(practice):
    if not practice:
        var booked=model.book_group(exp_group)
        if booked.ok:
            watch_id=booked.job
            site_page=(S.clock.active.size()-1)/4
            page=8
            overlay=""
        finish(booked)
        return
    var r=Prod.group_action(model,exp_group,practice,{"focus":group_focus})
    if r.ok and not practice:
        exp_result=r
        overlay="group_show"
        render()
        save_now()
    else:finish(r)

func exp_disband_ask():
    overlay="disband"
    modal()

func exp_disband():
    var r=Prod.disband(model,exp_group)
    overlay=""
    exp_group=-1
    exp_page=0
    finish(r)

func exp_group_show():
    section("團體演出","星光舞台  ·  第 %d 天"%S.day)
    var p=box(ui,28,179,1048,601,P,20,LINE)
    p.clip_contents=true
    venue_image(p,false,0,0,1048,601)
    var fx=FX.new()
    fx.kind=0
    put(p,fx,0,0,1048,601)
    var count=exp_result.members.size()
    for i in count:
        var a=model.person(exp_result.members[i])
        var w=mini(205,int(850.0/count))
        var x=1048.0*(i+1)/(count+1)-w/2
        doll(p,a,x,235,w,"pop",Callable(),model.label(a))
    var side=box(ui,1094,179,478,601,P,20,LINE)
    txt(side,exp_result.name,22,26,432,57,30,GOLD,true)
    txt(side,"演出評價",22,109,432,43,20,MUTED)
    txt(side,str(exp_result.score)+" 分",22,155,432,77,48,GOLD,true)
    txt(side,"公司收入   "+cash(exp_result.gross)+"\n團體新增粉絲   +"+number(exp_result.fans),22,252,435,107,22,TEXT,false,LEFT,true)
    btn(side,"返回企劃中心",22,487,430,65,exp_show_done,GOLD,INK,23)

func exp_show_done():
    overlay=""
    page=7
    exp_tab=1
    render()

func exp_trainee_select(i):
    exp_trainee_page=i
    render()

func exp_trainees():
    var trainees=S.meta.trainees
    var options=model.s.people.values().filter(func(a):return (a.kind==0 and Scout.stage(model,a.id)>0 and not S.scouting.shortlist.has(a.id)) or trainees.has(a.id))
    if options.is_empty():
        txt(ui,"目前沒有待決定的練習生候選人。",30,260,1000,55,24,MUTED)
        btn(ui,"繼續找 · 星探中心",30,330,420,60,open_scout,Q,GOLD)
        btn(ui,"查看人才庫 · "+str(S.scouting.shortlist.size()),470,330,420,60,open_bank,Q,MINT)
        return
    exp_trainee_page=clampi(exp_trainee_page,0,options.size()-1)
    var a=options[exp_trainee_page]
    var p=box(ui,28,239,472,546,P,20,LINE)
    image_at(p,portrait(a),20,20,432,420 if a.face<96 else 440)
    txt(p,model.label(a)+"   ·   "+a.job,20,461,432,57,24,GOLD,true,CENTER)
    p=box(ui,518,239,1054,546,P,20,LINE)
    var names=options.map(func(v):return ("練習生 · " if trainees.has(v.id) else "新人 · ")+v.name+" / "+v.job)
    select_field(p,names,exp_trainee_page,20,18,1006,55,exp_trainee_select)
    var level=Scout.stage(model,a.id)
    txt(p,a.region+"   ·   "+str(a.age)+" 歲   ·   "+a.job+("   ·   "+a.specialty if level>=3 else ""),23,87,1000,44,22,MINT,true)
    txt(p,a.bio if level>=3 else "可安排試鏡，或先存入人才庫。",23,134,1002,62,20,TEXT,false,LEFT,true)
    txt(p,"主職綜合能力   "+(str(model.score(a,a.role))+" / 100" if level>=3 else "待試鏡"),23,206,600,43,23,TEXT,true)
    if trainees.has(a.id):
        bar(p,24,253,990,model.score(a,a.role)/100.0,MINT)
        var sessions=trainees[a.id].sessions
        txt(p,"培訓次數  %d / 3    ·    出道條件  主職能力 ≥ 40"%sessions,23,274,990,52,23,GOLD,true)
        txt(p,Prod.graduation_reason(model,a.id) if Prod.graduation_reason(model,a.id)!="" else "已符合出道條件",23,330,990,40,19,MUTED)
        var skill=Model.CORE[a.role][0]
        var why=model.reason(a,"train")
        btn(p,"訓練 "+Model.SKILLS[skill]+" · $6,000",22,389,492,63,exp_train.bind(a.id,skill) if why=="" and S.funds>=6000 and a.stats[skill]<Talent.cap(a,skill) else Callable(),Q,TEXT,22)
        btn(p,"正式出道 · $15,000",530,389,497,63,exp_graduate.bind(a.id) if Prod.graduation_reason(model,a.id)=="" else Callable(),GOLD,INK,22)
        btn(p,"安排休息",22,463,492,55,exp_rest.bind(a.id) if model.reason(a,"rest")=="" else Callable(),Q,MINT,20)
    else:
        txt(p,"培訓合約  "+cash(Prod.trainee_fee(model,a))+"   ·   正常簽約 "+cash(model.price(a)),23,250,1000,45,21,GOLD,true)
        var busy=Scout.audition_busy(model,a.id)
        var agent=Scout.audition_agent(model)
        if level<3:
            btn(p,"星探試鏡 · 免費" if not busy else "試鏡進行中",22,301,492,54,scout_audition.bind(a.id,true) if agent>=0 and not busy else Callable(),Q,MINT,20)
            btn(p,"外聘試鏡 · "+cash(Scout.AUDITION_COST),530,301,497,54,scout_audition.bind(a.id,false) if not busy and S.funds>=Scout.AUDITION_COST else Callable(),Q,GOLD,20)
        else:
            txt(p,"已完成試鏡 · 可決定是否簽下",23,301,990,54,20,MINT)
        btn(p,"簽下練習生",22,366,1005,58,exp_enroll.bind(a.id) if Prod.trainee_reason(model,a.id)=="" else Callable(),GOLD,INK,22)
        btn(p,"暫時不簽（存人才庫）",22,436,492,56,trainee_save_next.bind(a.id),Q,VIOLET,20)
        btn(p,"繼續找",530,436,497,56,open_scout,Q,MINT,20)
        txt(p,"具試鏡能力的 S 級以上星探可免試鏡費。",23,498,990,38,16,MUTED)

func trainee_save_next(id):
    var r=Scout.shortlist(model,id)
    if r.ok:exp_trainee_page=0
    finish(r)

func exp_enroll(id):
    finish(Prod.enroll(model,id))

func exp_graduate(id):
    finish(Prod.graduate(model,id))

func exp_train(id,skill):
    finish(model.train(id,skill))

func exp_rest(id):
    finish(model.rest(id))

func exp_shop_cat(i):
    exp_shop_cat_id=i
    exp_shop_page=0
    render()

func exp_target(i):
    exp_target_id=model.own()[i].id
    render()

func exp_shop_page_set(i):
    exp_shop_page=i
    render()

func exp_shop():
    var people=model.own()
    if not people.any(func(a):return a.id==exp_target_id):exp_target_id=people[0].id
    var idx=people.find_custom(func(a):return a.id==exp_target_id)
    for i in 4:
        btn(ui,["道具","宣傳服務","背包","人氣商品"][i],28+i*145,234,137,46,exp_shop_cat.bind(i),GOLD if exp_shop_cat_id==i else Q,INK if exp_shop_cat_id==i else TEXT,18)
    txt(ui,"使用對象",620,234,127,46,19,MUTED)
    select_field(ui,people.map(func(a):return model.label(a)),idx,749,232,409,50,exp_target)
    txt(ui,["購買後存入背包","宣傳預付費用，隔日起每日結算","選擇藝人後使用道具","人氣道具即時生效，每人每日限用一件"][exp_shop_cat_id],1170,232,397,49,17,MINT,false,RIGHT)
    var list=Prod.SHOP.filter(func(d):
        if exp_shop_cat_id==1:return d[4]==-2
        if exp_shop_cat_id==3:return d[4]==-4
        if exp_shop_cat_id==2:return d[4]!=-2 and int(S.meta.inventory.get(d[0],0))>0
        return d[4]!=-2 and d[4]!=-4)
    var pages=maxi(1,ceili(list.size()/8.0))
    exp_shop_page=clampi(exp_shop_page,0,pages-1)
    if list.is_empty():txt(ui,"背包目前沒有道具，先到道具頁購買。",40,360,1000,60,24,MUTED)
    for i in mini(8,list.size()-exp_shop_page*8):
        var d=list[exp_shop_page*8+i]
        var x=28+(i%4)*388
        var y=292+(i/4)*221
        var p=box(ui,x,y,375,210,P,17,LINE)
        txt(p,d[2]+"  /  "+d[1],15,10,345,38,20,GOLD,true)
        txt(p,d[8],15,48,345,39 if d[4]>=0 else 59,16 if d[4]>=0 else 17,TEXT,false,LEFT,true)
        if d[4]>=0:
            var a=people[idx]
            txt(p,str(a.stats[d[4]])+"  ·  經驗 "+str(a.skill_xp[d[4]])+" / 100%",15,87,345,25,16,MINT,true)
        txt(p,("持有 ×"+str(S.meta.inventory.get(d[0],0))) if exp_shop_cat_id==2 else cash(d[3]),16,114 if d[4]>=0 else 108,337,29,19,MINT,true)
        if exp_shop_cat_id==3:
            btn(p,"購買",15,149,163,47,exp_buy.bind(d[0]),Q,TEXT,19)
            btn(p,"使用 ×"+str(S.meta.inventory.get(d[0],0)),188,149,172,47,exp_use.bind(d[0]) if int(S.meta.inventory.get(d[0],0))>0 else Callable(),GOLD,INK,19)
        elif exp_shop_cat_id==2:
            btn(p,"對所選藝人使用",15,149,345,47,exp_use.bind(d[0]) ,Q,TEXT,19)
        elif exp_shop_cat_id==1:
            btn(p,"啟動宣傳",15,149,345,47,exp_launch.bind(d[0]),GOLD,INK,20)
        else:
            btn(p,"購買道具",15,149,345,47,exp_buy.bind(d[0]),Q,TEXT,20)
    pager(ui,exp_shop_page,list.size(),8,758,exp_shop_page_set)

func exp_buy(id):
    finish(Prod.buy(model,id))
func exp_use(id):
    finish(Prod.use_item(model,id,exp_target_id))
func exp_launch(id):
    finish(Prod.launch(model,id,exp_target_id))

func exp_events():
    var p=box(ui,28,240,500,544,P,20,LINE)
    txt(p,"每日隨機事件",22,19,453,52,27,GOLD,true)
    txt(p,"%d 種事件   ·   每時段 22%% 機率"%Prod.EVENTS.size(),22,80,455,45,22,MINT,true)
    txt(p,"事件涵蓋演出、媒體、公益、日常與 KUSO 趣事。\n\n事件出現時，選擇處理方式後才能繼續推進。選項會影響資金、粉絲、心情、疲勞、能力或聲望。",23,133,451,218,21,TEXT,false,LEFT,true)
    txt(p,"已處理 %d 次"%Prod.metric(model,"events"),23,378,450,50,22,GOLD,true)
    txt(p,"目前宣傳活動 %d / 12"%S.meta.campaigns.size(),23,431,450,44,19,MUTED)
    p=box(ui,545,240,1027,544,P,20,LINE)
    txt(p,"事件紀錄",22,15,960,48,25,TEXT,true)
    if S.meta.history.is_empty():txt(p,"推進下一天，遇到事件並處理後會記錄在此。",23,75,975,55,20,MUTED)
    var pages=maxi(1,ceili(S.meta.history.size()/7.0))
    exp_page=clampi(exp_page,0,pages-1)
    for i in mini(7,S.meta.history.size()-exp_page*7):
        var h=S.meta.history[exp_page*7+i]
        var e=Prod.EVENTS[int(h.index)]
        var a=model.person(h.who)
        txt(p,"第 %d 天  ·  %s  ·  %s"%[h.day,model.label(a),e[0]],23,68+i*57,968,30,19,TEXT,true)
        txt(p,Prod.EVENT_FALLBACK[0] if int(h.choice)==2 else e[2][int(h.choice)][0],24,96+i*57,967,26,16,MUTED)
    btn(p,"‹",699,489,72,43,exp_page_set.bind(exp_page-1) if exp_page>0 else Callable(),Q,GOLD)
    txt(p,"%d / %d"%[exp_page+1,pages],775,489,113,43,18,TEXT,true,CENTER)
    btn(p,"›",896,489,72,43,exp_page_set.bind(exp_page+1) if exp_page+1<pages else Callable(),Q,GOLD)

func exp_event_modal(p):
    var pending=S.meta.pending
    if pending.is_empty():return
    var e=Prod.EVENTS[int(pending.index)]
    var a=model.person(pending.who)
    txt(p,"第 %d 天 · %s · %s"%[S.day,Schedule.SHIFTS[int(pending.get("shift",0))],model.label(a)],34,111,695,40,19,MINT,true)
    txt(p,e[0],34,154,692,54,29,GOLD,true)
    txt(p,e[1],34,210,692,95,22,TEXT,false,LEFT,true)
    var choices=Prod.event_options(model,int(pending.index))
    for i in choices.size():
        var o=choices[i]
        var compact=choices.size()>2
        var y=306+i*91 if compact else 321+i*112
        var p2=box(p,32,y,705,86 if compact else 103,Q,14,LINE)
        var effects=[]
        if o[1]!=0:effects.append("資金 "+("%+d"%o[1]))
        if o[2]!=0:effects.append("粉絲 "+("%+d"%o[2]))
        if o[3]!=0:effects.append("心情 "+("%+d"%o[3]))
        if o[4]!=0:effects.append("疲勞 "+("%+d"%o[4]))
        if o[5]>=0:effects.append(Model.SKILLS[o[5]]+" +"+str(o[6]))
        if o[7]!=0:effects.append("聲望 "+("%+d"%o[7]))
        txt(p2,o[0],14,3 if compact else 8,380,38,21,TEXT,true)
        txt(p2," · ".join(effects),14,39 if compact else 46,470,42,16,MUTED,false,LEFT,true)
        btn(p2,"選擇" if o[1]>=0 or S.funds>=-o[1] else "資金不足",502,14 if compact else 22,189,55 if compact else 59,exp_resolve.bind(i) if o[1]>=0 or S.funds>=-o[1] else Callable(),GOLD,INK,20)

func exp_resolve(i):
    var r=Prod.resolve(model,i)
    if r.ok:
        overlay=""
        if int(S.clock.get("advance_target",0))>int(S.clock.tick):model.resume_day()
    finish(r)


func exp_recruit_singer():
    go_market(0)
    filter_by(-2,0,-2)
func next_shift():
    var r=model.advance_shift()
    render()
    toast(r.msg)
    save_now()

func watch_person(id):
    var ceremony=Showbiz.current(model,id)
    if not ceremony.is_empty():
        open_ceremony(int(ceremony.series))
        return
    for ix in S.clock.active.size():
        var j=S.clock.active[ix]
        if id in j.members or id==j.partner:
            site_page=ix/4
            watch_id=j.id
            page=8
            overlay=""
            render()
            return
    open_person(id)

func watch_job(id):
    watch_id=id
    render()

func work_sites():
    section("工作現場","外出通告即時觀看   ·   推進時段後自動結算   ·   點選左側工作切換現場")
    var jobs=S.clock.active
    var j=Schedule.by_id(model,watch_id)
    if j.is_empty() and not jobs.is_empty():
        j=jobs[0]
        watch_id=j.id
    var list=box(ui,27,179,383,607,P,19,LINE)
    txt(list,"外出工作",20,12,240,46,25,TEXT,true)
    chip(list,str(jobs.size())+" 組進行中",208,22,155,MINT,Q,16)
    var pages=maxi(1,ceili(jobs.size()/4.0))
    site_page=clampi(site_page,0,pages-1)
    for i in mini(4,jobs.size()-site_page*4):
        var item=jobs[site_page*4+i]
        var p=box(list,13,66+i*91,357,83,Q,13,GOLD if item.id==watch_id else LINE)
        txt(p,Schedule.NAMES[item.venue]+" · "+(item.group if item.group!="" else model.label(model.person(item.members[0]))),12,3,332,38,19,TEXT,true)
        txt(p,"剩餘 "+Schedule.remaining(item,S.clock.tick),12,41,225,34,16,MUTED)
        btn(p,"觀看",248,41,95,33,watch_job.bind(item.id),P,GOLD,16)
    if pages>1:
        btn(list,"‹",20,435,75,44,site_flip.bind(-1),Q,GOLD,21)
        txt(list,"%d / %d"%[site_page+1,pages],100,435,160,44,18,TEXT,true,CENTER)
        btn(list,"›",270,435,75,44,site_flip.bind(1),Q,GOLD,21)
    if jobs.is_empty():txt(list,"目前沒有外出工作。",20,80,342,49,20,MUTED)
    if not jobs.is_empty():
        btn(list,"暫停自動播放" if auto_watch else "▶ 自動推進",20,512,166,40,toggle_auto,Q,MINT,17)
        btn(list,"推進至完工",196,512,167,40,finish_current_job,Q,GOLD,17)
    if not S.clock.history.is_empty():
        btn(list,"查看最近結算",20,559,343,36,watch_history,Q,MINT,17)
    var stage=box(ui,427,179,1146,607,P,19,LINE)
    stage.clip_contents=true
    if j.is_empty():
        if preview_venue<4:image_at(stage,VENUE_ART[preview_venue],8,8,1130,590)
        elif preview_venue==4:room_pic(stage,5,8,8,1130,590)
        else:venue_image(stage,preview_venue==5,8,8,1130,590)
        var shade=box(stage,200,170,746,180,Color("201632ed"),22,LINE)
        txt(shade,"場地預覽  /  "+PREVIEW_NAMES[preview_venue],18,12,710,58,29,GOLD,true,CENTER)
        txt(shade,"尚無進行中的通告，可先瀏覽場地。",20,78,706,52,21,TEXT,false,CENTER)
        for k in 7:
            btn(stage,PREVIEW_NAMES[k],15+k*158,398,152,51,preview_set.bind(k),GOLD if k==preview_venue else Q,INK if k==preview_venue else TEXT,16)
        btn(stage,"安排通告",389,493,370,59,goto.bind(3),GOLD,INK,23)
        return
    if j.has("biz") and int(j.biz) in [0,1]:venue_image(stage,true,8,8,1130,590)
    elif j.venue==4:venue_image(stage,false,8,8,1130,590)
    elif j.venue<4:image_at(stage,VENUE_ART[j.venue],8,8,1130,590)
    else:room_pic(stage,5,8,8,1130,590)
    var fx=FX.new()
    fx.kind=5 if j.venue==0 else j.role
    put(stage,fx,8,8,1130,590)
    var anim=["pop","film","film","host"][j.role]
    if Schedule.phase(j,S.clock.tick)!="正式製作":anim="idle"
    var members=j.members
    for i in members.size():
        var a=model.person(members[i])
        var x=460+(i-(members.size()-1)*.5)*145
        var c=doll(stage,a,x,223,200,anim,open_person.bind(a.id),model.label(a),16.0)
        c.accent=GOLD
    if j.partner!="":
        var guest=model.person(j.partner)
        var c=doll(stage,guest,745,223,200,anim,open_person.bind(guest.id),model.label(guest),12.0)
        c.flip=-1
    var badge=chip(stage,"●  "+Schedule.NAMES[j.venue]+"   /   現場直播",27,24,310,TEXT,Color("8a2850ed"),19,40)
    chip(stage,Business.KINDS[int(j.biz)] if j.has("biz") else (j.group if j.group!="" else Model.JOB[j.role][j.tier]),720,24,385,MINT,Color("211b36ed"),18,40)
    var band=box(stage,8,506,1130,92,Color("20162feb"),0)
    txt(band,Schedule.phase(j,S.clock.tick)+"  ·  "+Schedule.SHIFTS[S.clock.tick%3],22,3,590,40,21,TEXT,true)
    var ratio=clampf(float(S.clock.tick-j.start)/float(j.end-j.start),0,1)
    bar(band,23,53,755,ratio,MINT,8)
    txt(band,"第 %d / %d 天"%[int((S.clock.tick-j.start)/3)+1,ceili((j.end-j.start)/3.0)],787,22,313,46,20,GOLD,true,RIGHT)

func finish_current_job():
    var j=Schedule.by_id(model,watch_id)
    if j.is_empty():return
    var end=int(j.end)
    while S.clock.tick<end and S.meta.pending.is_empty() and Model.Seasons.next_report(model)<0 and Business.next_notice(model).is_empty():
        model.advance_shift()
    auto_watch=false
    render()
    save_now()
    toast("已處理至第 %d 天"%S.day+(" · 請先處理事件" if not S.meta.pending.is_empty() else " · 工作進度已更新"))

func site_flip(d):
    site_page+=d
    var ix=clampi(site_page*4,0,S.clock.active.size()-1)
    if not S.clock.active.is_empty():watch_id=S.clock.active[ix].id
    render()

func preview_set(i):
    preview_venue=i
    render()

func watch_history():
    if S.clock.history.is_empty():return
    var h=S.clock.history[0]
    if not h.result.get("ok",false):
        toast("最近工作未完成")
        return
    if h.job.group!="":
        exp_result=h.result
        overlay="group_show"
    else:
        result=h.result.duplicate(true)
        result.role=int(result.role)
        overlay="show"
    render()

func award_pick(i):
    award_index=i
    render()

func award_turn(d):
    award_page=clampi(award_page+d,0,ceili(Awards.SERIES.size()/6.0)-1)
    render()

func award_fast_forward():
    var due=Awards.deadline(award_index,S.day)
    if S.day>=due+5:due+=Awards.PERIOD
    var target=due+5
    while S.day<target and S.meta.pending.is_empty() and Model.Seasons.next_report(model)<0 and Showbiz.next_notice(model).is_empty() and Business.next_notice(model).is_empty():
        model.advance()
    render()
    save_now()
    toast("已推進至第 %d 天"%S.day+(" · 請處理事件" if not S.meta.pending.is_empty() else ""))

func award_center():
    section("國際獎季","")
    for i in 3:
        btn(ui,["頒獎典禮","典禮邀約","成就稱號"][i],955+i*204,111,193,48,award_tab_pick.bind(i),GOLD if award_tab==i else Q,INK if award_tab==i else TEXT,19)
    if award_tab==1:
        invitation_center()
        return
    if award_tab==2:
        achievement_center()
        return
    var list=box(ui,27,179,462,605,P,20,LINE)
    txt(list,"典禮名單",20,12,400,48,25,TEXT,true)
    for k in 6:
        var i=award_page*6+k
        if i>=Awards.SERIES.size():break
        var series=Awards.SERIES[i]
        btn(list,series[0]+"  ·  "+Awards.market_label(series),18,70+k*70,426,60,award_pick.bind(i),GOLD if i==award_index else Q,INK if i==award_index else TEXT,21)
    btn(list,"‹",18,515,93,51,award_turn.bind(-1),Q,GOLD,23)
    txt(list,"%d / %d"%[award_page+1,ceili(Awards.SERIES.size()/6.0)],120,515,210,51,20,TEXT,true,CENTER)
    btn(list,"›",345,515,93,51,award_turn.bind(1),Q,GOLD,23)
    var series=Awards.SERIES[award_index]
    var p=box(ui,507,179,1066,605,P,20,LINE)
    txt(p,series[0],23,13,580,55,32,GOLD,true)
    chip(p,Awards.market_label(series)+"  ·  每 60 天一屆",655,23,250,MINT,Q,17,38)
    image_at(p,STAGES[award_index],925,12,110,110)
    btn(p,"",925,12,110,110,open_ceremony.bind(award_index),Color.TRANSPARENT)
    var due=Awards.deadline(award_index,S.day)
    txt(p,"評選截止 第 %d 天  ·  入圍 %d 天  ·  頒獎 %d 天"%[due,due+2,due+5],24,72,1008,44,21,TEXT)
    txt(p,"獎項類別  "+ " / ".join(PackedStringArray(series[3].map(func(c):return c[0]))),24,120,1008,45,19,MUTED)
    box(p,24,174,1016,1,LINE,0)
    btn(p,"本屆",784,180,112,40,award_mode.bind(false),GOLD if not award_history else Q,INK if not award_history else TEXT,17)
    btn(p,"歷屆",910,180,112,40,award_mode.bind(true),GOLD if award_history else Q,INK if award_history else TEXT,17)
    if award_history:
        var n=0
        for h in S.awards.honors:
            if int(h.series)!=award_index:continue
            var cat=series[3][int(h.category)][0]
            txt(p,"第 %d 天  ·  %s  ·  %s"%[h.due+5,cat,h.winner.artist],25,232+n*64,1008,57,20,GOLD if h.ours else TEXT,h.ours)
            n+=1
            if n>=4:break
        if n==0:txt(p,"尚無頒獎紀錄",25,244,980,50,23,MUTED)
        btn(p,"推進至頒獎",24,515,290,62,award_fast_forward,GOLD,INK,22)
        btn(p,"觀看舞台動畫",335,515,250,62,open_ceremony.bind(award_index),Q,MINT,20)
        return
    var latest=[]
    var latest_due=-1
    for r in S.awards.rounds:
        if int(r.series)==award_index:
            if int(r.due)>latest_due:
                latest=[]
                latest_due=int(r.due)
            if int(r.due)==latest_due:latest.append(r)
    if latest.is_empty():
        txt(p,"尚未公布入圍名單",25,192,980,50,25,TEXT,true)
        txt(p,"作品完成後依職涯、地區與評選期間自動參與。\n表現、競爭者與評審評分共同決定結果。",25,249,980,88,21,MUTED,false,LEFT,true)
    else:
        txt(p,"第 %d 天截止的入圍名單"%latest_due,25,185,980,43,23,TEXT,true)
        for k in latest.size():
            var r=latest[k]
            var y=232+k*54
            var cat=series[3][int(r.category)][0]
            var names=r.nominees.map(func(n):return str(n.artist))
            var winner="待頒獎"
            if r.winner!="":
                for n in r.nominees:
                    if n.key==r.winner:winner=n.artist
            txt(p,cat+"  ·  "+winner,25,y,1008,27,19,GOLD,true)
            txt(p,"、".join(PackedStringArray(names)),25,y+26,1008,27,17,MUTED)
    btn(p,"推進至頒獎",24,515,290,62,award_fast_forward,GOLD,INK,22)
    btn(p,"觀看舞台動畫",335,515,250,62,open_ceremony.bind(award_index),Q,MINT,20)
    txt(p,"入圍或高人氣可收到典禮邀約。",600,515,430,62,18,MUTED)


func award_mode(history):
    award_history=history
    render()

func artist_awards(id):
    award_history=true
    for h in S.awards.honors:
        if id in h.winner.members:
            award_index=int(h.series)
            award_page=award_index/6
            break
    goto(9)

func open_scout():
    overlay="scout"
    scout_agent=clampi(scout_agent,0,S.scouting.agents.size()-1)
    render()

func scout_market():
    goto(1)

func scout_set_agent(i):
    scout_agent=i
    render()
func scout_set_place(i):
    scout_place=i
    if scout_role>=0 and -1 not in Scout.ROLES[i] and scout_role not in Scout.ROLES[i]:scout_role=-1
    render()
func scout_set_role(i):
    scout_role=i-1
    render()
func scout_set_rank(i):
    hire_rank=i
    render()
func scout_set_hire_role(i):
    hire_role=i-1
    render()
func scout_search():
    finish(Scout.search(model,scout_agent,scout_place,scout_role))
func scout_hire():
    finish(Scout.hire(model,hire_rank,hire_role))
func scout_assess(id):
    finish(Scout.assess(model,scout_agent,id))

func scout_center():
    txt(ui,"星探中心",33,105,480,58,31,TEXT,true)
    txt(ui,"派遣搜尋、試鏡與深度評估",520,109,765,48,19,MUTED,false,RIGHT)
    btn(ui,"‹  藝人市場",1320,110,250,49,scout_market,Q,GOLD)
    var p=box(ui,27,177,759,608,P,20,LINE)
    txt(p,"搜尋與評估",24,15,650,51,27,GOLD,true)
    var agents=[]
    for i in S.scouting.agents.size():
        var a=S.scouting.agents[i]
        agents.append(str(i+1)+" · "+Scout.RANKS[int(a.rank)]+" 星探 · "+("全職涯" if a.role<0 else Model.ROLES[int(a.role)])+(" · 忙碌" if Scout.agent_busy(model,i) else ""))
    scout_agent=clampi(scout_agent,0,agents.size()-1)
    txt(p,"派遣星探",24,74,140,45,19,MUTED)
    select_field(p,agents,scout_agent,160,72,570,48,scout_set_agent)
    txt(p,"搜尋地點",24,132,140,45,19,MUTED)
    select_field(p,Scout.PLACES,scout_place,160,130,570,48,scout_set_place)
    txt(p,"職涯偏好",24,190,140,45,19,MUTED)
    select_field(p,["全部職涯"]+Model.ROLES,scout_role+1,160,188,570,48,scout_set_role)
    var d=Scout.DAYS[scout_place]
    txt(p,"搜尋 %d 至 %d 天 · 費用 %s"%[d[0],d[1],cash(Scout.COST[scout_place])],24,249,700,49,21,TEXT)
    if scout_place==0:txt(p,"校園搜尋優先發現 13–17 歲候選人",24,280,700,24,16,MINT)
    btn(p,"派遣搜尋",24,305,706,58,scout_search if Scout.available(model,scout_agent) else Callable(),GOLD,INK,22)
    txt(p,"進行中的派遣",24,378,700,40,21,MINT,true)
    if S.scouting.jobs.is_empty():txt(p,"目前沒有派遣。",24,426,700,45,19,MUTED)
    for i in mini(4,S.scouting.jobs.size()):
        var j=S.scouting.jobs[i]
        var job=Scout.PLACES[int(j.place)] if j.type=="search" else "評估 · "+model.label(model.person(j.who))
        txt(p,str(int(j.agent)+1)+" 號 · "+job+" · 剩餘 "+str(int(j.end)-S.day)+" 天",24,421+i*42,706,40,19,TEXT)
    var q=box(ui,805,177,768,608,P,20,LINE)
    txt(q,"聘用星探",24,15,680,51,27,GOLD,true)
    select_field(q,Scout.RANKS,hire_rank,24,81,332,53,scout_set_rank)
    select_field(q,["全職涯"]+Model.ROLES,hire_role+1,374,81,365,53,scout_set_hire_role)
    txt(q,"聘用費 "+cash(Scout.HIRE[hire_rank])+" · "+str(S.scouting.agents.size())+" / 4 位",24,146,710,44,21,TEXT)
    txt(q,"R 可觀察，S 可試鏡，SR／SSR 可深度評估。專長會提高對應人才的發掘權重。",24,194,710,77,20,MUTED,false,LEFT,true)
    btn(q,"聘用星探",24,273,714,55,scout_hire if S.scouting.agents.size()<4 else Callable(),Q,MINT,21)
    box(q,24,350,714,1,LINE,0)
    txt(q,"已發現 %d 位藝人"%S.scouting.known.size(),24,368,710,45,24,TEXT,true)
    txt(q,"市場只列出已發現的人才。點選檔案後可繼續評估、試鏡或提出合約。",24,418,710,74,20,MUTED,false,LEFT,true)
    btn(q,"人才庫 · "+str(S.scouting.shortlist.size()),24,516,340,60,open_bank,Q,MINT,21)
    btn(q,"查看藝人市場",382,516,356,60,scout_market,GOLD,INK,21)

func scout_profile(a):
    var level=Scout.stage(model,a.id)
    btn(ui,"‹   返回人才庫" if profile_from_bank else "‹   返回市場",27,113,207,49,back,Q,TEXT,19)
    txt(ui,"星探情報  /  "+Scout.STAGES[level],258,115,700,44,22,MUTED)
    btn(ui,"修改藝人資料",1330,114,239,48,open_rename,Q,VIOLET,19)
    var p=box(ui,28,179,449,600,P,20,LINE)
    image_at(p,portrait(a),10,10,429,429)
    txt(p,model.label(a),20,448,409,53,29,TEXT,true,CENTER)
    txt(p,a.region+"  ·  "+a.job,20,505,409,41,20,MINT,false,CENTER)
    var q=box(ui,496,179,557,600,P,20,LINE)
    txt(q,"人才情報",24,15,502,52,30,GOLD,true)
    txt(q,"調查進度  "+Scout.STAGES[level],24,70,502,42,21,MINT,true)
    bar(q,25,117,504,level/4.0,MINT)
    if level>=4:
        txt(q,"深度評估 · 屬性天賦",24,133,505,38,21,GOLD,true)
        for i in 8:
            var x=25+(i%2)*258
            var y=177+int(i/2)*62
            txt(q,Model.SKILLS[i]+"  "+Talent.GRADES[int(a.grades[i])],x,y,245,30,19,MINT,true)
            txt(q,"能力 %d / %d"%[a.stats[i],Talent.cap(a,i)],x,y+29,245,29,17,MUTED)
        txt(q,"成長潛力 %d · 敬業度 %d · 口碑 %d"%[a.potential,a.professional,a.reputation],24,439,509,44,18,MINT)
        txt(q,"性格 · "+Model.TRAITS[a.trait],24,487,500,37,18,TEXT)
    elif level>=2:
        txt(q,"主要天賦推估",24,135,505,42,21,TEXT,true)
        for j in 3:
            var i=Model.CORE[a.role][j]
            var grade=int(a.grades[i])
            var low=maxi(0,grade-1)
            var high=mini(6,grade+1)
            txt(q,Model.SKILLS[i]+"  ·  "+Talent.GRADES[low]+" ～ "+Talent.GRADES[high],26,181+j*40,500,37,20,MINT)
            if level>=3:
                txt(q,"能力 "+str(a.stats[i]),345,181+j*40,180,37,18,TEXT,false,RIGHT)
        if level>=3:
            txt(q,"知名度 Lv.%d · %s"%[Talent.level(a)+1,Talent.TITLES[Talent.level(a)]],24,332,500,40,19,MUTED)
        txt(q,"完整天賦與潛力需深度評估。",24,528,505,43,18,MUTED)
    else:txt(q,"尚未確認能力與天賦。",24,150,500,55,21,MUTED)
    var r=box(ui,1071,179,502,600,P,20,LINE)
    txt(r,"評估與合約",24,15,449,51,26,GOLD,true)
    var agents=[]
    for ag in S.scouting.agents:agents.append(Scout.RANKS[int(ag.rank)]+" · "+("全職涯" if ag.role<0 else Model.ROLES[int(ag.role)]))
    select_field(r,agents,scout_agent,24,79,451,52,scout_set_agent)
    scout_agent=clampi(scout_agent,0,S.scouting.agents.size()-1)
    var rank=int(S.scouting.agents[scout_agent].rank)
    var can=level in [1,3] and Scout.available(model,scout_agent) and level+1<=Scout.MAX_STAGE[rank]
    if level in [1,3]:
        var next=Scout.STAGES[level+1]
        btn(r,"安排"+next+" · "+cash(4000*level),24,145,451,55,scout_assess.bind(a.id) if can else Callable(),Q,MINT,19)
    elif level==4:
        txt(r,"深度評估已完成",24,145,451,55,20,MINT)
    if level<3:
        var assigned=Scout.audition_agent(model)
        var busy=Scout.audition_busy(model,a.id)
        btn(r,"星探試鏡 · 免費" if not busy else "試鏡／評估進行中",24,211,451,51,scout_audition.bind(a.id,true) if assigned>=0 and not busy else Callable(),Q,MINT,19)
        btn(r,"外聘試鏡 · "+cash(Scout.AUDITION_COST),24,270,451,51,scout_audition.bind(a.id,false) if not busy and S.funds>=Scout.AUDITION_COST else Callable(),Q,GOLD,19)
        txt(r,"需空閒 S 級以上星探可免試鏡費。",24,326,451,34,16,MUTED)
    else:
        txt(r,"已取得試鏡資料",24,211,451,55,19,MUTED)
    if a.kind==0:
        txt(r,"預估簽約金  "+cash(model.price(a)),24,364,451,40,20,TEXT,true)
        btn(r,"洽談簽約",24,411,451,49,open_popup.bind("sign") if model.offer_reason(a)=="" else Callable(),GOLD,INK,19)
        btn(r,"簽下練習生",24,467,451,49,exp_enroll.bind(a.id) if Prod.trainee_reason(model,a)=="" else Callable(),Q,MINT,19)
    elif a.kind in [1,2]:
        if a.kind==2:txt(r,"可直接提出條件 · 默契越高越容易接受",24,300,451,35,17,MINT)
        txt(r,"預估簽約金 · "+cash(model.price(a)),24,350,451,35,19,TEXT,true)
        if a.kind==2:
            btn(r,"洽談轉會",24,388,451,42,open_popup.bind("sign") if model.offer_reason(a)=="" else Callable(),GOLD,INK,18)
        txt(r,"選擇我方搭檔",24,433,451,29,17,MUTED)
        choose_own(r,24,461,451)
        var me=model.person(sel)
        var why=model.work_reason(me,a.role,0,a)
        btn(r,"邀請共演",24,519,451,32,perform.bind(a.role,0,a.id) if why=="" else Callable(),Q,MINT,18)
    var saved=S.scouting.shortlist.has(a.id)
    btn(r,"移出人才庫" if saved else "暫時不簽 · 存人才庫",24,555,451,40,bank_remove.bind(a.id) if saved else scout_save.bind(a.id,true),Q,VIOLET,18)

func scout_audition(id,free):
    var ix=Scout.audition_agent(model) if free else -1
    if free and ix<0:
        toast("需要空閒的 S 級以上星探")
        return
    finish(Scout.audition(model,id,ix))

func scout_save(id,save):
    finish(Scout.shortlist(model,id,save))

func open_bank():
    bank_page=0
    profile_from_bank=false
    overlay="bank"
    render()

func bank_flip(i):
    bank_page=i
    render()

func talent_bank():
    txt(ui,"人才庫",33,105,450,58,31,TEXT,true)
    btn(ui,"繼續搜尋",1120,110,215,49,open_scout,Q,MINT,20)
    btn(ui,"返回",1350,110,220,49,back,Q,TEXT,20)
    var people=[]
    for id in S.scouting.shortlist:
        var a=model.person(id)
        if not a.is_empty() and a.kind!=3:people.append(a)
    bank_page=clampi(bank_page,0,maxi(0,int((people.size()-1)/12)))
    if people.is_empty():
        txt(ui,"人才庫目前沒有候選人。",250,300,1100,70,28,MUTED,true,CENTER)
        btn(ui,"前往星探中心",580,395,440,66,open_scout,GOLD,INK,22)
    for i in mini(12,people.size()-bank_page*12):
        bank_card(people[bank_page*12+i],28+i%4*390,190+int(i/4)*169)
    pager(ui,bank_page,people.size(),12,735,bank_flip)

func bank_card(a,x,y):
    var p=box(ui,x,y,374,157,P,17,LINE)
    image_at(p,portrait(a),10,10,86,86)
    txt(p,model.label(a),105,8,257,38,22,TEXT,true)
    txt(p,a.region+" · "+a.job,105,47,257,30,17,MINT)
    txt(p,Scout.STAGES[Scout.stage(model,a.id)],105,78,257,25,16,MUTED)
    btn(p,"查看資料",10,108,173,40,open_person.bind(a.id),Q,GOLD,18)
    btn(p,"移出人才庫",190,108,174,40,bank_remove.bind(a.id),Q,VIOLET,18)

func bank_remove(id):
    var was_profile=overlay=="profile"
    var r=Scout.shortlist(model,id,false)
    if r.ok and was_profile:
        overlay="bank" if profile_from_bank else ""
        profile_from_bank=false
    finish(r)

func open_rename():
    var a=model.person(focus_id)
    rename_name=a.name
    rename_stage=a.stage
    rename_age=str(a.age)
    rename_specialty=a.specialty
    rename_bio=a.bio
    overlay="rename"
    render()
func rename_text(value,key):
    if key=="name":rename_name=value
    elif key=="stage":rename_stage=value
    elif key=="age":rename_age=value
    elif key=="specialty":rename_specialty=value
    elif key=="bio":rename_bio=value
func close_rename():
    overlay="profile"
    render()
func save_rename():
    if not rename_age.is_valid_int():
        toast("請輸入有效年齡")
        return
    var r=model.update_profile(focus_id,rename_name,rename_stage,int(rename_age),rename_specialty,rename_bio)
    if r.ok:overlay="profile"
    finish(r)
func rename_dialog():
    var dim=box(ui,0,0,1600,900,Color("070412d9"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,405,104,790,692,P,24,LINE)
    txt(p,"修改藝人資料",30,20,700,55,30,GOLD,true)
    for row in [["本名","name",rename_name,"2 至 24 字"],["藝名","stage",rename_stage,"留空時使用本名"],["年齡","age",rename_age,"13 至 90"],["專長","specialty",rename_specialty,"職涯專長"],["簡介","bio",rename_bio,"最多 180 字"]]:
        var i=[ "name","stage","age","specialty","bio" ].find(row[1])
        txt(p,row[0],30,92+i*84,110,52,21,TEXT)
        input(p,row[2],row[3],146,92+i*84,612,55,rename_text.bind(row[1]),180 if i==4 else 24)
    txt(p,"藝人 ID、作品與養成進度會保留。",30,518,730,43,19,MUTED)
    btn(p,"取消",30,598,285,61,close_rename,Q,TEXT)
    btn(p,"儲存資料",370,598,389,61,save_rename,GOLD,INK,22)

func offer_set(i):
    offer_premium=i
    render()

var breakthrough_skill=0
func open_breakthrough():
    breakthrough_skill=0
    overlay="breakthrough"
    render()
func set_breakthrough(i):
    breakthrough_skill=i
    render()
func close_breakthrough():
    overlay="profile"
    render()
func confirm_breakthrough():
    var result=Talent.breakthrough(model,focus_id,breakthrough_skill)
    if result.ok:overlay="profile"
    finish(result)
func breakthrough_dialog():
    var dim=box(ui,0,0,1600,900,Color("070412d9"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,430,170,740,560,P,24,LINE)
    var a=model.person(focus_id)
    txt(p,"天賦突破",30,20,670,55,30,GOLD,true)
    select_field(p,Model.SKILLS,breakthrough_skill,30,95,680,54,set_breakthrough)
    var i=breakthrough_skill
    var grade=int(a.grades[i])
    txt(p,"目前 %s · 能力 %d / %d"%[Talent.GRADES[grade],a.stats[i],Talent.cap(a,i)],30,171,675,47,22,MINT,true)
    txt(p,"能力達上限前 5 點，並累積 3 次訓練或作品後可突破。",30,234,675,70,20,MUTED,false,LEFT,true)
    txt(p,"已達最高品質" if grade==6 else "突破費用 "+cash(25000*(grade+1)),30,313,675,46,21,TEXT)
    btn(p,"取消",30,466,285,62,close_breakthrough,Q,TEXT)
    btn(p,"確認突破",339,466,369,62,confirm_breakthrough,GOLD,INK,22)

func award_tab_pick(i):
    award_tab=i
    award_list_page=0
    achievement_page=0
    render()

func invite_turn(d):
    award_list_page=maxi(0,award_list_page+d)
    render()

func take_invite(id):
    finish(Showbiz.accept(model,id))

func invitation_center():
    var p=box(ui,27,179,1546,605,P,20,LINE)
    txt(p,"典禮工作與邀請函",22,12,690,48,27,GOLD,true)
    txt(p,"入圍自動取得出席邀約 · 高人氣可受邀 · 主持另有酬勞",680,14,837,42,19,MUTED,false,RIGHT)
    var items=[]
    for o in S.showbiz.offers:
        if o.status!="expired":items.append(o)
    items.sort_custom(func(a,b):
        if (a.status=="open")!=(b.status=="open"):return a.status=="open"
        return Showbiz.event_day(a)<Showbiz.event_day(b))
    var pages=maxi(1,ceili(items.size()/4.0))
    award_list_page=clampi(award_list_page,0,pages-1)
    if items.is_empty():
        txt(p,"目前沒有邀約",24,97,1100,52,26,TEXT,true)
        txt(p,"完成作品並等待入圍名單公布。高人氣藝人也可能收到嘉賓或主持邀請。",24,150,1250,50,21,MUTED)
        btn(p,"查看頒獎日程",24,225,250,55,award_tab_pick.bind(0),Q,MINT)
    else:
        for k in mini(4,items.size()-award_list_page*4):
            var o=items[award_list_page*4+k]
            var a=model.person(o.person)
            var y=69+k*117
            var row=box(p,20,y,1506,108,Q,14,LINE)
            image_at(row,STAGES[int(o.series)],10,9,90,90)
            txt(row,Awards.SERIES[int(o.series)][0]+"頒獎典禮 · "+Showbiz.kind_name(o.kind),116,6,725,42,23,TEXT,true)
            txt(row,model.label(a)+"  ·  第 %d 天 · 佔用一天"%Showbiz.event_day(o),116,50,700,42,19,MUTED)
            btn(row,"舞台動畫",1030,28,150,51,open_invite_stage.bind(o.id),P,MINT,18)
            var labels={"open":"接受邀約","booked":"已排程","done":"已完成","expired":"已結束"}
            btn(row,labels[o.status],1200,26,280,55,take_invite.bind(o.id) if o.status=="open" else Callable(),GOLD if o.status=="open" else P,INK if o.status=="open" else MUTED,20)
    btn(p,"‹",23,548,80,44,invite_turn.bind(-1) if award_list_page>0 else Callable(),Q,GOLD)
    txt(p,"%d / %d"%[award_list_page+1,pages],111,548,150,44,19,TEXT,true,CENTER)
    btn(p,"›",268,548,80,44,invite_turn.bind(1) if award_list_page<pages-1 else Callable(),Q,GOLD)
    txt(p,"預約後會保留典禮檔期，與工作及練習互斥。",800,548,716,44,18,MUTED,false,RIGHT)

func achievement_turn(d):
    achievement_page=maxi(0,achievement_page+d)
    render()

func equip_title(id):
    finish(Showbiz.set_title(model,id))

func achievement_center():
    var before=S.showbiz.unlocked.size()
    Showbiz.sync(model)
    if S.showbiz.unlocked.size()!=before:save_now()
    var p=box(ui,27,179,1546,605,P,20,LINE)
    var title=Showbiz.title_name(model)
    txt(p,"成就圖鑑",22,12,380,48,27,GOLD,true)
    txt(p,"目前稱號  ·  "+(title if title!="" else "尚未裝備")+"   /   %d 張已解鎖"%S.showbiz.unlocked.size(),610,12,640,48,21,MINT,true,RIGHT)
    btn(p,"取消稱號",1280,15,239,43,equip_title.bind(""),Q,MUTED,18)
    var pages=ceili(Showbiz.GOALS.size()/4.0)
    achievement_page=clampi(achievement_page,0,pages-1)
    for k in 4:
        var goal=Showbiz.GOALS[achievement_page*4+k]
        var done=goal[0] in S.showbiz.unlocked
        var n=Showbiz.metric(model,goal[3])
        var row=box(p,20,69+k*117,1506,108,Q,14,LINE)
        image_at(row,icon(11,GOLD if done else MUTED),23,26,53,53)
        txt(row,goal[1]+"  ·  稱號「"+goal[5]+"」",96,7,830,42,23,TEXT,true)
        txt(row,goal[2]+"  ·  "+str(mini(n,int(goal[4])))+" / "+str(goal[4]),96,50,850,42,19,MUTED)
        var equipped=S.showbiz.title==goal[0]
        btn(row,"已裝備" if equipped else ("裝備稱號" if done else "未解鎖"),1200,26,280,55,equip_title.bind(goal[0]) if done and not equipped else Callable(),GOLD if done and not equipped else P,INK if done and not equipped else MUTED,20)
    btn(p,"‹",23,548,80,44,achievement_turn.bind(-1) if achievement_page>0 else Callable(),Q,GOLD)
    txt(p,"%d / %d"%[achievement_page+1,pages],111,548,150,44,19,TEXT,true,CENTER)
    btn(p,"›",268,548,80,44,achievement_turn.bind(1) if achievement_page<pages-1 else Callable(),Q,GOLD)
    txt(p,"解鎖後永久保留 · 稱號可自由切換",800,548,716,44,18,MUTED,false,RIGHT)

func open_ceremony(i):
    if overlay!="ceremony":ceremony_return=overlay
    ceremony_index=clampi(i,0,11)
    ceremony_person=""
    overlay="ceremony"
    render()

func open_invite_stage(id):
    var o=Showbiz.find(model,id)
    if o.is_empty():return
    open_ceremony(int(o.series))
    ceremony_person=o.person
    render()

func ceremony_turn(d):
    ceremony_person=""
    ceremony_index=posmod(ceremony_index+d,12)
    render()

func close_ceremony():
    overlay=ceremony_return
    render()

func ceremony_view():
    var series=Awards.SERIES[ceremony_index]
    section("頒獎典禮現場","舞台燈光與星光效果即時播放")
    var p=box(ui,27,179,1546,605,P,20,LINE)
    var stage=box(p,15,15,575,575,DEEP,16)
    stage.clip_contents=true
    image_at(stage,STAGES[ceremony_index],0,0,575,575)
    if ceremony_person!="":
        var a=model.person(ceremony_person)
        if not a.is_empty():
            doll(stage,a,226,280,125,"host" if a.role==3 or a.sub==3 else ("film" if a.role in [1,2] else "pop"))
    var fx=CeremonyFX.new()
    put(stage,fx,0,0,575,575)
    var ribbon=box(stage,15,512,545,48,Color("20182de9"),12)
    txt(ribbon,"STARMAKER  ·  典禮舞台",12,0,521,48,19,GOLD,true,CENTER)
    txt(p,series[0],624,28,859,63,38,GOLD,true)
    txt(p,Awards.market_label(series)+"  ·  每 60 天一屆",626,99,840,48,23,MINT,true)
    var due=Awards.deadline(ceremony_index,S.day)
    txt(p,"下次頒獎  第 %d 天"%(due+5),626,166,850,50,23,TEXT,true)
    var cats=series[3].map(func(c):return str(c[0]))
    txt(p,"獎項  ·  "+" / ".join(PackedStringArray(cats)),626,224,860,68,21,MUTED,false,LEFT,true)
    txt(p,"入圍可安排出席。高人氣藝人有機會受邀，主持職涯亦可能取得司儀通告。",626,302,854,84,21,TEXT,false,LEFT,true)
    btn(p,"‹ 上一座舞台",626,416,240,54,ceremony_turn.bind(-1),Q,GOLD)
    btn(p,"下一座舞台 ›",885,416,240,54,ceremony_turn.bind(1),Q,GOLD)
    btn(p,"返回",626,508,240,62,close_ceremony,Q,TEXT,22)
    btn(p,"查看典禮邀約",885,508,315,62,go_invitations,GOLD,INK,22)

func go_invitations():
    ceremony_return=""
    overlay=""
    page=9
    award_tab=1
    award_list_page=0
    render()

func open_archive():
    archive_page=0
    overlay="archive"
    render()

func archive_turn(n):
    archive_page=n
    render()

func close_archive():
    overlay="profile"
    render()

func archive_view():
    var a=model.person(focus_id)
    if a.is_empty():return
    var rows=Archive.for_person(model,focus_id)
    var pages=maxi(1,ceili(rows.size()/6.0))
    archive_page=clampi(archive_page,0,pages-1)
    section("作品與成績",model.label(a)+"  ·  已記錄 %d 件作品"%rows.size())
    btn(ui,"音樂試聽 · %d 首"%MusicCatalog.NAMES.size(),1080,113,240,49,open_music_library,Q,MINT,19)
    btn(ui,"‹ 返回藝人檔案",1338,113,230,49,close_archive,Q,TEXT,19)
    var p=box(ui,27,179,1546,605,P,20,LINE)
    if rows.is_empty():
        txt(p,"目前沒有作品紀錄",28,28,900,54,26,GOLD,true)
        txt(p,"完成工作後，作品名稱、評分、成果與酬勞會保存在這裡。",28,85,1300,48,20,MUTED)
    for i in mini(6,rows.size()-archive_page*6):
        var r=rows[archive_page*6+i]
        var row=box(p,20,17+i*86,1506,78,Q,13,LINE)
        chip(row,Model.ROLES[int(r.role)],15,20,142,VIOLET,P,18,37)
        txt(row,r.title,174,5,530,39,22,TEXT,true)
        txt(row,("加盟前 · 第 %d 季"%int(r.season)+" · "+str(r.source)) if r.get("prior",false) else "第 %d 天"%r.day,175,43,510,29,17,MUTED)
        var value_text=number(int(r.value)) if float(r.value)==floor(float(r.value)) else "%.1f"%float(r.value)
        var metric=" · "+r.metric+" "+value_text+r.unit if r.metric!="" else ""
        txt(row,"評分 %d"%r.score+metric,710,8,380,60,18,MINT,true)
        txt(row,"歷史作品" if r.get("prior",false) else cash(r.pay),1090,8,205,60,20,GOLD,true,RIGHT)
        var external=r.get("prior",false) or r.get("external",false)
        if not external:
            btn(row,"觀看作品 ▶",1311,15,177,48,open_replay.bind(r),P,GOLD,18)
        else:
            txt(row,"加盟前紀錄",1305,15,180,48,17,MUTED,false,CENTER)
    btn(p,"‹",23,548,80,44,archive_turn.bind(archive_page-1) if archive_page>0 else Callable(),Q,GOLD)
    txt(p,"%d / %d"%[archive_page+1,pages],111,548,150,44,19,TEXT,true,CENTER)
    btn(p,"›",268,548,80,44,archive_turn.bind(archive_page+1) if archive_page+1<pages else Callable(),Q,GOLD)
    txt(p,"最多保留最近 %d 筆公司作品紀錄"%Archive.LIMIT,800,548,716,44,18,MUTED,false,RIGHT)

func journal_tab(i):
    journal_mode=i
    log_page=0
    render()

func finance_mode(i):
    fin_mode=i
    fin_offset=0
    fin_page=0
    render()

func finance_turn(d):
    var length=Finance.LENGTHS[fin_mode]
    var max_back=int((int(S.day)-1)/length)
    fin_offset=clampi(fin_offset+d,-max_back,0)
    fin_page=0
    render()

func finance_filter(i):
    fin_filter=i
    fin_page=0
    render()

func finance_page(i):
    fin_page=i
    render()

func journal():
    section("公司財務","")
    btn(ui,"收支報表",1160,110,195,49,journal_tab.bind(0),GOLD if journal_mode==0 else Q,INK if journal_mode==0 else TEXT,20)
    btn(ui,"公司日誌",1368,110,200,49,journal_tab.bind(1),GOLD if journal_mode==1 else Q,INK if journal_mode==1 else TEXT,20)
    if journal_mode==1:
        journal_log()
        return
    var report=Finance.summary(S.finance,S.day,fin_mode,fin_offset)
    var p=box(ui,27,179,482,605,P,20,LINE)
    txt(p,"收支總覽",22,15,435,50,27,TEXT,true)
    for i in 3:
        btn(p,["按週","按月","按年"][i],22+i*146,78,136,48,finance_mode.bind(i),GOLD if fin_mode==i else Q,INK if fin_mode==i else TEXT,20)
    btn(p,"‹",22,141,61,44,finance_turn.bind(-1) if fin_offset>-int((int(S.day)-1)/Finance.LENGTHS[fin_mode]) else Callable(),Q,GOLD)
    txt(p,"第 %d %s"%[report.index,Finance.NAMES[fin_mode]],91,139,290,48,21,TEXT,true,CENTER)
    btn(p,"›",395,141,61,44,finance_turn.bind(1) if fin_offset<0 else Callable(),Q,GOLD)
    txt(p,"第 %d 至 %d 天"%[report.first,report.last],22,193,435,41,19,MUTED,false,CENTER)
    for i in 3:
        var label=["收入","支出","淨額"][i]
        var amount=[report.income,report.expense,report.net][i]
        var y=251+i*89
        box(p,22,y,437,1,LINE,0)
        txt(p,label,25,y+10,125,60,22,MUTED,true)
        txt(p,cash(amount),145,y+10,305,60,29,MINT if i==0 or (i==2 and amount>=0) else ROSE,true,RIGHT)
    txt(p,"目前資金  "+cash(S.funds),23,527,431,49,20,GOLD,true)
    if S.finance.partial:
        txt(p,"舊存檔僅能回補保留的日誌。",23,573,431,28,15,MUTED)
    var right=box(ui,528,179,1044,605,P,20,LINE)
    txt(right,"收支項目",22,14,400,48,26,TEXT,true)
    for i in 3:
        btn(right,["全部","收入","支出"][i],558+i*151,17,140,44,finance_filter.bind(i),GOLD if fin_filter==i else Q,INK if fin_filter==i else TEXT,18)
    var rows=report.rows.filter(func(r):return fin_filter==0 or (r.income if fin_filter==1 else not r.income))
    var pages=maxi(1,ceili(rows.size()/8.0))
    fin_page=clampi(fin_page,0,pages-1)
    if rows.is_empty():txt(right,"此期間尚無符合條件的收支。",24,92,970,60,21,MUTED)
    for i in mini(8,rows.size()-fin_page*8):
        var r=rows[fin_page*8+i]
        var y=73+i*57
        box(right,22,y,998,1,LINE,0)
        chip(right,"收入" if r.income else "支出",24,y+12,83,MINT if r.income else ROSE,Q,16,32)
        txt(right,r.kind,122,y+4,620,48,20,TEXT)
        txt(right,cash(r.amount),746,y+4,265,48,21,MINT if r.income else ROSE,true,RIGHT)
    btn(right,"‹",23,548,80,44,finance_page.bind(fin_page-1) if fin_page>0 else Callable(),Q,GOLD)
    txt(right,"%d / %d"%[fin_page+1,pages],111,548,150,44,19,TEXT,true,CENTER)
    btn(right,"›",268,548,80,44,finance_page.bind(fin_page+1) if fin_page+1<pages else Callable(),Q,GOLD)

# Independent production planning
var prod_genre=0
var prod_titles=[]
var prod_ids=[]
var prod_helpers_ids=[]

func go_projects(role=0):
    prod_preferred=sel
    prod_type=[0,2,3,4][clampi(role,0,3)]
    prod_genre=0
    prod_id=-1
    prod_title=0
    prod_owner=0
    prod_step=0
    prod_helper=0
    page=7
    overlay=""
    exp_tab=5
    render()

func cancel_project_dialog():
    var dim=box(ui,0,0,1600,900,Color("070412cd"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,415,240,770,420,P,26,LINE)
    txt(p,"取消製作企劃",34,25,700,60,31,GOLD,true)
    txt(p,"已支付的費用不會退還。進行中的階段須先完成。",34,110,700,100,23,TEXT,false,LEFT,true)
    btn(p,"返回",34,315,329,65,back,Q,TEXT,22)
    btn(p,"確定取消",394,315,338,65,cancel_project_confirm,GOLD,INK,22)

func cancel_project_confirm():
    var r=Projects.cancel(model,prod_id)
    overlay=""
    if r.ok:prod_id=-1
    finish(r)
    save_now()

func ceremony_notice_dialog():
    if current_ceremony_notice.is_empty():return
    var n=current_ceremony_notice
    var series=Awards.SERIES[int(n.series)]
    var dim=box(ui,0,0,1600,900,Color("070412cd"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,415,150,770,598,P,26,LINE)
    image_at(p,STAGES[int(n.series)],535,26,199,160)
    txt(p,"頒獎典禮通知",34,25,490,59,31,GOLD,true)
    txt(p,series[0],34,90,490,55,28,TEXT,true)
    txt(p,"第 %d 天頒獎 · 距今 %d 天"%[int(n.due)+5,maxi(0,int(n.due)+5-int(S.day))],34,153,490,45,21,MINT)
    txt(p,"旗下入圍名單" if not n.nominees.is_empty() else "目前無旗下入圍者",34,224,700,45,23,GOLD,true)
    txt(p,"、".join(PackedStringArray(n.nominees)) if not n.nominees.is_empty() else "人氣較高的藝人仍有機會收到嘉賓或主持邀約。",34,275,700,130,22,TEXT,false,LEFT,true)
    btn(p,"稍後查看",34,481,329,71,ceremony_notice_ack.bind(false),Q,TEXT,22)
    btn(p,"查看典禮與邀約",394,481,338,71,ceremony_notice_ack.bind(true),GOLD,INK,22)

func ceremony_notice_ack(open_page):
    if current_ceremony_notice.is_empty():return
    var n=current_ceremony_notice
    Showbiz.acknowledge(model,int(n.series),int(n.due))
    current_ceremony_notice={}
    overlay=ceremony_notice_return
    if open_page:
        award_index=int(n.series)
        award_page=int(award_index/6)
        award_tab=0
        page=9
        overlay=""
    render()
    save_now()

func project_notice_dialog():
    if project_notice.is_empty():return
    var p=Projects.find(model,project_notice.project)
    if p.is_empty():return
    var ix=int(project_notice.step)
    var defs=Projects.project_stages(p)
    var dim=box(ui,0,0,1600,900,Color("070412cd"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var panel=box(dim,415,150,770,598,P,26,LINE)
    txt(panel,"自主製作進度",34,24,690,60,31,GOLD,true)
    box(panel,34,101,700,1,LINE,0)
    txt(panel,"《"+str(p.title)+"》",34,122,690,55,26,TEXT,true)
    txt(panel,defs[ix][0]+" 已完成",34,187,690,50,23,MINT,true)
    txt(panel,"階段品質  "+str(p.steps[ix].quality)+" 分",34,242,690,43,21,TEXT)
    var next=Projects.next_ready(p)
    var detail="所有階段已完成，可以前往發表作品。" if Projects.complete(p) else ("下一個可安排階段 · "+str(defs[next][0]) if next>=0 else "其他階段仍在進行中。")
    txt(panel,detail,34,299,690,100,21,MUTED,false,LEFT,true)
    btn(panel,"稍後安排",34,481,329,71,project_notice_later,Q,TEXT,22)
    btn(panel,"前往企劃",394,481,338,71,project_notice_open,GOLD,INK,22)

func project_notice_later():
    if not project_notice.is_empty():Projects.acknowledge(model,project_notice.project,project_notice.step)
    project_notice={}
    overlay=project_notice_return
    project_notice_return=""
    render()
    save_now()

func project_notice_open():
    if project_notice.is_empty():return
    var id=int(project_notice.project)
    var p=Projects.find(model,id)
    Projects.acknowledge(model,id,int(project_notice.step))
    project_notice={}
    project_notice_return=""
    if p.is_empty():overlay="";render();return
    page=7
    exp_tab=5
    prod_id=id
    prod_step=major_step(p)
    prod_helper=0
    overlay=""
    render()
    save_now()

func major_step(p):
    var next=Projects.next_ready(p)
    if next>=0:return next
    for i in p.steps.size():
        if p.steps[i].state=="running":return i
    return 0

func prod_change_type(i):
    prod_type=i
    prod_genre=0
    prod_title=0
    prod_owner=0
    render()

func prod_change_genre(i):
    prod_genre=i
    prod_title=0
    render()

func prod_change_title(i):
    prod_title=i
    render()

func prod_change_owner(i):
    prod_owner=i
    render()

func prod_select(i):
    prod_id=-1 if i==0 else prod_ids[i-1]
    prod_step=0 if prod_id<0 else major_step(Projects.find(model,prod_id))
    prod_helper=0
    render()

func prod_gallery_pick(id):
    prod_id=id
    var p=Projects.find(model,id)
    prod_step=major_step(p)
    prod_helper=0
    render()

func prod_gallery_turn(d):
    prod_gallery_page=clampi(prod_gallery_page+d,0,maxi(0,ceili(S.projects.size()/6.0)-1))
    render()

func prod_create():
    if prod_owners.is_empty() or prod_titles.is_empty():return
    var owner=str(prod_owners[prod_owner])
    var r=Projects.create_group(model,int(owner.substr(6)),prod_type,prod_titles[prod_title]) if owner.begins_with("group:") else Projects.create(model,owner,prod_type,prod_titles[prod_title])
    if r.ok:
        prod_id=r.id
        prod_step=0
        prod_helper=0
    finish(r)

func prod_choose_step(i):
    prod_step=i
    prod_helper=0
    render()

func prod_choose_helper(i):
    prod_helper=i
    render()

func prod_assign():
    if prod_id<0:return
    var helper="" if prod_helper==0 else prod_helpers_ids[prod_helper]
    var result_stage=Projects.assign(model,prod_id,prod_step,helper)
    if result_stage.ok:
        var available_step=Projects.next_ready(Projects.find(model,prod_id))
        if available_step>=0:prod_step=available_step
        prod_helper=0
    finish(result_stage)

func prod_publish():
    var r=Projects.publish(model,prod_id)
    prod_helper=0
    if r.ok:go_press()
    finish(r)
    save_now()

func project_center():
    var left=box(ui,28,239,510,546,P,20,LINE)
    var ordered=S.projects.filter(func(p):return p.status=="draft")
    var released=S.projects.filter(func(p):return p.status=="released")
    released.reverse()
    ordered.append_array(released)
    prod_ids=ordered.map(func(p):return int(p.id))
    var existing=["＋ 建立新企劃"]
    for p in ordered:existing.append(p.title+" · "+("已發表" if p.status=="released" else "製作中"))
    if not prod_ids.has(prod_id):prod_id=-1
    select_field(left,existing,prod_ids.find(prod_id)+1,20,16,470,52,prod_select)
    if prod_id<0:
        txt(left,"大項 · 作品類型",21,78,465,30,18,MUTED)
        select_field(left,Projects.TYPES,prod_type,21,109,468,48,prod_change_type)
        txt(left,"中項 · 類型風格",21,164,465,30,18,MUTED)
        select_field(left,WorkCategories.GENRES[prod_type],prod_genre,21,195,468,48,prod_change_genre)
        prod_titles=WorkCategories.titles(prod_type,Projects.titles(prod_type),prod_genre).filter(func(t):return not S.projects.any(func(p):return p.type==prod_type and p.title==t))
        prod_title=clampi(prod_title,0,maxi(0,prod_titles.size()-1))
        txt(left,"小項 · 作品名稱",21,250,465,30,18,MUTED)
        if not prod_titles.is_empty():
            select_field(left,prod_titles,prod_title,21,281,468,48,prod_change_title)
        else:txt(left,"此類型作品已建立",21,281,468,48,19,ROSE)
        prod_owners=[]
        for a in model.own():
            if not S.meta.trainees.has(a.id) and (a.role==Projects.ROLES[prod_type] or a.sub==Projects.ROLES[prod_type]):
                prod_owners.append(a.id)
        if prod_type in [0,1]:
            for i in S.meta.groups.size():prod_owners.append("group:"+str(i))
        var owner_names=prod_owners.map(func(id):return "團體 · "+str(S.meta.groups[int(id.substr(6))].name) if str(id).begins_with("group:") else model.label(model.person(id)))
        if prod_preferred!="":
            if prod_owners.has(prod_preferred):prod_owner=prod_owners.find(prod_preferred)
            prod_preferred=""
        if prod_group_target!="":
            for i in prod_owners.size():
                var id=str(prod_owners[i])
                if id.begins_with("group:") and S.meta.groups[int(id.substr(6))].name==prod_group_target:prod_owner=i
            prod_group_target=""
        prod_owner=clampi(prod_owner,0,maxi(0,prod_owners.size()-1))
        txt(left,"主藝人／歌唱團體",21,336,465,30,18,MUTED)
        if not prod_owners.is_empty():
            select_field(left,owner_names,prod_owner,21,367,468,48,prod_change_owner)
        else:txt(left,"沒有對應職涯的已出道藝人",21,367,468,48,19,ROSE)
        btn(left,"建立企劃",21,451,468,64,prod_create if not prod_owners.is_empty() and not prod_titles.is_empty() else Callable(),GOLD,INK,22)
    else:
        var p=Projects.find(model,prod_id)
        txt(left,"《"+p.title+"》",21,85,468,66,25,GOLD,true,LEFT,true)
        var owner=model.person(p.owner)
        doll(left,owner,155,159,177)
        txt(left,str(p.get("group",model.label(owner))),21,397,468,45,24,TEXT,true,CENTER)
        txt(left,Projects.TYPES[p.type]+" · "+("已發表" if p.status=="released" else "製作中"),21,443,468,35,18,MINT,false,CENTER)
        if p.status=="draft":
            btn(left,"取消企劃",21,482,468,43,func():overlay="cancel_project";render(),Q,ROSE,18)
        else:txt(left,"發表次數 "+str(p.attempts),21,482,468,37,18,MUTED,false,CENTER)
    var right=box(ui,555,239,1018,546,P,20,LINE)
    if prod_id<0:
        if not S.projects.is_empty():
            txt(right,"作品總覽  ·  點選作品查看製作細項",25,12,960,47,25,GOLD,true)
            prod_gallery_page=clampi(prod_gallery_page,0,maxi(0,ceili(S.projects.size()/6.0)-1))
            for j in mini(6,S.projects.size()-prod_gallery_page*6):
                var item=ordered[prod_gallery_page*6+j]
                var c=box(right,24+(j%2)*491,72+int(j/2)*135,478,122,Q,15,LINE)
                txt(c,"《"+str(item.title)+"》",15,6,445,43,22,TEXT,true)
                var done=item.steps.filter(func(t):return t.state=="done").size()
                txt(c,Projects.TYPES[int(item.type)]+" · "+("已發表" if item.status=="released" else "%d / %d 階段"%[done,item.steps.size()]),15,49,445,31,18,MINT)
                txt(c,model.label(model.person(item.owner))+"   ›",15,82,445,31,17,MUTED)
                btn(c,"",0,0,478,122,prod_gallery_pick.bind(int(item.id)),Color.TRANSPARENT)
            btn(right,"‹",650,485,75,45,prod_gallery_turn.bind(-1) if prod_gallery_page>0 else Callable(),Q,GOLD)
            txt(right,"%d / %d"%[prod_gallery_page+1,ceili(S.projects.size()/6.0)],730,485,145,45,18,MUTED,true,CENTER)
            btn(right,"›",881,485,75,45,prod_gallery_turn.bind(1) if (prod_gallery_page+1)*6<S.projects.size() else Callable(),Q,GOLD)
            return
        txt(right,"製作流程",25,20,960,50,27,GOLD,true)
        txt(right,"選擇作品與主藝人後，逐項安排製作。可同時進行沒有前置條件的階段。",25,88,959,87,22,TEXT,false,LEFT,true)
        txt(right,"自己創作不需合作費，創作及後製時間為兩倍。也可找已發掘的藝人合作，讓不同人同時進行。",25,181,959,96,21,MUTED,false,LEFT,true)
        txt(right,"單曲需完成作詞、作曲與錄歌。專輯需完成兩首歌及母帶。影視與節目需完成企劃、排練、拍攝及後製。",25,291,959,110,21,MUTED,false,LEFT,true)
        txt(right,"發表有失敗機率。失敗會損失預算、人氣與聲望，需重做最後階段。",25,426,959,80,21,ROSE,false,LEFT,true)
        return
    var p=Projects.find(model,prod_id)
    var defs=Projects.project_stages(p)
    prod_step=clampi(prod_step,0,defs.size()-1)
    btn(right,"作品總覽",308,9,177,41,prod_select.bind(0),Q,GOLD,18)
    var done_count=p.steps.filter(func(t):return t.state=="done").size()
    txt(right,"製作階段  ·  %d / %d"%[done_count,p.steps.size()],21,10,466,42,23,TEXT,true)
    for i in defs.size():
        var t=p.steps[i]
        var state={"open":"待安排","running":"進行中","done":"完成"}[t.state]
        if t.state=="open" and not Projects.ready(p,i):state="未解鎖"
        var y=57+i*61
        var c=box(right,18,y,467,56,Q,10,GOLD if i==prod_step else LINE)
        txt(c,defs[i][0],12,2,245,48,19,TEXT,true)
        txt(c,state,255,2,198,48,17,MINT if t.state=="done" else MUTED,false,RIGHT)
        btn(c,"",0,0,467,56,prod_choose_step.bind(i),Color.TRANSPARENT)
    var detail=box(right,503,16,496,509,Q,15,LINE)
    var t=p.steps[prod_step]
    var d=defs[prod_step]
    txt(detail,d[0],17,12,461,48,25,GOLD,true)
    txt(detail,"需求能力 · "+Model.SKILLS[d[1]],17,61,460,39,19,MINT)
    if p.status=="released":
        txt(detail,"作品已發表，可至藝人檔案查看成績。",17,114,460,100,21,TEXT,false,LEFT,true)
    elif Projects.complete(p):
        var quality=roundi(p.steps.reduce(func(sum,s):return sum+int(s.quality),0)/float(p.steps.size()))
        var chance=clampi(42+int(quality*0.55)-int(p.attempts)*2,35,95)
        txt(detail,"全部階段已完成",17,112,460,44,22,MINT,true)
        txt(detail,"製作品質 %d · 成功率 %d%%"%[quality,chance],17,164,460,47,20,TEXT)
        txt(detail,"發表費 "+cash(12000+int(p.type)*4500),17,215,460,44,19,MUTED)
        btn(detail,"發表作品",17,411,460,65,prod_publish,GOLD,INK,23)
    elif t.state=="running":
        txt(detail,"進行中 · 剩餘 "+Schedule.remaining(t,S.clock.tick),17,115,460,60,20,TEXT)
        txt(detail,model.label(model.person(t.who)),17,179,460,46,20,MINT)
    elif t.state=="done":
        txt(detail,"已完成 · 品質 "+str(t.quality),17,115,460,60,21,MINT)
        txt(detail,"執行人員 · "+model.label(model.person(t.who)),17,184,460,60,20,TEXT)
    elif not Projects.ready(p,prod_step):
        var waiting=[]
        for required in d[3]:
            if p.steps[required].state!="done":waiting.append(defs[required][0])
        txt(detail,"請先完成"+"、".join(waiting),17,115,460,96,21,MUTED,false,LEFT,true)
        btn(detail,"查看前置階段",17,411,460,65,prod_choose_step.bind(major_step(p)),Q,MINT,20)
    else:
        prod_helpers_ids=[str(p.owner)]
        var is_support=Projects.supporting(p,prod_step)
        var blocked=model.reason(model.person(p.owner),"train")
        var names=["請選擇配角" if is_support else (model.label(model.person(p.owner))+" · "+("自己製作" if blocked=="" else blocked))]
        if not d[4]:
            for a in S.people.values():
                if a.id==p.owner or S.meta.trainees.has(a.id):continue
                if is_support and not (a.role in [1,2] or a.sub in [1,2]):continue
                if a.kind!=3 and Scout.stage(model,a.id)==0:continue
                if Schedule.occupied(model,a.id) or (a.kind==3 and model.reason(a,"train")!=""):continue
                prod_helpers_ids.append(a.id)
                names.append(model.label(a)+(" · 團員創作" if a.id in p.get("members",[]) else " · "+cash(6000+int(a.stats[d[1]])*160)))
        prod_helper=clampi(prod_helper,0,names.size()-1)
        txt(detail,"執行人員",17,108,460,35,18,MUTED)
        select_field(detail,names,prod_helper,17,146,460,53,prod_choose_helper)
        var internal=prod_helper==0 or prod_helpers_ids[prod_helper] in p.get("members",[])
        var duration=int(d[2])*(2 if internal and not d[4] else 1)
        txt(detail,"時間 · %d 個時段"%duration,17,210,460,42,19,TEXT)
        txt(detail,"合作費 · "+cash(0 if prod_helper==0 or prod_helpers_ids[prod_helper] in p.get("members",[]) else 6000+int(model.person(prod_helpers_ids[prod_helper]).stats[d[1]])*160),17,257,460,43,19,MUTED)
        if d[4]:txt(detail,"全團共同錄音" if p.has("group") and int(d[1])==0 else "此階段由主藝人執行",17,306,460,44,18,MUTED)
        if is_support and names.size()==1:
            txt(detail,"尚無可用配角，請先招募演員或等候空檔。",17,310,460,69,18,ROSE,false,LEFT,true)
        var why_assign="" if prod_helper>0 else ("請選擇配角" if is_support else blocked)
        btn(detail,"安排此階段" if why_assign=="" else why_assign,17,411,460,65,prod_assign if why_assign=="" else Callable(),GOLD,INK,22)

var listing_price="250"

func biz_tab_set(i):
    biz_tab=i
    render()
func biz_kind_set(i):
    biz_kind=i
    render()
func biz_group_set(i):
    biz_group=i
    render()
func biz_person_set(i):
    biz_person=i
    render()
func biz_host_set(i):
    biz_host=i
    render()
func biz_goods_set(i):
    biz_goods=i
    biz_price=str(Business.PRICES[i])
    render()
func biz_qty_set(i):
    biz_qty=i
    render()
func biz_mode_set(group):
    biz_new_group=group
    render()
func biz_price_text(value):
    biz_price=value
func listing_price_text(value):
    listing_price=value
func biz_listing_set(i):
    biz_listing=i
    listing_price=str(S.biz.merch[i].price)
    render()
func biz_book():
    var group= biz_kind in Business.GROUP
    var solo="" if group else biz_people[biz_person]
    var host=biz_hosts[biz_host] if biz_kind in Business.PROGRAM and not biz_hosts.is_empty() else ""
    var r=Business.book(model,biz_kind,solo,biz_group if group else -1,host)
    if r.ok:
        watch_id=r.job
        site_page=(S.clock.active.size()-1)/4
        page=8
        overlay=""
    finish(r)
func biz_produce():
    var price=int(biz_price) if biz_price.is_valid_int() else 0
    var owner="" if biz_new_group or biz_people.is_empty() else biz_people[biz_person]
    finish(Business.produce(model,biz_goods,owner,biz_group if biz_new_group else -1,[100,300,1000][biz_qty],price))
func biz_reprice():
    if S.biz.merch.is_empty():return
    var price=int(listing_price) if listing_price.is_valid_int() else 0
    finish(Business.price(model,S.biz.merch[biz_listing].id,price))
func biz_stop():
    if not S.biz.merch.is_empty():finish(Business.stop(model,S.biz.merch[biz_listing].id))
func merch_image(parent,goods,x,y,side,ids=[]):
    var tex=load("res://art/merch/goods_%d.webp"%clampi(goods,0,Business.GOODS.size()-1))
    var faces=[]
    for id in ids:
        var a=model.person(id)
        if not a.is_empty():faces.append(portrait(a))
    var preview=MerchPreview.new()
    preview.setup(goods,faces,tex)
    return put(parent,preview,x,y,side,side)
func merch_delete_request():
    if S.biz.merch.is_empty():return
    merch_delete_id=int(S.biz.merch[biz_listing].id)
    overlay="merch_delete"
    render()
func merch_delete_confirm():
    var r=Business.remove(model,merch_delete_id)
    merch_delete_id=0
    biz_listing=0
    overlay=""
    finish(r)
func merch_delete_cancel():
    merch_delete_id=0
    overlay=""
    render()
func merch_delete_dialog():
    var dim=box(ui,0,0,1600,900,Color("070412cd"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,415,240,770,420,P,26,LINE)
    txt(p,"刪除周邊販售紀錄",34,25,700,60,31,GOLD,true)
    txt(p,"商品將下架，剩餘庫存不退費。既有收入、分潤與財務流水會保留。",34,110,700,110,23,TEXT,false,LEFT,true)
    btn(p,"返回",34,315,329,65,merch_delete_cancel,Q,TEXT,22)
    btn(p,"確定刪除",394,315,338,65,merch_delete_confirm,GOLD,INK,22)
func merch_notice_dialog():
    var n=Business.next_notice(model)
    if n.is_empty():return
    var dim=box(ui,0,0,1600,900,Color("070412cd"),0)
    dim.mouse_filter=Control.MOUSE_FILTER_STOP
    var p=box(dim,415,150,770,598,P,26,LINE)
    merch_image(p,int(n.goods),501,28,231,n.members)
    txt(p,"周邊已售完",34,25,455,60,31,GOLD,true)
    txt(p,Business.GOODS[int(n.goods)]+" · #"+str(int(n.id)),34,94,452,53,25,TEXT,true)
    txt(p,"第 %d 天 · 共售出 %d 件"%[n.day,n.sold],34,154,452,46,21,MINT)
    txt(p,"已自動停止販售，可至周邊販售查看紀錄或重新製作上架。",34,250,698,115,23,TEXT,false,LEFT,true)
    btn(p,"知道了",34,481,329,71,merch_notice_ack.bind(false),Q,TEXT,22)
    btn(p,"查看周邊",394,481,338,71,merch_notice_ack.bind(true),GOLD,INK,22)
func merch_notice_ack(open_page):
    var n=Business.next_notice(model)
    if not n.is_empty() and open_page:
        for i in S.biz.merch.size():
            if int(S.biz.merch[i].id)==int(n.id):biz_listing=i;break
        page=7
        exp_tab=6
        biz_tab=1
    Business.acknowledge(model)
    overlay=""
    render()
    save_now()

func business_center():
    for i in 3:
        btn(ui,["活動與節目","周邊販售","商務紀錄"][i],28+i*516,234,500,48,biz_tab_set.bind(i),GOLD if biz_tab==i else Q,INK if biz_tab==i else TEXT,21)
    var left=box(ui,28,297,758,487,P,20,LINE)
    var right=box(ui,805,297,768,487,P,20,LINE)
    var groups=S.meta.groups
    biz_group=clampi(biz_group,0,maxi(0,groups.size()-1))
    var group_names=groups.map(func(g):return g.name+" · 默契 "+str(g.cohesion))
    var people=model.own().filter(func(a):return not S.meta.trainees.has(a.id))
    if biz_tab==0:
        txt(left,"安排活動",23,12,700,48,26,GOLD,true)
        select_field(left,Business.KINDS,biz_kind,23,65,709,51,biz_kind_set)
        var group=biz_kind in Business.GROUP
        if group:
            txt(left,"參與團體",23,126,700,34,18,MUTED)
            if not groups.is_empty():select_field(left,group_names,biz_group,23,161,709,49,biz_group_set)
            else:txt(left,"請先成立歌唱團體",23,161,700,49,21,ROSE)
        else:
            biz_people=people.filter(func(a):return biz_kind!=2 or a.role==0 or a.sub==0).map(func(a):return a.id)
            biz_person=clampi(biz_person,0,maxi(0,biz_people.size()-1))
            txt(left,"參與藝人",23,126,700,34,18,MUTED)
            if not biz_people.is_empty():select_field(left,biz_people.map(func(id):return model.label(model.person(id))),biz_person,23,161,709,49,biz_person_set)
            else:txt(left,"沒有符合職涯的藝人",23,161,700,49,20,ROSE)
        biz_hosts=people.filter(func(a):return (a.role==3 or a.sub==3) and (not groups[biz_group].members.has(a.id) if group and not groups.is_empty() else (biz_people.is_empty() or a.id!=biz_people[biz_person]))).map(func(a):return a.id)
        biz_host=clampi(biz_host,0,maxi(0,biz_hosts.size()-1))
        if biz_kind in Business.PROGRAM:
            txt(left,"自家主持人",23,222,700,34,18,MUTED)
            if not biz_hosts.is_empty():select_field(left,biz_hosts.map(func(id):return model.label(model.person(id))),biz_host,23,257,709,49,biz_host_set)
            else:txt(left,"請先簽下不同的主持人",23,257,700,49,20,ROSE)
        txt(left,"預算 "+cash(Business.COST[biz_kind])+" · "+str(Business.SHIFTS[biz_kind])+" 個時段",23,319,709,44,21,MINT,true)
        var enabled=(not groups.is_empty() if group else not biz_people.is_empty()) and (not biz_kind in Business.PROGRAM or not biz_hosts.is_empty())
        btn(left,"確認安排",23,383,709,66,biz_book if enabled else Callable(),GOLD,INK,23)
        txt(right,Business.KINDS[biz_kind],24,15,715,55,28,GOLD,true)
        txt(right,"活動會占用所有參與者的檔期。完成後依表現與粉絲規模計算參與人次、收入及藝人分潤。",24,82,713,103,21,TEXT,false,LEFT,true)
        txt(right,"自家節目可邀請旗下歌手或整團，搭配另一位旗下主持人。",24,194,713,82,20,MUTED,false,LEFT,true)
        if group and not groups.is_empty():
            var chem=Business.chemistry(groups[biz_group])
            for i in 3:
                txt(right,Business.FOCUS[i]+" "+str(chem[Business.CHEM[i]]),24,293+i*48,260,40,19,MINT,true)
                bar(right,283,309+i*48,430,float(chem[Business.CHEM[i]])/100.0,MINT,7)
    elif biz_tab==1:
        txt(left,"製作周邊商品",23,12,480,48,26,GOLD,true)
        select_field(left,Business.GOODS,biz_goods,23,64,474,49,biz_goods_set)
        btn(left,"個人",23,125,229,42,biz_mode_set.bind(false),GOLD if not biz_new_group else Q,INK if not biz_new_group else TEXT,19)
        btn(left,"團體",265,125,232,42,biz_mode_set.bind(true),GOLD if biz_new_group else Q,INK if biz_new_group else TEXT,19)
        if biz_new_group:
            if not groups.is_empty():select_field(left,group_names,biz_group,23,178,474,49,biz_group_set)
            else:txt(left,"尚無團體",23,178,474,49,20,ROSE)
        else:
            biz_people=people.map(func(a):return a.id)
            biz_person=clampi(biz_person,0,maxi(0,biz_people.size()-1))
            if not biz_people.is_empty():select_field(left,biz_people.map(func(id):return model.label(model.person(id))),biz_person,23,178,474,49,biz_person_set)
        select_field(left,["100 件","300 件","1,000 件"],biz_qty,23,239,229,49,biz_qty_set)
        input(left,biz_price,"售價 20–2000",265,239,232,49,biz_price_text,4)
        var preview_ids=groups[biz_group].members if biz_new_group and not groups.is_empty() else ([biz_people[biz_person]] if not biz_new_group and not biz_people.is_empty() else [])
        merch_image(left,biz_goods,520,64,213,preview_ids)
        txt(left,Business.GOODS[biz_goods],520,284,213,38,19,GOLD,true,CENTER)
        txt(left,"每件成本 "+cash(Business.UNIT_COST[biz_goods]),23,306,474,49,19,MINT)
        txt(left,"建議售價 "+cash(Business.PRICES[biz_goods]),23,354,474,40,18,MUTED)
        btn(left,"製作並上架",23,410,709,64,biz_produce if (not groups.is_empty() if biz_new_group else not people.is_empty()) else Callable(),GOLD,INK,23)
        txt(right,"販售中與庫存",24,12,470,48,26,GOLD,true)
        if S.biz.merch.is_empty():
            txt(right,"尚未上架商品。每日依粉絲數與售價結算銷量。",24,85,468,110,21,MUTED,false,LEFT,true)
        else:
            biz_listing=clampi(biz_listing,0,S.biz.merch.size()-1)
            var labels=S.biz.merch.map(func(m):return "#%d %s · %s"%[m.id,Business.GOODS[int(m.goods)],model.label(model.person(m.members[0]))])
            select_field(right,labels,biz_listing,24,65,474,50,biz_listing_set)
            var m=S.biz.merch[biz_listing]
            merch_image(right,int(m.goods),520,12,220,m.members)
            txt(right,"庫存 %d · 已售 %d"%[m.stock,m.sold],24,131,474,45,20,TEXT,true)
            txt(right,"收入 "+cash(m.revenue),24,178,474,43,20,MINT,true)
            txt(right,"狀態 · "+("已售完" if m.stock==0 else "販售中" if m.active else "已停止"),24,225,474,40,19,MINT)
            input(right,listing_price,"新售價",24,280,335,50,listing_price_text,4)
            btn(right,"更新售價",372,280,367,50,biz_reprice,Q,GOLD,20)
            btn(right,"停止販售",24,346,350,54,biz_stop if m.active else Callable(),Q,ROSE,20)
            btn(right,"刪除販售紀錄",389,346,350,54,merch_delete_request,Q,ROSE,20)
        txt(right,"銷售收入扣除 20% 藝人分潤。刪除紀錄會保留財務流水。",24,414,717,59,18,MUTED,false,LEFT,true)
    else:
        txt(left,"最近活動",24,15,700,50,26,GOLD,true)
        if S.biz.history.is_empty():txt(left,"完成活動後會顯示成果。",24,80,700,60,21,MUTED)
        for i in mini(7,S.biz.history.size()):
            var h=S.biz.history[i]
            txt(left,"第 %d 天 · %s · %d 人次 · 評價 %d"%[h.day,Business.KINDS[int(h.kind)],h.audience,h.score],24,73+i*53,710,45,19,TEXT)
        txt(right,"收入與支出",24,15,700,50,26,GOLD,true)
        txt(right,"活動與周邊的每日收入、分潤及預算記錄於公司日誌的財務報表。",24,80,713,100,21,MUTED,false,LEFT,true)
        btn(right,"查看公司報表",24,202,715,56,goto.bind(5),Q,MINT,21)

# Completed works and the music library share the same player.
const REPLAY_CUES=[
    [],
    [preload("res://audio/replay/cue_1_0.ogg"),preload("res://audio/replay/cue_1_1.ogg")],
    [preload("res://audio/replay/cue_2_0.ogg"),preload("res://audio/replay/cue_2_1.ogg")],
    [preload("res://audio/replay/cue_3_0.ogg"),preload("res://audio/replay/cue_3_1.ogg")]
]
const REPLAY_SCENES=[
    ["前奏","主歌","副歌","尾奏"],["開場","衝突","轉折","片尾"],
    ["開場","發展","高潮","片尾"],["節目開場","來賓訪談","現場互動","節目收尾"]
]
const FAN_ART=preload("res://art/fan_meeting.webp")
const CONCERT_ART=preload("res://art/concert.webp")
var delegate_return=""

func venue_image(p,fan,x,y,w,h):
    var img=image_at(p,FAN_ART if fan else CONCERT_ART,x,y,w,h)
    img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
    return img

func contract_amount_changed(value):
    contract_amount=value
    if is_instance_valid(contract_summary):contract_summary.text=contract_summary_text()

func contract_year_changed(i):
    contract_years=i+1
    if is_instance_valid(contract_summary):contract_summary.text=contract_summary_text()

func contract_summary_text():
    var a=model.person(focus_id)
    if a.is_empty():return ""
    var amount=int(contract_amount) if contract_amount.is_valid_int() else 0
    var fee=model.Contracts.buyout(model,a) if not contract_renew else 0
    var chance=model.Contracts.chance(model,a,amount,contract_years)
    return "簽約金 %s  +  轉會費 %s  =  %s\n預估接受機率 %d%%  ·  合約至第 %d 天"%[cash(amount),cash(fee),cash(amount+fee),chance,S.day+contract_years*360]

func open_renewal():
    var a=model.person(focus_id)
    if a.is_empty() or not a.has("deal"):return
    handoff["return"]=overlay
    contract_renew=true
    contract_years=1
    contract_amount=str(model.Contracts.suggested(model,a))
    overlay="sign"
    modal()

func group_rest_action():
    finish(Prod.group_rest(model,exp_group))

func open_delegate(id):
    delegate_id=id
    delegate_return=overlay
    delegate_skill=model.person(id).role
    delegate_skill=[0,2,2,3][clampi(delegate_skill,0,3)]
    delegate_sessions=1
    overlay="delegate"
    render()

func delegate_set_skill(i):
    delegate_skill=i
    render()

func delegate_set_sessions(i):
    delegate_sessions=[1,3,7][i]
    render()

func delegate_start():
    var r=model.Delegation.start(model,delegate_id,delegate_skill,delegate_sessions)
    if r.ok:overlay=delegate_return
    finish(r)

func delegate_stop():
    var r=model.Delegation.stop(model,delegate_id)
    if r.ok:overlay=delegate_return
    finish(r)

func delegate_back():
    overlay=delegate_return
    render()

func delegate_view():
    var a=model.person(delegate_id)
    section("委託訓練",model.label(a)+" · 每次 $6,000")
    btn(ui,"‹ 返回",1330,113,238,49,delegate_back,Q,TEXT,19)
    var p=box(ui,260,190,1080,575,P,22,LINE)
    txt(p,"訓練方向",35,20,1010,47,25,GOLD,true)
    select_field(p,Model.SKILLS,delegate_skill,35,78,490,56,delegate_set_skill)
    txt(p,"訓練次數",555,20,490,47,25,GOLD,true)
    select_field(p,["1 次","3 次","7 次"],[1,3,7].find(delegate_sessions),555,78,490,56,delegate_set_sessions)
    txt(p,"每日自動安排一次訓練。疲勞達 65 時先安排休息，檔期衝突或資金不足時等待。",35,158,1010,88,21,MUTED,false,LEFT,true)
    var active=S.delegations.get(delegate_id,{})
    if not active.is_empty():
        txt(p,"目前委託 · "+Model.SKILLS[int(active.skill)]+" · 尚餘 %d 次"%int(active.remaining),35,250,1010,60,23,MINT,true)
        btn(p,"停止後續委託",35,365,1010,66,delegate_stop,Q,ROSE,23)
    else:
        txt(p,"預算上限 "+cash(delegate_sessions*6000)+" · 30 天內有效",35,250,1010,60,22,MINT,true)
        btn(p,"開始委託",35,365,1010,66,delegate_start,GOLD,INK,23)
    txt(p,"停止委託會保留已開始的訓練。",35,459,1010,51,19,MUTED)

func open_music_library():
    if overlay!="replay":library_return=overlay
    var id=focus_id if not model.person(focus_id).is_empty() else sel
    var row={"person":id,"role":0,"title":"音樂試聽","day":S.day,"score":0,"pay":0}
    open_replay(row,true,true)
    replay_return=library_return

func open_replay(r,automatic=false,library=false):
    replay_return=overlay if automatic else "archive"
    replay_library=library
    replay_auto=automatic and not library
    replay_row=r.duplicate()
    replay_elapsed=0
    replay_scene=0
    replay_dragging=false
    replay_playing=true
    replay_muted=not S.sound
    var role=clampi(int(r.role),0,3)
    replay_duration=24.0 if role==0 else 16.0
    replay_track=library_track if library else (int(r.get("tracks",MusicCatalog.tracks_for(r.title))[0]) if role==0 else 0)
    replay_audio.stop()
    replay_audio.stream_paused=false
    replay_audio.stream=MusicCatalog.stream(replay_track) if role==0 else REPLAY_CUES[role][posmod(hash(str(r.title)),2)]
    replay_audio.volume_db=-80 if replay_muted else -10
    replay_audio.play()
    overlay="replay"
    render()

func close_replay():
    if replay_return=="music_library":
        open_music_library()
        return
    replay_playing=false
    replay_audio.stop()
    replay_audio.stream_paused=false
    replay_audio.stream=null
    overlay=replay_return
    render()

func skip_replays():
    model.preview_queue.clear()
    close_replay()

func replay_track_set(i):
    replay_track=clampi(i,0,MusicCatalog.NAMES.size()-1)
    if replay_library:
        library_track=replay_track
        linked_work_index=0
    replay_audio.stop()
    replay_audio.stream_paused=false
    replay_audio.stream=MusicCatalog.stream(replay_track)
    replay_elapsed=0
    replay_scene=0
    replay_playing=true
    replay_audio.play()
    render()

func linked_work_select(i):
    linked_work_index=i
    render()

func linked_music_work(r):
    open_replay(r)
    replay_return="music_library"

func replay_toggle():
    if replay_playing:
        replay_playing=false
        replay_audio.stream_paused=true
    else:
        if replay_elapsed>=replay_duration:
            replay_elapsed=0
            replay_scene=0
        replay_playing=true
        if replay_audio.playing:
            replay_audio.stream_paused=false
            replay_audio.seek(replay_elapsed)
        else:
            replay_audio.stream_paused=false
            replay_audio.play(replay_elapsed)
    render()

func replay_seek(value):
    var old_scene=replay_scene
    replay_elapsed=clampf(value,0,replay_duration)
    replay_scene=mini(3,int(replay_elapsed/(replay_duration/4)))
    if replay_elapsed>=replay_duration:
        replay_playing=false
        replay_audio.stop()
    elif replay_playing:
        if replay_audio.playing:replay_audio.seek(replay_elapsed)
        else:
            replay_audio.stream_paused=false
            replay_audio.play(replay_elapsed)
    elif replay_audio.playing:replay_audio.seek(replay_elapsed)
    if is_instance_valid(replay_slider):replay_slider.set_value_no_signal(replay_elapsed)
    if (old_scene!=replay_scene or replay_elapsed>=replay_duration) and not replay_dragging:
        render()
    elif is_instance_valid(replay_clock):
        replay_clock.text="00:%02d / 00:%02d"%[int(replay_elapsed),int(replay_duration)]

func replay_sound_toggle():
    replay_muted=not replay_muted
    replay_audio.volume_db=-80 if replay_muted else -10
    render()

func replay_view():
    if replay_row.is_empty():return
    var role=clampi(int(replay_row.role),0,3)
    var a=model.person(str(replay_row.person))
    section("音樂試聽" if replay_library else "作品放映",Model.ROLES[role]+"  ·  第 %d 天"%int(replay_row.day))
    btn(ui,"‹ 返回",1320,113,248,49,close_replay,Q,TEXT,19)
    if replay_auto:btn(ui,"略過後續放映",1080,113,220,49,skip_replays,Q,MINT,18)
    var stage=box(ui,28,179,1015,605,P,20,LINE)
    stage.clip_contents=true
    var bg=venue_image(stage,str(replay_row.get("scene",""))=="fan",8,8,999,589) if role==0 else image_at(stage,VENUE_ART[role],8,8,999,589)
    bg.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
    bg.pivot_offset=Vector2(499,294)
    bg.scale=Vector2.ONE*1.04
    var motion=bg.create_tween()
    motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    motion.tween_property(bg,"scale",Vector2.ONE*(1.12 if replay_scene%2==0 else 1.04),replay_duration/4)
    var fx=FX.new()
    fx.kind=role
    put(stage,fx,8,8,999,589)
    if not a.is_empty():
        var d=doll(stage,a,350+((replay_scene%3)-1)*58,174,260,["pop","film","film","host"][role],Callable(),"",14.0)
        d.accent=GOLD
        d.flip=1 if replay_scene%2==0 else -1
    var shade=box(stage,8,485,999,112,Color("20162fe8"),0)
    txt(shade,MusicCatalog.NAMES[replay_track] if replay_library else str(replay_row.title),25,8,945,44,28,GOLD,true,CENTER)
    txt(shade,REPLAY_SCENES[role][replay_scene]+"  ·  "+(model.label(a) if not a.is_empty() else ""),25,54,945,39,20,TEXT,false,CENTER)
    chip(stage,"●  動畫預覽",25,25,180,TEXT,Color("8a2850ed"),19,40)
    var panel=box(ui,1063,179,510,605,P,20,LINE)
    txt(panel,MusicCatalog.NAMES[replay_track] if replay_library else str(replay_row.title),25,20,460,58,27,GOLD,true)
    txt(panel,"動畫預覽 · %d 秒器樂"%int(replay_duration),25,78,460,40,20,MUTED)
    replay_clock=txt(panel,"00:%02d / 00:%02d"%[int(replay_elapsed),int(replay_duration)],25,126,460,38,20,MINT,true,RIGHT)
    var slider=HSlider.new()
    slider.min_value=0
    slider.max_value=replay_duration
    slider.step=0.1
    slider.value=replay_elapsed
    replay_slider=put(panel,slider,30,170,450,40)
    slider.value_changed.connect(replay_seek)
    slider.drag_started.connect(func():replay_dragging=true)
    slider.drag_ended.connect(func(_changed):replay_dragging=false;render())
    btn(panel,"暫停" if replay_playing else "播放",25,222,218,52,replay_toggle,GOLD,INK,21)
    btn(panel,"配樂關閉" if replay_muted else "配樂開啟",255,222,230,52,replay_sound_toggle,Q,MINT,20)
    var y=292
    if role==0:
        txt(panel,"原創音樂試聽 · %d 首"%MusicCatalog.NAMES.size() if replay_library else "關聯音軌 · "+MusicCatalog.NAMES[replay_track],25,286,460,34,19,MINT,true)
        var labels=[]
        var ids=range(MusicCatalog.NAMES.size()) if replay_library else replay_row.get("tracks",MusicCatalog.tracks_for(replay_row.title))
        for i in ids:labels.append(MusicCatalog.label(i))
        select_field(panel,labels,ids.find(replay_track),25,323,460,48,func(i):replay_track_set(int(ids[i])))
        y=382
    if replay_library:
        var links=S.archive.filter(func(r):return int(r.role)==0 and not r.get("external",false) and r.get("tracks",[]).has(replay_track))
        txt(panel,"關聯作品 · %d 件"%links.size(),25,386,460,39,20,TEXT,true)
        if links.is_empty():
            txt(panel,"尚無使用此音軌的自製作品",25,429,460,55,18,MUTED)
        else:
            linked_work_index=clampi(linked_work_index,0,links.size()-1)
            select_field(panel,links.map(func(r):return str(r.title)+" · 第 "+str(r.day)+" 天"),linked_work_index,25,425,460,45,linked_work_select)
            btn(panel,"觀看關聯作品 ▶",25,476,460,48,linked_music_work.bind(links[linked_work_index]),Q,GOLD,19)
        txt(panel,"原創器樂試聽 · 選曲即播放",25,537,460,42,19,GOLD,true)
    else:
        txt(panel,"跳至片段",25,y,460,35,20,TEXT,true)
        for i in 4:
            btn(panel,REPLAY_SCENES[role][i],25+(i%2)*230,y+40+int(i/2)*48,220,43,replay_seek.bind(float(i)*replay_duration/4),GOLD if replay_scene==i else Q,INK if replay_scene==i else TEXT,18)
        txt(panel,"評分 %d  /  酬勞 %s"%[int(replay_row.score),cash(int(replay_row.pay))],25,537,460,42,19,GOLD,true)
    if replay_row.has("merch"):
        txt(panel,"周邊收入 "+cash(replay_row.merch.revenue)+" · 淨利 "+cash(replay_row.merch.net),25,568,460,28,16,MINT)


const Week=preload("res://scripts/week.gd")
const Rec=preload("res://scripts/recommendations.gd")
var week_page=0
var week_id=""
var week_day=0
var week_role=0
var week_bulk=false

func open_week():
    week_page=0
    show_week()

func show_week():
    overlay="week"
    render()

func week_turn(d):
    week_page+=d
    render()

func week_dialog():
    var p=desk_modal(1510,806)
    var people=model.own()
    var pages=maxi(1,ceili(people.size()/7.0))
    week_page=clampi(week_page,0,pages-1)
    txt(p,"七日行事曆",32,17,270,55,31,GOLD,true)
    txt(p,S.founder.company+"  ·  第 %d 年  /  今天是第 %d 天"%[S.seasons.year,S.day],321,22,630,48,20,MUTED)
    if pages>1:
        btn(p,"‹",1034,23,57,45,week_turn.bind(-1) if week_page>0 else Callable(),Q,TEXT)
        txt(p,"%d / %d"%[week_page+1,pages],1097,22,97,45,18,TEXT,true,CENTER)
        btn(p,"›",1199,23,57,45,week_turn.bind(1) if week_page+1<pages else Callable(),Q,TEXT)
    btn(p,"完成",1305,20,174,52,back,GOLD,INK)
    txt(p,"點空格預排，點已排項目修改。訓練每次 $6,000，當天才扣款。跨日通告會保留整段檔期。",33,77,1445,43,20,MUTED)
    txt(p,"藝人  /  今日疲勞",37,131,230,47,19,TEXT,true)
    var total=0
    for i in 7:
        var d=int(S.day)+1+i
        txt(p,"第 %d 天"%d,281+i*172,131,164,47,20,GOLD if i==0 else TEXT,true,CENTER)
        for code in S.week.days.get(str(d),{}).values():
            if code in range(8):total+=6000
    for j in mini(7,people.size()-week_page*7):
        var a=people[week_page*7+j]
        var y=184+j*70
        image_at(p,portrait(a),32,y+5,49,49)
        txt(p,model.label(a),93,y,176,33,19,TEXT,true)
        txt(p,"疲勞 %d"%a.fatigue+(" · 助理" if S.week.staff.has(a.id) else ""),93,y+31,179,29,16,ROSE if a.fatigue>=65 else MUTED)
        for i in 7:
            var d=int(S.day)+1+i
            var code=Week.slot(model,a.id,d)
            var locked=Week.fixed(model,a.id,d)
            var lo=(d-1)*3
            if Week.conflict(model,a.id,lo,lo+3,d):locked="跨日通告"
            if a.has("deal") and d>=a.deal.end and code==Week.CLEAR:locked="合約到期"
            var word=Week.title(model,code) if code!=Week.CLEAR else ("＋" if locked=="" else locked)
            var col=GOLD if code>=8 else (MINT if code==Week.REST else (VIOLET if code>=0 else MUTED))
            var edit=locked=="" or code!=Week.CLEAR
            var b=btn(p,word,281+i*172,y,164,60,open_slot.bind(a.id,d) if edit else Callable(),Q if code==Week.CLEAR else Color("3e3458"),col,17 if word.length()>7 else 19)
            b.tooltip_text=model.label(a)+" · "+word
    box(p,31,678,1445,2,LINE,0)
    txt(p,"預計訓練費  "+cash(total),35,696,403,48,23,GOLD,true)
    var note="預排優先於委託和助理。保留空檔可暫停一天自動安排。"
    if not S.week.missed.is_empty():note=S.week.missed[0]+"  ·  詳見公司日誌"
    txt(p,note,34,745,1152,40,18,MUTED if S.week.missed.is_empty() else ROSE)
    btn(p,"公司日誌",1251,713,227,58,navigate.bind("logs"),Q,MINT,19)

func open_slot(id,d):
    week_id=id
    week_day=d
    var old=Week.slot(model,id,d)
    week_role=Week.role(old) if old>=8 else int(model.person(id).role)
    week_bulk=false
    overlay="slot"
    render()

func slot_role(i):
    week_role=i
    render()

func toggle_fill():
    week_bulk=not week_bulk
    render()

func save_slot(code):
    var r=Week.set_slot(model,week_id,week_day,code)
    if not r.ok:toast(r.msg);return
    var count=1
    if week_bulk and code!=Week.CLEAR:
        for d in range(week_day+1,int(S.day)+8):
            if Week.slot(model,week_id,d)==Week.CLEAR and Week.set_slot(model,week_id,d,code).ok:count+=1
    save_now()
    show_week()
    toast("已更新 %d 格"%count)

func slot_dialog():
    var p=desk_modal(1160,708)
    var a=model.person(week_id)
    var old=Week.slot(model,week_id,week_day)
    txt(p,"第 %d 天    /    "%week_day+model.label(a),32,20,652,54,30,GOLD,true)
    btn(p,"填滿後續空檔  "+("開" if week_bulk else "關"),703,24,264,49,toggle_fill,GOLD if week_bulk else Q,INK if week_bulk else TEXT,19)
    btn(p,"返回",980,24,148,49,show_week,Q,TEXT)
    txt(p,"個人訓練  ·  每次 $6,000",34,90,626,41,21,TEXT,true)
    for i in 8:
        var ok=a.stats[i]<model.Talent.cap(a,i)
        btn(p,Model.SKILLS[i]+"   "+str(a.stats[i])+("  已滿" if not ok else ""),32+(i%4)*276,140+(i/4)*64,266,55,save_slot.bind(i) if ok else Callable(),GOLD if old==i else Q,INK if old==i else MINT,19)
    txt(p,"通告",34,292,138,47,22,TEXT,true)
    for i in 4:
        btn(p,Model.ROLES[i],192+i*235,290,227,48,slot_role.bind(i),GOLD if week_role==i else Q,INK if week_role==i else MUTED,19)
    for t in 7:
        var code=Week.job(week_role,t)
        var why=Week.blocked(model,week_id,week_day,code)
        var caption=Week.title(model,code)+" · %d天"%Week.length(code)
        var b=btn(p,caption,32+(t%4)*276,360+(t/4)*65,266,56,save_slot.bind(code) if why=="" else Callable(),GOLD if code==old else Q,INK if code==old else TEXT,18)
        b.tooltip_text=why if why!="" else "當日自動挑選同類未完成作品"
    txt(p,"通告在當天早上簽約，挑選同類未完成作品。疲勞、資金或條件不符時略過並記入日誌。",35,503,1090,65,18,MUTED,false,LEFT,true)
    for i in 3:
        var code=[Week.REST,Week.HOLD,Week.CLEAR][i]
        btn(p,["安排休息","保留空檔","清除此格"][i],32+i*370,607,356,64,save_slot.bind(code),GOLD if code==old else Q,INK if code==old else [MINT,TEXT,ROSE][i],21)

func open_fast():
    overlay="fast"
    render()

func fast_dialog():
    var p=desk_modal(926,430)
    txt(p,"推進到下一個重要事件",35,24,707,57,30,GOLD,true)
    btn(p,"返回",743,27,148,50,back,Q,TEXT)
    txt(p,"每個時段都會照常結算。遇到隨機事件、作品或通告完成、典禮通知、預排失敗及四年結算等狀況會停下，等你決定。",36,106,852,106,22,TEXT,false,LEFT,true)
    txt(p,"選擇最遠日期  ·  不會代選事件或自動續跑",35,233,852,46,19,MUTED)
    for i in 3:
        var days=[3,7,30][i]
        btn(p,"最多 %d 天  ›"%days,35+i*289,306,276,77,fast_run.bind(days),GOLD if i==1 else Q,INK if i==1 else MINT,22)

func fast_run(days):
    overlay=""
    var r=Week.run_until(model,days)
    save_now()
    render()
    toast(r.msg)

func pin_catalog():
    var all=[]
    for group in NAV_GROUPS:all.append_array(group[3])
    return all

var pin_slot=0
var pin_draft=[]
func open_pins():
    pin_slot=0
    pin_draft=S.week.shortcuts.duplicate()
    overlay="pins"
    render()

func pin_pick(i):
    pin_slot=i
    render()

func pin_set(i):
    var before=pin_draft.find(i)
    if before>=0:pin_draft[before]=pin_draft[pin_slot]
    pin_draft[pin_slot]=i
    pin_slot=(pin_slot+1)%4
    render()

func pin_default():
    pin_draft=Week.DEFAULTS.duplicate()
    render()

func pin_save():
    S.week.shortcuts=pin_draft.duplicate()
    save_now()
    back()

func pins_dialog():
    var p=desk_modal(1316,756)
    var all=pin_catalog()
    txt(p,"自訂常用功能",30,17,436,55,29,GOLD,true)
    txt(p,"先選位置，再選功能。重複選取會交換位置。",470,20,802,46,19,MUTED)
    for i in 4:
        var x=29+i*317
        var pick=i==pin_slot
        btn(p,str(i+1)+"   "+all[pin_draft[i]][0],x,89,304,59,pin_pick.bind(i),GOLD if pick else Q,INK if pick else TEXT,21)
        txt(p,NAV_GROUPS[i][0],x+8,169,294,45,20,NAV_GROUPS[i][2],true)
        for j in 6:
            var k=i*6+j
            btn(p,all[k][0],x,221+j*69,304,57,pin_set.bind(k),Q,GOLD if k in pin_draft else TEXT,19)
    btn(p,"恢復預設",29,665,305,58,pin_default,Q,VIOLET)
    btn(p,"取消",665,665,304,58,back,Q,TEXT)
    btn(p,"儲存",980,665,304,58,pin_save,GOLD,INK)

var staff_id=""
var staff_rule={}
var rec_mode=0
var rec_role=-1
var rec_page=0

func open_staff(id=""):
    if id=="":id=sel if model.person(sel).get("kind") == 3 else model.own()[0].id
    staff_id=id
    staff_rule=S.week.staff.get(id,{"role":int(model.person(id).role),"mode":0,"limit":3}).duplicate()
    overlay="agent"
    render()

func staff_pick(i):
    open_staff(model.own()[i].id)

func staff_edit(key,value):
    if key=="role":staff_rule["tier"]=-1
    staff_rule[key]=value
    render()

func staff_save(enabled):
    if enabled:S.week.staff[staff_id]=staff_rule.duplicate()
    else:S.week.staff.erase(staff_id)
    save_now()
    back()
    toast("已儲存，從明早開始安排" if enabled else "已停用助理，保留已簽通告")

func staff_tier(i):
    staff_edit("tier",i-1)

func agent_dialog():
    var p=desk_modal(1070,705)
    var a=model.person(staff_id)
    var active=S.week.staff.has(staff_id)
    var ids=model.own().map(func(person):return person.id)
    var names=model.own().map(func(person):return model.label(person)+("  ·  已啟用" if S.week.staff.has(person.id) else ""))
    txt(p,"專屬助理",31,21,336,57,31,GOLD,true)
    txt(p,"%d 人已啟用"%S.week.staff.size(),340,23,457,49,19,MINT)
    btn(p,"返回",881,27,156,49,back,Q,TEXT)
    image_at(p,portrait(a),33,103,105,105)
    select_field(p,names,ids.find(staff_id),158,101,500,51,staff_pick)
    txt(p,Model.ROLES[a.role]+"   ·   疲勞 %d"%a.fatigue+"   ·   "+Schedule.activity(model,a.id).label,161,161,839,44,20,MUTED)
    for i in 3:
        var choices=[Model.ROLES,Rec.MODES,Week.LIMITS][i]
        var key=["role","mode","limit"][i]
        var y=241+i*81
        txt(p,["只接此類","優先目標","單次最長"][i],34,y,138,56,20,TEXT,true)
        var w=855/choices.size()
        for j in choices.size():
            var value=choices[j] if i==2 else j
            var on=staff_rule[key]==value
            btn(p,str(choices[j])+(" 天" if i==2 else ""),181+j*w,y,w-9,56,staff_edit.bind(key,value),GOLD if on else Q,INK if on else TEXT,19)
    var tier=int(staff_rule.get("tier",-1))
    var names_by_tier=["不限通告類型"]
    for t in 7:names_by_tier.append(Jobs.NAMES[staff_rule.role][t]+"  ·  %d 天"%Jobs.DAYS[staff_rule.role][t])
    select_field(p,names_by_tier,tier+1,680,101,351,51,staff_tier)
    var conflict=tier>=0 and Jobs.DAYS[staff_rule.role][tier]>staff_rule.limit
    var trainee=S.meta.trainees.has(a.id)
    var message="每日早上自動簽下符合設定的個人通告，疲勞達 65 則休息。優先保留週計畫、委託訓練與製作企劃。沒有合適通告就留空。"
    if conflict:message="指定的通告超過單次最長天數，請調整檔期上限或通告類型。"
    if trainee:message="練習生出道後才可以請助理接案，目前可以安排訓練。"
    txt(p,message,35,491,1003,94,20,MUTED,false,LEFT,true)
    btn(p,"停用助理" if active else "尚未啟用",31,605,315,65,staff_save.bind(false) if active else Callable(),Q,ROSE)
    btn(p,"儲存設定" if active else "啟用自動接案",360,605,674,65,staff_save.bind(true) if not trainee and not conflict else Callable(),GOLD,INK,22)

func open_suggest():
    rec_page=0
    rec_role=-1
    rec_mode=0
    overlay="suggest"
    render()

func rec_change(k,i):
    if k==0:rec_mode=i
    elif k==1:rec_role=i-1
    rec_page=rec_page+i if k==2 else 0
    render()

func rec_pick(row):
    career_id=row.role
    detail_tier=row.tier
    job_options=unused_jobs(career_id,detail_tier,Archive.for_person(model,sel))
    if not row.index in job_options:toast("企劃已變更");return
    project_index=job_options.find(row.index)
    overlay="job_detail"
    render()

func suggest_dialog():
    var p=desk_modal(1320,746)
    var a=model.person(sel)
    var rows=Rec.ranked(model,a,rec_mode,rec_role)
    var pages=maxi(1,ceili(rows.size()/5.0))
    rec_page=clampi(rec_page,0,pages-1)
    txt(p,"工作推薦  /  "+model.label(a),32,19,860,57,30,GOLD,true)
    btn(p,"返回",1130,23,155,48,back,Q,TEXT)
    for i in 3:
        btn(p,Rec.MODES[i],34+i*222,90,210,56,rec_change.bind(0,i),GOLD if rec_mode==i else Q,INK if rec_mode==i else TEXT,20)
    select_field(p,["全部職涯"]+Model.ROLES,rec_role+1,715,91,273,55,rec_change.bind(1))
    btn(p,"‹",1020,92,64,51,rec_change.bind(2,-1) if rec_page>0 else Callable(),Q,GOLD)
    txt(p,"%d / %d"%[rec_page+1,pages],1089,92,128,51,20,TEXT,true,CENTER)
    btn(p,"›",1220,92,65,51,rec_change.bind(2,1) if rec_page+1<pages else Callable(),Q,GOLD)
    var hints=["依整份合約的預估簽約金與分潤排序，實際收益視表現而定，未含周邊。","依單次完工可獲得的各項能力經驗總和排序，扣除已達天賦上限的部分。","依預估評分、可參選獎項數和距離截稿日排序。列出最近一項，不保證入圍。"]
    txt(p,hints[rec_mode],35,156,1243,46,18,MUTED)
    if rows.is_empty():
        var why=model.reason(a,"job")
        txt(p,why if why!="" else "目前沒有符合條件的通告，試試切換職涯或目標",40,330,1240,64,24,GOLD,true,CENTER)
    for i in mini(5,rows.size()-rec_page*5):
        var row=rows[rec_page*5+i]
        var line=box(p,33,213+i*92,1251,84,Q,13)
        txt(line,row.name,15,5,510,40,20,TEXT,true)
        txt(line,Model.ROLES[row.role]+"  ·  "+Jobs.NAMES[row.role][row.tier]+"  ·  %d 天"%row.days,15,43,506,33,17,MUTED)
        txt(line,"約 "+cash(row.money),540,5,264,38,19,GOLD,true)
        txt(line,"經驗共 +%d%%"%row.xp,540,42,254,33,17,MINT)
        txt(line,"預估 %d 分"%row.score,789,6,249,36,18,TEXT)
        txt(line,"無適用獎項" if row.award=="" else row.award,789,41,298,33,16,VIOLET)
        btn(line,"看合約  ›",1084,15,153,54,rec_pick.bind(row),P,MINT,19)
    txt(p,"每種通告推薦一件可簽作品。開啟合約後可更換作品，確認簽約才會占用檔期。",34,679,1250,42,18,MUTED)
