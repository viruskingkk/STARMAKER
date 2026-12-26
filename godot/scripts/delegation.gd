extends RefCounted
# Delegated sessions reserve the same schedule as manual training.
static func start(g,id,skill,sessions):
    var a=g.person(id)
    if a.is_empty() or a.kind!=3 or skill<0 or skill>=8 or sessions not in [1,3,7]:return g.fail("委託設定無效")
    if g.Schedule.occupied(g,id):return g.fail("藝人已有排程")
    if g.s.delegations.has(id):return g.fail("已有委託，請先取消")
    if a.stats[skill]>=g.Talent.cap(a,skill):return g.fail("已達能力上限")
    if g.s.funds<6000:return g.fail("資金不足")
    g.s.delegations[id]={"skill":skill,"remaining":sessions,"until":int(g.s.day)+30}
    run(g)
    return g.good("已建立委託訓練")
static func stop(g,id):
    if not g.s.delegations.has(id):return g.fail("沒有進行中的委託")
    g.s.delegations.erase(id)
    return g.good("已停止後續委託，當前排程保留")
static func run(g,skip={}):
    for id in g.s.delegations.keys():
        if skip.has(id):continue
        var d=g.s.delegations[id]
        var a=g.person(id)
        if a.is_empty() or a.kind!=3 or int(g.s.day)>=int(d.until) or int(d.remaining)<=0 or a.stats[int(d.skill)]>=g.Talent.cap(a,int(d.skill)):
            g.s.delegations.erase(id)
            continue
        if g.Schedule.occupied(g,id) or a.used==g.s.day:continue
        if a.fatigue>=65:
            g.rest(id)
        elif g.s.funds>=6000:
            var r=g.train(id,int(d.skill))
            if r.ok:d.remaining-=1
static func valid(d,g,x):
    if not d is Dictionary or d.size()>24:return false
    for id in d:
        var v=d[id]
        if not x.people.has(id) or x.people[id].kind!=3 or not v is Dictionary:return false
        if not g.bounded(v.get("skill"),0,7) or not g.bounded(v.get("remaining"),0,7) or not g.bounded(v.get("until"),1,10000000):return false
    return true
