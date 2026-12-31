// Exercício 3 da ficha-FOL (Train station), passado para Alloy
// Simplificação: em vez da relação type, os tipos são subconjuntos de Track

sig Track {
	succs : set Track,
	signals : set Signal
}
sig Entry, Exit, Junction in Track {}
sig Signal {}
sig Speed, Semaphore extends Signal {}

// Cada sinal pertence a exatamente uma linha
pred inv1 {
	all s : Signal | one signals.s
}

// The station has at least one entry and one exit
pred inv2 {
	some Entry
	some Exit
}

// Exit tracks are those without a successor
pred inv3 {
	all t : Track | t in Exit iff no t.succs
	// ou: Exit = Track - succs.Track
}

// Entry tracks are those without a predecessor
pred inv4 {
	all t : Track | t in Entry iff no succs.t
	// ou: Entry = Track - Track.succs
}

// Junctions are tracks with more than one predecessor
pred inv5 {
	all t : Track | t in Junction iff not lone succs.t
}

// Entry tracks must have a speed signal
pred inv6 {
	all t : Entry | some t.signals & Speed
}

run Todas {
	inv1 and inv2 and inv3 and inv4 and inv5 and inv6
	some Junction
} for 4 expect 1

check Alternativas {
	inv3 iff Exit = Track - succs.Track
	inv4 iff Entry = Track - Track.succs
} for 4 expect 0
