sig Event {}

sig User {
	var subscriptions : set Event,
	var notifications : set Event
}

pred stutter {
	subscriptions' = subscriptions
	notifications' = notifications
}

// Read all notifications
pred read [u : User] {
	some u.notifications                             // guarda
	notifications' = notifications - u->Event        // efeito
	subscriptions' = subscriptions                   // frame
}

// Subscribe an event
pred subscribe [u : User, e : Event] {
	e not in u.subscriptions
	subscriptions' = subscriptions + u->e
	notifications' = notifications
}

// Unsubscribe from a event
// (apaga também a notificação pendente, senão a OP1 falha)
pred unsubscribe [u : User, e : Event] {
	e in u.subscriptions
	subscriptions' = subscriptions - u->e
	notifications' = notifications - u->e
}

// Occurrence of an event
// (subscriptions.e = utilizadores que subscrevem e)
pred occur [e : Event] {
	notifications' = notifications + subscriptions.e->e
	subscriptions' = subscriptions
}

fact {
	no subscriptions
	no notifications
	always {
		stutter or
		(some u : User | read[u]) or
		(some u : User, e : Event | subscribe[u,e] or unsubscribe[u,e]) or
		(some e : Event | occur[e])
	}
}

// Validation

// An event is subscribed, then occurs, and the respective notification is read
run Scenario1 {
	some u : User, e : Event {
		subscribe[u,e]; occur[e]; read[u]
	}
} expect 1

// An event is subscribed, unsubscribed, and then occurs
run Scenario2 {
	some u : User, e : Event {
		subscribe[u,e]; unsubscribe[u,e]; occur[e]
	}
} expect 1

// An event is subscribed by two users and then occurs
run Scenario3 {
	some disj u, v : User, e : Event {
		subscribe[u,e]; subscribe[v,e]; occur[e]
	}
} expect 1

// A user subscribes two events, then both occur, then unsubscribes
// one of them, and finally reads the notifications
run Scenario4 {
	some u : User, disj a, b : Event {
		subscribe[u,a]; subscribe[u,b]; occur[a]; occur[b]; unsubscribe[u,a]; read[u]
	}
} expect 1

// A user subscribes the same event twice in a row
run Scenario5 {
	some u : User, e : Event | eventually (subscribe[u,e]; subscribe[u,e])
} expect 0

// Eventually an user reads notification twice in a row
run Scenario6 {
	some u : User | eventually (read[u]; read[u])
} expect 0

// Verification

// Users can only have notifications of subscribed events
check OP1 {
	always notifications in subscriptions
} expect 0

// Users can only read notifications if they have some subscription
check OP2 {
	all u : User | always (read[u] implies some u.subscriptions)
} expect 0

// When an event occurs, no existing notifications are lost
check OP3 {
	all e : Event | always (occur[e] implies notifications in notifications')
} expect 0

// Unsubscribe undos subscribe
check OP4 {
	all u : User, e : Event | always {
		(subscribe[u,e]; unsubscribe[u,e]) implies
			(subscriptions'' = subscriptions and notifications'' = notifications)
	}
} expect 0

// Notify is idempotent
check OP5 {
	all e : Event | always {
		(occur[e]; occur[e]) implies
			(notifications'' = notifications' and subscriptions'' = subscriptions')
	}
} expect 0

// It's impossible to read notifications before some event is subscribed
check OP6 {
	all u : User | (some e : Event | subscribe[u,e]) releases not read[u]
} expect 0

// After notifications are read, it is only possible to read again
// after some notification on a subscribed event occurs
check OP7 {
	all u : User | always {
		read[u] implies
			after ((some e : u.subscriptions | occur[e]) releases not read[u])
	}
} expect 0
