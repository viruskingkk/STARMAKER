extends RefCounted
# Existing tests exercise later game systems with a fully researched roster.
static func researched(g,high_reputation=false):
    for a in g.s.people.values():
        if a.kind!=3:g.s.scouting.known[a.id]=4
    if high_reputation:g.s.rep=100
    return g
