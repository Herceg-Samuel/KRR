theory DeansOfficeFAQ
imports Main
begin

  (* The types of students visiting the office *)
  datatype student_level = Undergraduate | Postgraduate

  (* The categories of issues/questions *)
  datatype issue_category = 
    MissingGrade 
    | TimetableClash 
    | CourseTransfer 
    | FeeIssue 
    | GraduationClearance

  (* The possible actions/answers provided by the Dean's office *)
  datatype action = 
    ContactLecturer 
    | FillForm_M01    (* Missing Grade Form *)
    | VisitRegistrar 
    | CheckNoticeBoard 
    | VisitFinanceDept
    | CollectGown

  (* A record representing the specific query context *)
  record student_query =
    level :: student_level
    issue :: issue_category
    has_paid_fees :: bool


  (* set logical conditions for every answer.
     Syntax: "kb student_query recommended_action"
  *)
  inductive dean_faq_kb :: "student_query ⇒ action ⇒ bool" where

    (* RULE 1: Missing Grades *)
    (* If a student has a missing grade, they must first see the lecturer. *)
    missing_grade_rule:
      "issue q = MissingGrade ⟹ dean_faq_kb q ContactLecturer" |

    (* RULE 2: Course Transfer (Undergraduate) *)
    (* Undergrads go to the Registrar for transfers. *)
    transfer_undergrad:
      "⟦ issue q = CourseTransfer; level q = Undergraduate ⟧ 
       ⟹ dean_faq_kb q VisitRegistrar" |

    (* RULE 3: Graduation Clearance *)
    (* You can only collect a gown if you have paid fees. *)
    grad_rule_paid:
      "⟦ issue q = GraduationClearance; has_paid_fees q = True ⟧ 
       ⟹ dean_faq_kb q CollectGown" |

    (* RULE 4: Graduation Clearance (Fees Pending) *)
    (* If fees are NOT paid, go to finance. *)
    grad_rule_unpaid:
      "⟦ issue q = GraduationClearance; has_paid_fees q = False ⟧ 
       ⟹ dean_faq_kb q VisitFinanceDept"
       

  (* Scenario A: An undergrad wants to transfer courses. *)
  (* We define the student's state *)
  definition "student_A = ⦇ 
    level = Undergraduate, 
    issue = CourseTransfer, 
    has_paid_fees = True 
  ⦈"

  (* Query: What should Student A do? *)
  (* We prove that the answer is 'VisitRegistrar' *)
  lemma "dean_faq_kb student_A VisitRegistrar"
    unfolding student_A_def      (* Load student details *)
    apply (rule transfer_undergrad) (* Apply the relevant rule from KB *)
    apply simp_all               (* Verify the details match *)
    done

  (* Scenario B: A student wants graduation clearance but hasn't paid fees. *)
  definition "student_B = ⦇ 
    level = Postgraduate, 
    issue = GraduationClearance, 
    has_paid_fees = False 
  ⦈"

  (* Query: Proving the system sends them to Finance *)
  lemma "dean_faq_kb student_B VisitFinanceDept"
    unfolding student_B_def
    apply (rule grad_rule_unpaid)
    apply simp_all
    done

end