/* Syntax: student_status(Name, Status). */
student_status(john, alumni).
student_status(jane, current).
student_status(mike, current).
student_status(sarah, suspended).

/* Syntax: student_year(Name, Year). */
student_year(john, postgraduate).  % Alumni might still have a record of their last year
student_year(jane, year2).
student_year(mike, year1).
student_year(sarah, year3).

/* Syntax: has_issue(Name, Issue). */
has_issue(john, transcript_request).
has_issue(jane, lost_id_card).
has_issue(mike, hostel_accommodation).
has_issue(sarah, exam_irregularity).

/* Syntax: fees_cleared(Name). */
fees_cleared(john).
fees_cleared(jane).


has_police_abstract(mike).

% IF the issue is a missing grade, THEN contact the lecturer.
recommend(Student, contact_lecturer) :-
    has_issue(Student, missing_grade).

% IF the issue is a timetable clash, THEN check the notice board.
recommend(Student, check_notice_board) :-
    has_issue(Student, timetable_clash).

% IF requesting transcript AND is a current student, THEN use the portal.
recommend(Student, apply_on_student_portal) :-
    has_issue(Student, transcript_request),
    student_status(Student, current).

% IF requesting transcript AND is alumni, THEN visit registrar.
recommend(Student, visit_registrar) :-
    has_issue(Student, transcript_request),
    student_status(Student, alumni).


/* --- SECURITY RULES (Nested Logic) --- */

% IF lost ID AND NO police abstract, THEN report to security first.
recommend(Student, report_to_security) :-
    has_issue(Student, lost_id_card),
    \+ has_police_abstract(Student).  % "\+" means NOT

% IF lost ID AND has abstract AND fees paid, THEN visit registrar.
recommend(Student, visit_registrar) :-
    has_issue(Student, lost_id_card),
    has_police_abstract(Student),
    fees_cleared(Student).

% IF lost ID AND has abstract BUT fees NOT paid, THEN visit finance.
recommend(Student, visit_finance_dept) :-
    has_issue(Student, lost_id_card),
    has_police_abstract(Student),
    \+ fees_cleared(Student).


/* --- WELFARE RULES --- */

% IF hostel request AND student is Year 1, THEN visit registrar (Priority).
recommend(Student, visit_registrar) :-
    has_issue(Student, hostel_accommodation),
    student_year(Student, year1).

% IF hostel request AND student is NOT Year 1, THEN check private listings.
recommend(Student, check_private_listings) :-
    has_issue(Student, hostel_accommodation),
    \+ student_year(Student, year1).


/* --- DISCIPLINARY RULES --- */

% IF exam irregularity, THEN face disciplinary committee.
recommend(Student, face_disciplinary_committee) :-
    has_issue(Student, exam_irregularity).

% Sample Queries:
/*
?- recommend(jane, Action).
?- recommend(Student, visit_registrar).
?- recommend(sarah, Action).
*/