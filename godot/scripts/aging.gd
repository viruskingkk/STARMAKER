extends RefCounted

# The simulation uses 360-day years, matching contracts.
const YEAR=360
const MAX_AGE=90

static func stage(age):
    if age<16:return 0
    if age<18:return 1
    if age<23:return 2
    if age<30:return 3
    return 4

static func label(age):
    return ["少年培訓","青春培訓","青年出道","成熟明星","資深藝人"][stage(age)]

static func first_birthday(id,day):
    return int(day)+1+absi(str(id).hash()%YEAR)

static func tick(g):
    for a in g.s.people.values():
        if int(a.next_birthday)>int(g.s.day):continue
        var before=stage(int(a.age))
        var years=1+int((int(g.s.day)-int(a.next_birthday))/YEAR)
        a.age=mini(MAX_AGE,int(a.age)+years)
        a.next_birthday=int(a.next_birthday)+years*YEAR
        if a.kind==3 and stage(int(a.age))!=before:
            g.logit("造型成長",g.label(a)+" · "+label(a.age),0)
