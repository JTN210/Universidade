open util/ordering[Grade]

sig Person {
	teaches : set Course,
	enrolled : set Course,
	worksOn : set Project
}
sig Professor, Student in Person {}
sig Course {
	proposes : set Project,
	grades : Person -> Grade
}
sig Project {}
sig Grade {}

// Cada curso tem pelo menos um docente
pred inv1 {
	all c : Course | some teaches.c
}

// Cada projeto tem pelo menos uma pessoa a trabalhar nele
pred inv2 {
	all p : Project | some worksOn.p
}

// Cada projeto é proposto por exatamente um curso
pred inv3 {
	all p : Project | one proposes.p
}

// Cada aluno tem no máximo uma nota por curso
pred inv4 {
	all s : Student, c : Course | lone s.(c.grades)
}

// Only students can be enrolled in the course
pred lume {
	enrolled.Course in Student
	// ou: all p : Person | some p.enrolled implies p in Student
}

// Only professors can teach courses
pred lume2 {
	teaches.Course in Professor
	// ou: teaches in Professor -> Course
}

// Only students work on projects and
// projects must have someone working on them
pred inv5 {
	worksOn.Project in Student
	all p : Project | some worksOn.p
}

// Students only work on projects of courses they are enrolled in
pred inv6 {
	all s : Student, c : Course | some c.proposes & s.worksOn implies c in s.enrolled
	// ou: all s : Student | proposes.(s.worksOn) in s.enrolled
}

// Students work on at most one project per course
pred inv7 {
	all s : Student, c : Course | lone c.proposes & s.worksOn
}

// A professor cannot teach herself
pred inv8 {
	all p : Professor | no p.teaches & p.enrolled
}

// A professor cannot teach colleagues
// (colegas = professores que dão algum curso em comum)
pred inv9 {
	all disj p, q : Professor |
		some p.teaches & q.teaches implies no p.teaches & q.enrolled
}

// Only students have grades
pred inv10 {
	all c : Course | c.grades.Grade in Student
}

// Students only have grades in courses they are enrolled
pred inv11 {
	all c : Course | c.grades.Grade in enrolled.c
}

// Cada projeto tem pelo menos um aluno a trabalhar nele
pred studentProjects {
	all p : Project | some worksOn.p & Student
}

// Students have at most one grade per course
pred inv12 {
	all s : Student, c : Course | lone s.(c.grades)
}

// A student with the highest mark in a course must have
// worked on a project on that course
// (highest mark = a nota mais alta dada nesse curso)
pred inv13 {
	all c : Course | c.grades.(max[Person.(c.grades)]) in worksOn.(c.proposes)
}

// A student cannot work with the same student in different projects
pred inv14 {
	all disj s, t : Student | lone s.worksOn & t.worksOn
}

// Students working on the same project in a course cannot have
// marks differing by more than one unit
pred inv15 {
	all c : Course, p : c.proposes, s, t : worksOn.p |
		all g : s.(c.grades), h : t.(c.grades) | h in g + g.next + g.prev
}

run Todas {
	inv1 and inv2 and inv3 and inv4 and lume and lume2 and inv5 and inv6 and inv7
	inv8 and inv9 and inv10 and inv11 and studentProjects and inv12 and inv13 and inv14 and inv15
	some grades
} for 4 expect 1

// As alternativas são equivalentes
check Alternativas {
	lume iff (all p : Person | some p.enrolled implies p in Student)
	lume2 iff teaches in Professor -> Course
	inv6 iff (all s : Student | proposes.(s.worksOn) in s.enrolled)
} for 4 expect 0
