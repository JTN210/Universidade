sig Item {
	var labels : set Label
}
sig Label {}

// Behavior

fact Behavior {
  	no labels
  	always {
    	(some i : Item, l : Label | affix[i,l] or detach[i,l])
    	or 
    	(some i : Item | clear[i])
    	or
    	stutter 
  	}
}

// Actions

pred affix [i : Item, l : Label] {
  	// guard
  	l not in i.labels
  	// effect
  	i.labels' = i.labels + l
  	// frame condition
  	all j : Item - i | j.labels' = j.labels
}

pred detach [i : Item, l : Label] {
  // guard
  l in i.labels
  // effect
  labels' = labels - i->l
}

pred clear [i : Item] {
  // guard
  some i.labels
  // effect
  labels' = labels - i->Label
}

pred stutter {
	labels' = labels
}

// Scenarios

run Scenario1 {
  	some i : Item, disj l,m : Label {
    	affix[i,l]; affix[i,m]; clear[i]
  	}
} expect 1

run Scenario2 {
  	some i : Item, l : Label {
    	affix[i,l]; affix[i,l]
  	}
} expect 0

// Operational principle

check affix_find {
	// after affix(i,l), while no detach(i,l) and no clear(i), i is in the labels of l		
	all i : Item, l : Label | always {
    	affix[i,l] implies after ((detach[i,l] or clear[i]) releases l in i.labels)
	}
}
