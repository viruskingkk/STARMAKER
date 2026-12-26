extends SceneTree
const W=preload("res://scripts/week.gd")
const R=preload("res://scripts/recommendations.gd")
class Game extends "res://scripts/studio.gd":
    var event=false
    func roll(bound):
        if bound==100:return 0 if event else 99
        return super.roll(bound)
var checks=0
var errors=0
func check(ok,label):
    checks+=1
    if not ok:
        push_error("FAIL "+label)
        errors+=1

func _initialize():
    var g=Game.new()
    var id="S01"
    var cost=g.s.funds
    check(W.set_slot(g,id,2,0).ok and W.set_slot(g,id,8,-1).ok,"plan full range")
    check(not W.set_slot(g,id,9,0).ok and not W.set_slot(g,id,1,0).ok,"dates bounded")
    check(not g.book(id,1,0).ok and g.s.funds==cost,"future plan prevents double booking")
    check(W.set_slot(g,id,3,W.job(1,0)).ok and not W.set_slot(g,id,4,0).ok,"multi day reservation")
    check(W.set_slot(g,id,3,W.CLEAR).ok and W.set_slot(g,id,4,0).ok,"remove reservation")
    var b=Game.new()
    check(b.restore_data(JSON.stringify(g.s)) and W.slot(b,id,8)==-1,"round trip")
    var old=g.s.duplicate(true)
    old.erase("week")
    check(b.restore_data(JSON.stringify(old)) and b.s.week.days.is_empty(),"v0.8.22 compatible")
    var bad=g.s.duplicate(true)
    bad.week.days["2"][id]=99
    check(not b.restore_data(JSON.stringify(bad)),"invalid slot")
    bad=g.s.duplicate(true)
    bad.week.shortcuts=[1,1,2,3]
    check(not b.restore_data(JSON.stringify(bad)),"invalid pins")
    g.next_full_day()
    check(g.Schedule.activity(g,id).type=="training" and g.s.funds==cost-6000,"training charged once")
    g.next_full_day()
    var yesterday=W.repeatable(g)
    check(yesterday==[{"id":id,"skill":0}],"yesterday snapshot")
    check(W.repeat_today(g,yesterday,[]).ok and g.s.funds==cost-12000,"repeat training")
    check(not W.repeat_today(g,yesterday,[]).ok,"repeat guard")
    g.reset()
    var seed=g.s.seed
    var snapshot=JSON.stringify(g.person(id))
    for mode in 3:
        var rows=R.ranked(g,g.person(id),mode)
        check(not rows.is_empty(),"ranked")
        for i in rows.size():
            if i>0:check(rows[i].value<=rows[i-1].value,"ranking order")
            if mode==2:check(rows[i].award!="","award eligibility")
    check(g.s.seed==seed and JSON.stringify(g.person(id))==snapshot,"recommendations pure")
    g.s.week.staff[id]={"role":0,"mode":1,"limit":1}
    check(W.set_slot(g,id,2,W.HOLD).ok,"hold")
    g.next_full_day()
    check(not g.Schedule.occupied(g,id),"hold overrides assistant")
    g.next_full_day()
    check(g.s.clock.active.size()==1 and g.s.clock.active[0].role==0 and g.s.clock.active[0].tier==0,"staff only allowed jobs")
    check(b.restore_data(JSON.stringify(g.s)) and b.s.week.staff[id].limit==1,"staff persists")
    g.s.week.staff.erase(id)
    var ix=g.s.clock.active[0].project
    g.next_full_day()
    yesterday=W.repeatable(g)
    check(yesterday.size()==1 and W.repeat_today(g,yesterday,[]).ok,"repeat day job")
    check(g.s.clock.active.size()==1 and g.s.clock.active[0].project!=ix,"rotated title")
    g.reset()
    g.s.week.staff[id]={"role":1,"mode":0,"limit":1}
    g.next_full_day()
    check(not g.Schedule.occupied(g,id),"assistant cap")
    g.person(id).fatigue=99
    g.next_full_day()
    check(g.Schedule.activity(g,id).type=="rest","assistant rests")
    g.reset()
    g.s.week.staff[id]={"role":0,"mode":0,"limit":7,"tier":1}
    g.next_full_day()
    check(g.s.clock.active.size()==1 and g.s.clock.active[0].tier==1,"only album commission")
    g.reset()
    g.s.week.staff[id]={"role":0,"mode":0,"limit":7,"tier":1}
    W.set_slot(g,id,3,W.HOLD)
    g.next_full_day()
    check(not g.Schedule.occupied(g,id),"no assistant override of future plan")
    g.reset()
    check(g.Delegation.start(g,id,1,3).ok and W.set_slot(g,id,2,-1).ok,"delegate and calendar")
    g.next_full_day()
    check(g.Schedule.activity(g,id).type=="rest" and g.s.delegations[id].remaining==2,"manual priority")
    g.next_full_day()
    check(g.Schedule.activity(g,id).type=="training","delegate resumes")
    g.reset()
    W.set_slot(g,id,2,0)
    g.s.funds=1
    W.run_until(g,7)
    check(g.s.day==2 and g.s.week.missed.size()==1 and g.s.funds==1,"stop on missed plan")
    g.reset()
    W.run_until(g,3)
    check(g.s.day==4 and g.s.clock.tick==9,"bounded advance")
    g.event=true
    W.run_until(g,7)
    check(g.s.clock.tick==10 and not g.s.meta.pending.is_empty() and g.s.clock.advance_target==0,"event stops on first shift")
    W.run_until(g,7)
    check(g.s.clock.tick==10,"no event skip")
    g.reset()
    g.event=false
    check(g.book(id,1,0).ok,"film booked")
    W.run_until(g,7)
    check(g.s.day==3 and g.s.clock.history.size()==1,"job stops fast run")
    g.reset()
    check(W.set_slot(g,id,2,W.job(1,0)).ok,"movie prebook")
    g.next_full_day()
    check(g.s.clock.active.size()==1 and g.s.clock.active[0].end==9,"film runs two full days")
    check(not W.set_slot(g,id,3,1).ok and W.set_slot(g,id,4,1).ok,"actual job respected")
    check(b.restore_data(JSON.stringify(g.s)),"saved active schedule")
    print("WEEK ",checks," checks, ",errors," errors")
    quit(1 if errors else 0)
