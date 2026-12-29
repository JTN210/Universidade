open trash[File]
open label[File,Color]

sig File {}
sig Color {}

one sig T extends trash {}
one sig L extends label {}

/*
reaction affix_error
  when  L.affix(f,c)
  where f not in T.Accessible
  then  error
*/
fact affix_error {
	all f : File, c : Color | always (L.affix[f,c] implies f in T.Accessible)
}

/*
reaction delete_clear
  when  T.delete[f]
  where some f.(L.labels)
  then  L.clear[f]
*/
fact delete_clear {
	all f : File | always (T.delete[f] and some f.(L.labels) implies after L.clear[f])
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
} expect 0

// Invariant

check Invariant {
	// Only accessible files have colors
	always (no running implies L.labels.Color in T.Accessible)
} expect 0
