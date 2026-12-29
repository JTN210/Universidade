sig Item {}
var sig Accessible in Item {}
var sig Trashed in Item {}

// Actions

pred create[i : Item] {
	i not in Accessible + Trashed
	Accessible' = Accessible + i
	Trashed' = Trashed 
}

pred delete[i : Item] {
	i in Accessible
	Accessible' = Accessible - i
	Trashed' = Trashed + i
}

pred restore[i : Item] {
	i in Trashed
	Accessible' = Accessible + i
	Trashed' = Trashed - i
}

pred empty {
	some Trashed
	no Trashed'
	Accessible' = Accessible
}

pred stutter {
	Accessible' = Accessible
	Trashed' = Trashed
}

// Behavior

fact Behavior {
	no Accessible
	no Trashed
	always {
		(some i : Item | create[i] or delete[i] or restore[i])
		or
		empty 
		or
		stutter
	}
}

run {}

// Scenarios

run Scenario1 {
  	some i : Item {
    	create[i]; delete[i]; restore[i]; delete[i]; empty
  	}
} expect 1

run Scenario2 {
  	some disj i,j : Item {
    	create[i]; delete[j]
  	}
} expect 0

run Scenario3 {
  	some i : Item {
  		create[i]; delete[i]; empty
	}
} for 1 Item expect 1

// Properties

check invariant {
	// No item can simultaneously be accessible and trashed
	always no Accessible & Trashed
}

check restore_after_delete {
	// A restore is only possible after a delete
	all x : Item | always (restore[x] implies once delete[x])
}

check accessible_after_delete {
	// A deleted item only becomes accessible again after being restored or created
	all x : Item | always {
		delete[x] implies after {
			(restore[x] or create[x]) releases x not in Accessible
		}
	}
}

// Operational principles

pred can_restore[x : Item] { x in Trashed }
check delete_restore {
	// After delete(x), can restore(x) and then x in accessible
	all x : Item | always {
		delete[x] implies after can_restore[x]
		(delete[x]; restore[x]) implies x in Accessible''
	}
} for 4 Item, 20 steps

pred can_empty { some Trashed }
check delete_empty {
	// After delete(x), can empty() and then x not in accessible or trashed
	all x : Item | always {
		delete[x] implies after can_empty
		delete[x] and after empty implies x not in (Trashed+Accessible)''
	}
} for 4 Item, 20 steps
