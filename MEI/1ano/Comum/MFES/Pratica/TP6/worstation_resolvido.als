sig Workstation {
	workers : set Worker,
	succ : set Workstation
}
one sig begin, end in Workstation {}

sig Worker {}
sig Human, Robot extends Worker {}

abstract sig Product {
	parts : set Product
}
sig Material extends Product {}
sig Component extends Product {
	workstation : set Workstation
}
sig Dangerous in Product {}

// Workers are either human or robots
// (Human e Robot já são disjuntos por causa do extends)
pred inv1 {
	Worker = Human + Robot
}

// Every workstation has workers and every worker works in one workstation
pred inv2 {
	all w : Workstation | some w.workers
	all w : Worker | one workers.w
}

// Every component is assembled in one workstation
pred inv3 {
	all c : Component | one c.workstation
}

// Components must have parts and materials have no parts
pred inv4 {
	all c : Component | some c.parts
	no Material.parts
}

// Humans and robots cannot work together
pred inv5 {
	all w : Workstation | no w.workers & Human or no w.workers & Robot
}

// Components cannot be their own parts
// (com ^ apanha também as partes das partes)
pred inv6 {
	all c : Component | c not in c.^parts
}

// Components built of dangerous parts are also dangerous
pred inv7 {
	all c : Component | some c.parts & Dangerous implies c in Dangerous
	// ou: Component & parts.Dangerous in Dangerous
}

// Dangerous components cannot be assembled by humans
pred inv8 {
	all c : Component & Dangerous | no c.workstation.workers & Human
}

// The workstations form a single line between begin and end
pred inv9 {
	no end.succ
	all w : Workstation - end | one w.succ
	Workstation in begin.*succ
}

// The parts of a component must be assembled before it in the production line
pred inv10 {
	all c : Component, p : c.parts & Component | c.workstation in p.workstation.^succ
}

run Todas {
	inv1 and inv2 and inv3 and inv4 and inv5 and inv6 and inv7 and inv8 and inv9 and inv10
	some Component.parts & Component
	some Dangerous
} for 4 expect 1

// Confirma que inv9 dá mesmo uma linha
check Linha {
	inv9 implies {
		no w : Workstation | w in w.^succ
		no succ.begin
		all w : Workstation | lone succ.w
	}
} for 6 expect 0

check Alternativas {
	inv7 iff Component & parts.Dangerous in Dangerous
} for 4 expect 0
