module label[Item,Label]
open concept

abstract sig label extends concept {
	var labels : Item -> Label
}


// Actions

pred affix [c : label, i : Item, l : Label] {
  	l not in i.(c.labels)
	c.labels' = c.labels + i->l
}

pred detach [c : label, i : Item, l : Label] {
  	l in i.(c.labels)
  	c.labels' = c.labels - i->l
}

pred clear [c : label, i : Item] {
  	some i.(c.labels)
  	c.labels' = c.labels - i->Label
}

pred stutter [c : label] {
	c.labels' = c.labels
}


// Behavior

fact Behavior {
	all c : label {
  		no c.labels
	}
  	always {
		all c : label & running {
    		(some i : Item, l : Label | c.affix[i,l] or c.detach[i,l])
    		or 
    		(some i : Item | c.clear[i])
		}
		all c : label - running {
    		c.stutter[] 
		}
  	}
}

run {}

// Scenarios

run Scenario1 {
  	some c : label, i : Item, disj m,n : Label {
    	c.affix[i,m]; c.affix[i,n]; c.clear[i]
  	}
} for 3 but exactly 1 label expect 1

run Scenario2 {
  	some c : label, i : Item, m : Label {
    	c.affix[i,m]; c.affix[i,m]
  	}
} for 3 but exactly 1 label expect 0

// Operational principle

check affix_find {
	// after affix(i,l), while no detach(i,l) and no clear(i), i is in the labels of l		
	all c : label, i : Item, l : Label | always {
    	c.affix[i,l] implies after ((c.detach[i,l] or c.clear[i]) releases l in i.(c.labels))
	}
} for 3 but exactly 1 label
