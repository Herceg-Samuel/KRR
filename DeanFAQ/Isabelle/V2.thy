theory ExpandedDeansOffice
imports Main
begin


  (* Status of the person inquiring *)
  datatype student_status = CurrentStudent | Alumni | Suspended

  (* The Year of Study (important for specific rules) *)
  datatype year_of_study = Year1 | Year2 | Year3 | Year4 | Postgraduate

  (* The expanded list of possible issues *)
  datatype issue_category = 
      MissingGrade 
    | TimetableClash 
    | FeeIssue 
    | LostIDCard            
    | TranscriptRequest     
    | DefermentOfStudies    
    | ExamIrregularity      
    | HostelAccommodation   

  (* The expanded list of recommended actions *)
  datatype action = 
      ContactLecturer 
    | VisitRegistrar 
    | VisitFinanceDept
    | ReportToSecurity      
    | ApplyOnStudentPortal  
    | WriteLetterToSenate   
    | FaceDisciplinaryComm
    | CheckNoticeBoard

  (* A comprehensive profile of the inquirer *)
  record student_profile =
    status        :: student_status
    year          :: year_of_study
    issue         :: issue_category
    fees_cleared  :: bool
    has_police_abstract :: bool (* Specific requirement for Lost ID *)


  inductive office_logic :: "student_profile ⇒ action ⇒ bool" where

    (* --- GROUP A: ACADEMIC ISSUES --- *)

    (* Rule: Missing Grade *)
    "issue p = MissingGrade ⟹ office_logic p ContactLecturer" |

    (* Rule: Timetable Clash *)
    "issue p = TimetableClash ⟹ office_logic p CheckNoticeBoard" |

    (* Rule: Transcript Request (Current Student) 
       Current students usually get informal transcripts from the portal *)
    transcript_current:
    "⟦ issue p = TranscriptRequest; status p = CurrentStudent ⟧ 
     ⟹ office_logic p ApplyOnStudentPortal" |

    (* Rule: Transcript Request (Alumni)
       Alumni often need to visit the registrar for official sealed copies *)
    transcript_alumni:
    "⟦ issue p = TranscriptRequest; status p = Alumni ⟧ 
     ⟹ office_logic p VisitRegistrar" |

    (* --- GROUP B: SECURITY & ID ISSUES --- *)

    (* Rule: Lost ID Card (No Police Abstract yet) *)
    "⟦ issue p = LostIDCard; has_police_abstract p = False ⟧ 
     ⟹ office_logic p ReportToSecurity" |

    (* Rule: Lost ID Card (Has Abstract + Paid Fees) 
       If they have the police report and paid for replacement, go to Registry *)
    "⟦ issue p = LostIDCard; has_police_abstract p = True; fees_cleared p = True ⟧ 
     ⟹ office_logic p VisitRegistrar" |

    (* --- GROUP C: SERIOUS ADMINISTRATIVE ISSUES --- *)

    (* Rule: Deferment of Studies 
       This is a serious request requiring a formal letter *)
    "issue p = DefermentOfStudies ⟹ office_logic p WriteLetterToSenate" |

    (* Rule: Exam Irregularity (Cheating etc.)
       Automatic referral to the disciplinary committee *)
    "issue p = ExamIrregularity ⟹ office_logic p FaceDisciplinaryComm" |

    (* --- GROUP D: WELFARE --- *)
    
    (* Rule: Hostel Accommodation (First Years Priority) *)
    "⟦ issue p = HostelAccommodation; year p = Year1 ⟧ 
     ⟹ office_logic p VisitRegistrar" 


  (* CASE STUDY 1: The Alumni Transcript Request *)
  definition "visitor_john = ⦇ 
    status = Alumni, 
    year = Postgraduate, (* Irrelevant for alumni, but required by type *)
    issue = TranscriptRequest, 
    fees_cleared = True,
    has_police_abstract = False 
  ⦈"

  (* Prove: John should go to the Registrar, NOT the portal *)
  lemma "office_logic visitor_john VisitRegistrar"
    unfolding visitor_john_def
    apply (rule transcript_alumni)
    apply simp_all
    done

  (* CASE STUDY 2: The Lost ID Card Loop *)
  (* Jane lost her ID but hasn't gone to the police yet *)
  definition "student_jane = ⦇ 
    status = CurrentStudent, 
    year = Year2, 
    issue = LostIDCard, 
    fees_cleared = True,
    has_police_abstract = False 
  ⦈"

  (* Prove: Jane must go to Security first *)
  lemma "office_logic student_jane ReportToSecurity"
    unfolding student_jane_def
    apply (rule office_logic.intros(5)) (* Selecting the specific rule by index or name *)
    apply simp_all
    done

end