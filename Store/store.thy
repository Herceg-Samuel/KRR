theory store 
imports Main
begin

  (* Define the items available in the store *)
  datatype item = Laptop | Mouse | Backpack | TShirt | Jeans | Sneakers

  (* Define categories to help with rules *)
  datatype category = Electronics | Clothing

  (* Helper function to categorize items *)
  fun get_category :: "item ⇒ category" where
    "get_category Laptop = Electronics" |
    "get_category Mouse = Electronics" |
    "get_category Backpack = Electronics" |
    "get_category _ = Clothing"

(* "recommendation" takes a list of purchased items (history) 
      and an item to recommend, returning True/False *)
  inductive recommend :: "item list ⇒ item ⇒ bool" where
    
    (* Rule 1: Cross-selling. IF bought Laptop, THEN recommend Mouse *)
    rule_laptop_mouse: 
      "List.member history Laptop ⟹ recommend history Mouse" |

    (* Rule 2: Upselling. IF bought Laptop, THEN recommend Backpack *)
    rule_laptop_bag: 
      "List.member history Laptop ⟹ recommend history Backpack" |

    (* Rule 3: Pattern Matching. IF bought Jeans AND TShirt, THEN recommend Sneakers *)
    rule_full_outfit: 
      "⟦ List.member history Jeans; List.member history TShirt ⟧ 
       ⟹ recommend history Sneakers"

(* Verify that if I bought a Laptop, the system recommends a Mouse *)
  lemma "recommend [Laptop, TShirt] Mouse"
  apply (rule rule_laptop_mouse) (* Apply the specific rule *)
  apply (simp add: member_def)   (* Simplify to prove the condition is met *)
  done
end