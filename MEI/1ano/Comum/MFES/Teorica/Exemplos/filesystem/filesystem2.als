open trash[File]
open label[File,Color]

sig File {}
sig Color {}

one sig T extends trash {}
one sig L extends label {}

/*
reaction affix_error
  when  L.affix(f,c)
  where f not in T.Accessible + T.Trashed
  then  error
*/
fact affix_error {
	all f : File, c : Color | always (L.affix[f,c] implies f in T.Accessible + T.Trashed)
}

/*
reaction empty_clear
  when  T.empty[]
  where f in T.Trashed and some f.(L.labels)
  then  L.clear[f]
*/

pred bad[f : File] {
	not L.clear[f] since (T.empty[] and f in T.Trashed and some f.(L.labels))
}
fact empty_clear {
	always (T.empty[] implies ((some f : File | bad[f] and after L.clear[f]) until (no f : File | bad[f])))
}

run Example {} for exactly 2 File

// Scenarios

run Scenario1 {
  	some f : File, c : Color {
		T.create[f]; L.affix[f,c]; T.delete[f]
	}
} expect 1

run Scenario2 {
  	some f : File, c : Color {
		T.create[f]; T.delete[f]; L.affix[f,c]
	}
} expect 1

run Scenario3 {
  	some f : File, c : Color {
		T.create[f]; T.delete[f]; T.empty[]; L.affix[f,c]
	}
} expect 0

run Scenario4 {
  	some disj f1,f2 : File, c : Color {
		T.create[f1]; T.create[f2]; T.delete[f1]; L.affix[f2,c]; T.delete[f2]; L.affix[f1,c]; T.empty[]
	}
} expect 1

run Scenario5 {
  	some disj f1,f2 : File, c : Color {
		T.create[f1]; T.delete[f1]; L.affix[f1,c]; T.empty[]; T.create[f2]
	}
} expect 0

// Invariant

check Invariant {
	// Only accessible or trashed files have colors
	always (no running implies L.labels.Color in T.Accessible + T.Trashed)
} expect 0
