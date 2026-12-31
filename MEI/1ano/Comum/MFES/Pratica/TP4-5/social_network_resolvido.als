// Exercício 1 da ficha-FOL (Social network), passado para Alloy

sig User {
	follows : set User,
	suggested : set User,
	sees : set Photo,
	posts : set Photo
}
sig Influencer extends User {}
sig Photo {
	date : one Day
}
sig Ad extends Photo {}
sig Day {}

fact Requisitos {
	// Cada foto é publicada por exatamente um utilizador
	all p : Photo | one posts.p

	// An user cannot follow itself
	all u : User | u not in u.follows

	// An user only sees (non ad) photos posted by followed users.
	// Ads can be seen by everyone
	all u : User | u.sees - Ad in u.follows.posts

	// Influencers are followed by everyone else
	all i : Influencer | User - i in follows.i
}

// (a) Suggested are other users followed by followed but not yet followed
// Afirmação "é sempre assim": check. Dá contraexemplo, logo é falsa
check Suggested {
	all u : User | u.suggested = u.follows.follows - u.follows - u
} expect 1

// (b) Influencers post every day. Dá contraexemplo, logo é falsa
check PostEveryDay {
	all i : Influencer | Day in i.posts.date
} expect 1

// (c) Is it possible for a regular user to be followed by everyone else?
// Afirmação "é possível": run. Dá instância, logo é verdadeira
run RegularFollowed {
	some u : User - Influencer | some User - u and User - u in follows.u
} expect 1

// (d) There may be days when there are no posts. Dá instância: verdadeira
run DayWithoutPosts {
	some d : Day | no date.d
} expect 1
