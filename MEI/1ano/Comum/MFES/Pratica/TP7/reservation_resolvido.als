sig Resource {}

sig User {
	var reservations : set Resource
}

var sig Available in Resource {}

// Make a reservation
pred reserve [u : User, r : Resource] {
	r in Available
	Available' = Available - r
	reservations' = reservations + u->r
}

// Cancel a reservation
pred cancel [u : User, r : Resource] {
	r in u.reservations
	Available' = Available + r
	reservations' = reservations - u->r
}

// Use a reserved resource
// (deixa de estar reservado, mas só volta a ficar livre com o cleanup)
pred use [u : User, r : Resource] {
	r in u.reservations
	Available' = Available
	reservations' = reservations - u->r
}

// Make all used resources available again
// (usados = nem disponíveis, nem reservados)
pred cleanup {
	some Resource - Available - User.reservations
	Available' = Resource - User.reservations
	reservations' = reservations
}

pred stutter {
	Available' = Available
	reservations' = reservations
}

fact {
	Available = Resource
	no reservations
	always {
		stutter
		or
		cleanup
		or
		(some u : User, r : Resource | reserve[u,r] or cancel[u,r] or use[u,r])
	}
}

// Validation

// A user reserves a resource, uses it, and then a cleanup occurs
run Scenario1 {
	some u : User, r : Resource {
		reserve[u,r]; use[u,r]; cleanup
	}
} expect 1

// A user reserves a resource, cancels the reservation, and reserves again
run Scenario2 {
	some u : User, r : Resource {
		reserve[u,r]; cancel[u,r]; reserve[u,r]
	}
} expect 1

// A user reserves two resources, cancels one, uses the other,
// and finally a cleanup occurs
run Scenario3 {
	some u : User, disj r, s : Resource {
		reserve[u,r]; reserve[u,s]; cancel[u,r]; use[u,s]; cleanup
	}
} expect 1

// Two users try to reserve the same resource
run Scenario4 {
	some disj u, v : User, r : Resource {
		reserve[u,r]; reserve[v,r]
	}
} expect 0

// Eventually a cleanup is performed twice in a row
run Scenario5 {
	eventually (cleanup; cleanup)
} expect 0

// Verification

// Reserved resources aren't available
check OP1 {
	always no User.reservations & Available
} expect 0

// The system starts in a cleaned state
// (sem always: fala só do estado inicial)
check OP2 {
	Available = Resource and no reservations
} expect 0

// After a cleanup all unreserved resources are available
check OP3 {
	always (cleanup implies after (Resource - User.reservations in Available))
} expect 0

// A cleanup cannot affect existing reservations
check OP4 {
	always (cleanup implies reservations' = reservations)
} expect 0

// Cancel undoes reserve
check OP5 {
	all u : User, r : Resource | always {
		(reserve[u,r]; cancel[u,r]) implies
			(reservations'' = reservations and Available'' = Available)
	}
} expect 0

// Used resources were reserved before
check OP6 {
	all u : User, r : Resource | always (use[u,r] implies once reserve[u,r])
} expect 0

// Used resources can only be reserved again after a cleanup
check OP7 {
	all u : User, r : Resource | always {
		use[u,r] implies after (cleanup releases (no v : User | reserve[v,r]))
	}
} expect 0

// If a cleanup occurs some resource was used before
check OP8 {
	always (cleanup implies once (some u : User, r : Resource | use[u,r]))
} expect 0

// Used resources were not canceled since being reserved
check OP9 {
	all u : User, r : Resource | always {
		use[u,r] implies ((not cancel[u,r]) since reserve[u,r])
	}
} expect 0

// Reserved resources can be used while not used or canceled
// (poder ser usado = a guarda do use é verdadeira)
check OP10 {
	all u : User, r : Resource | always {
		reserve[u,r] implies
			after ((use[u,r] or cancel[u,r]) releases r in u.reservations)
	}
} expect 0

// The first event to occur will be a reservation
check OP11 {
	(some u : User, r : Resource | reserve[u,r]) releases
		(not cleanup and no u : User, r : Resource | use[u,r] or cancel[u,r])
} expect 0

// If cleanups and cancels never occur the available resources keep diminishing
check OP12 {
	(always (not cleanup and no u : User, r : Resource | cancel[u,r]))
		implies always Available' in Available
} expect 0
