% Rule: Missing Grade
% Logic: Anyone with a missing grade sees the lecturer. Profile doesn't matter (_).
recommend_action(missing_grade, _, contact_lecturer).

% Rule: Timetable Clash
recommend_action(timetable_clash, _, check_notice_board).

% Rule: Transcript (Current Student)
% Logic: Current students use the portal.
recommend_action(transcript_request, student(current_student, _, _, _), apply_on_student_portal).

% Rule: Transcript (Alumni)
% Logic: Alumni must visit the registrar physically.
recommend_action(transcript_request, student(alumni, _, _, _), visit_registrar).


% --- GROUP B: SECURITY & ID ISSUES ---

% Rule: Lost ID (No Police Abstract)
% Logic: Regardless of fees or status, if you don't have the abstract, go to security.
recommend_action(lost_id_card, student(_, _, _, false), report_to_security).

% Rule: Lost ID (Has Abstract + Paid Fees)
% Logic: If you have the abstract AND fees are cleared, go to registrar for a new card.
recommend_action(lost_id_card, student(_, _, true, true), visit_registrar).

% Rule: Lost ID (Has Abstract but Fees NOT Paid)
% Logic: You have the police report, but you owe money. Go to finance first.
recommend_action(lost_id_card, student(_, _, false, true), visit_finance_dept).


% --- GROUP C: SERIOUS ADMINISTRATIVE ISSUES ---

% Rule: Deferment of Studies
recommend_action(deferment_of_studies, _, write_letter_to_senate).

% Rule: Exam Irregularity
recommend_action(exam_irregularity, _, face_disciplinary_committee).


% --- GROUP D: WELFARE ---

% Rule: Hostel Accommodation (Year 1 Priority)
% Logic: Only Year 1 students get sent to the registrar for hostels here.
recommend_action(hostel_accommodation, student(_, year1, _, _), visit_registrar).

% Rule: Hostel Accommodation (Others)
% Logic: Other years might be told to check private hostels (catch-all for hostels).
recommend_action(hostel_accommodation, student(_, Year, _, _), check_private_listings) :-
    Year \= year1.

% HELPER: TEST DATA (Simulating Students)
% =======================================================

% John: Alumni, Fees Paid, No police abstract
visitor(john, student(alumni, postgraduate, true, false)).

% Jane: Current Year 2, Fees Paid, No police abstract
visitor(jane, student(current_student, year2, true, false)).

% Mike: Current Year 1, Fees NOT Paid, Has police abstract
visitor(mike, student(current_student, year1, false, true)).