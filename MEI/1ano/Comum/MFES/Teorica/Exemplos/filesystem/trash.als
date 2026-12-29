module trash[Item]
open concept

abstract sig trash extends concept {
	var Accessible : set Item,
	var Trashed : set Item
}

// Actions

pred create[t : trash, i : Item] {
	i not in t.Accessible + t.Trashed
	t.Accessible' = t.Accessible + i
	t.Trashed' = t.Trashed 
}

pred delete[t : trash, i : Item] {
	i in t.Accessible
	t.Accessible' = t.Accessible - i
	t.Trashed' = t.Trashed + i
}

pred restore[t : trash, i : Item] {
	i in t.Trashed
	t.Accessible' = t.Accessible + i
	t.Trashed' = t.Trashed - i
}

pred empty[t : trash] {
	some t.Trashed
	no t.Trashed'
	t.Accessible' = t.Accessible
}

pred stutter[t : trash] {
	t.Accessible' = t.Accessible
	t.Trashed' = t.Trashed
}

// Behavior

fact Behavior {
	all t : trash {
		no t.Accessible
		no t.Trashed
	}
	always {
		all t : trash & running {
			(some i : Item | t.create[i] or t.delete[i] or t.restore[i])
			or
			t.empty[]
		}
		all t : trash - running {
			t.stutter[]
		} 
	}
}

run {}

// Scenarios

run Scenario1 {
  	some t : trash, i : Item {
    	t.create[i]; t.delete[i]; t.restore[i]; t.delete[i]; t.empty[]
  	}
} for 3 but exactly 1 trash expect 1

run Scenario2 {
  	some t : trash, disj i,j : Item {
    	t.create[i]; t.delete[j]
  	}
} for 3 but exactly 1 trash expect 0

run Scenario3 {
  	some t : trash, i : Item {
  		t.create[i]; t.delete[i]; t.empty
	}
} for 1 Item, exactly 1 trash expect 1

// Operational principles

check invariant {
	// No item can simultaneously be accessible and trashed
	all t : trash {
		always no t.Accessible & t.Trashed
	}
}

check restore_after_delete {
	// A restore is only possible after a delete
	all t : trash, x : Item | always (t.restore[x] implies once t.delete[x])
}

check accessible_after_delete {
	// A deleted item only becomes accessible again after being restored or created
	all t : trash, x : Item | always {
		t.delete[x] implies after {
			(t.restore[x] or t.create[x]) releases x not in t.Accessible
		}
	}
}

pred can_restore[t : trash, x : Item] { x in t.Trashed }
check delete_restore {
	// After delete(x), can restore(x) and then x in accessible
	all t : trash, x : Item | always {
		t.delete[x] implies after t.can_restore[x]
		(t.delete[x]; t.restore[x]) implies x in t.Accessible''
	}
} for 4 Item, 1 trash, 20 steps

pred can_empty[t : trash] { some t.Trashed }
check delete_empty {
	// After delete(x), can empty() and then x not in accessible or trashed
	all t : trash, x : Item | always {
		t.delete[x] implies after t.can_empty[]
		t.delete[x] and after t.empty[] implies x not in t.(Trashed+Accessible)''
	}
} for 4 Item, 1 trash, 20 steps
