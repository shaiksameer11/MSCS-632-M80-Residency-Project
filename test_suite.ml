
(* Load the main implementation *)
#use "portfolio_manager.ml";;

let test_counter = ref 0;;
let passed_tests = ref 0;;
let failed_tests = ref 0;;

let print_test_header test_name =
  test_counter := !test_counter + 1;
  Printf.printf "\n[TEST %d] %s\n" !test_counter test_name;
  Printf.printf "%s\n" (String.make 70 '-')

let assert_true condition test_name =
  if condition then begin
    passed_tests := !passed_tests + 1;
    Printf.printf "✓ PASS: %s\n" test_name
  end else begin
    failed_tests := !failed_tests + 1;
    Printf.printf "✗ FAIL: %s\n" test_name
  end

let print_summary () =
  Printf.printf "\n%s\n" (String.make 70 '=');
  Printf.printf "TEST SUMMARY\n";
  Printf.printf "%s\n" (String.make 70 '=');
  Printf.printf "Total Tests: %d\n" !test_counter;
  Printf.printf "Passed: %d\n" !passed_tests;
  Printf.printf "Failed: %d\n" !failed_tests;
  Printf.printf "Success Rate: %.2f%%\n"
    (if !test_counter > 0 then
      (float_of_int !passed_tests /. float_of_int !test_counter) *. 100.0
    else 0.0);
  Printf.printf "%s\n\n" (String.make 70 '=')

(* ========================================================================= *)
(* TEST SUITE 1: add_stock Function                                         *)
(* ========================================================================= *)

let test_add_stock () =
  print_test_header "Testing add_stock Function";

  (* Test 1.1: Add stock to empty portfolio *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "AAPL" 10 150.0 175.0 in
  assert_true (List.length portfolio = 1) "Add stock to empty portfolio";

  (* Test 1.2: Add multiple stocks *)
  let portfolio = add_stock portfolio "GOOGL" 5 2800.0 2900.0 in
  assert_true (List.length portfolio = 2) "Add second stock";

  (* Test 1.3: Add stock with same symbol (duplicates allowed) *)
  let portfolio = add_stock portfolio "AAPL" 5 160.0 180.0 in
  assert_true (List.length portfolio = 3) "Add duplicate symbol";

  (* Test 1.4: Add stock with zero quantity *)
  let portfolio = add_stock portfolio "MSFT" 0 300.0 310.0 in
  assert_true (List.length portfolio = 4) "Add stock with zero quantity";

  (* Test 1.5: Add stock with very large quantity *)
  let portfolio = add_stock portfolio "AMZN" 1000000 3000.0 3100.0 in
  assert_true (List.length portfolio = 5) "Add stock with large quantity";

  (* Test 1.6: Verify stock is added at the beginning *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "FIRST" 1 100.0 100.0 in
  let portfolio = add_stock portfolio "SECOND" 1 100.0 100.0 in
  (match portfolio with
  | first :: _ -> assert_true (first.symbol = "SECOND") "Stock added at beginning"
  | [] -> assert_true false "Portfolio should not be empty")

(* ========================================================================= *)
(* TEST SUITE 2: remove_stock Function                                      *)
(* ========================================================================= *)

let test_remove_stock () =
  print_test_header "Testing remove_stock Function";

  (* Setup: Create portfolio with multiple stocks *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "AAPL" 10 150.0 175.0 in
  let portfolio = add_stock portfolio "GOOGL" 5 2800.0 2900.0 in
  let portfolio = add_stock portfolio "MSFT" 15 300.0 310.0 in

  (* Test 2.1: Remove existing stock *)
  let portfolio2 = remove_stock portfolio "GOOGL" in
  assert_true (List.length portfolio2 = 2) "Remove existing stock";

  (* Test 2.2: Remove non-existent stock (edge case) *)
  let portfolio3 = remove_stock portfolio "TSLA" in
  assert_true (List.length portfolio3 = 3) "Remove non-existent stock - no change";

  (* Test 2.3: Remove from empty portfolio (edge case) *)
  let empty_portfolio = [] in
  let result = remove_stock empty_portfolio "AAPL" in
  assert_true (List.length result = 0) "Remove from empty portfolio";

  (* Test 2.4: Remove last remaining stock *)
  let single = add_stock [] "ONLY" 1 100.0 100.0 in
  let result = remove_stock single "ONLY" in
  assert_true (List.length result = 0) "Remove last stock - portfolio empty";

  (* Test 2.5: Remove first stock in list *)
  let result = remove_stock portfolio "MSFT" in
  assert_true (List.length result = 2) "Remove first stock";
  (match result with
  | first :: _ -> assert_true (first.symbol <> "MSFT") "First stock removed"
  | [] -> assert_true false "Should not be empty");

  (* Test 2.6: Remove middle stock *)
  let result = remove_stock portfolio "GOOGL" in
  assert_true (List.length result = 2) "Remove middle stock";

  (* Test 2.7: Case-sensitive removal *)
  let result = remove_stock portfolio "aapl" in
  assert_true (List.length result = 3) "Case-sensitive removal - no match";

  (* Test 2.8: Remove duplicate symbols (only removes first) *)
  let dup_portfolio = add_stock portfolio "AAPL" 5 160.0 180.0 in
  let result = remove_stock dup_portfolio "AAPL" in
  assert_true (List.length result = 3) "Remove duplicate - removes first only"

(* ========================================================================= *)
(* TEST SUITE 3: update_price Function                                      *)
(* ========================================================================= *)

let test_update_price () =
  print_test_header "Testing update_price Function";

  (* Setup *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "AAPL" 10 150.0 175.0 in
  let portfolio = add_stock portfolio "GOOGL" 5 2800.0 2900.0 in

  (* Test 3.1: Update existing stock price *)
  let portfolio2 = update_price portfolio "AAPL" 180.0 in
  (match find_stock portfolio2 "AAPL" with
  | Some stock -> assert_true (stock.current_price = 180.0) "Update existing price"
  | None -> assert_true false "Stock should exist");

  (* Test 3.2: Update non-existent stock (edge case) *)
  let portfolio3 = update_price portfolio "TSLA" 700.0 in
  assert_true (List.length portfolio3 = 2) "Update non-existent - no change";

  (* Test 3.3: Update price to zero *)
  let portfolio4 = update_price portfolio "AAPL" 0.0 in
  (match find_stock portfolio4 "AAPL" with
  | Some stock -> assert_true (stock.current_price = 0.0) "Update price to zero"
  | None -> assert_true false "Stock should exist");

  (* Test 3.4: Update on empty portfolio *)
  let empty_portfolio = [] in
  let result = update_price empty_portfolio "AAPL" 200.0 in
  assert_true (List.length result = 0) "Update on empty portfolio";

  (* Test 3.5: Update with very large value *)
  let portfolio6 = update_price portfolio "AAPL" 999999.99 in
  (match find_stock portfolio6 "AAPL" with
  | Some stock -> assert_true (stock.current_price = 999999.99) "Update to large price"
  | None -> assert_true false "Stock should exist");

  (* Test 3.6: Case-sensitive update *)
  let portfolio7 = update_price portfolio "aapl" 200.0 in
  (match find_stock portfolio7 "AAPL" with
  | Some stock -> assert_true (stock.current_price = 175.0) "Case-sensitive - no update"
  | None -> assert_true false "Stock should exist")

(* ========================================================================= *)
(* TEST SUITE 4: find_stock Function                                        *)
(* ========================================================================= *)

let test_find_stock () =
  print_test_header "Testing find_stock Function";

  (* Setup *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "AAPL" 10 150.0 175.0 in
  let portfolio = add_stock portfolio "GOOGL" 5 2800.0 2900.0 in
  let portfolio = add_stock portfolio "MSFT" 15 300.0 310.0 in

  (* Test 4.1: Find existing stock *)
  (match find_stock portfolio "AAPL" with
  | Some stock ->
      assert_true (stock.symbol = "AAPL") "Find existing stock - returns Some";
      assert_true (stock.quantity = 10) "Found stock has correct quantity"
  | None -> assert_true false "Should find the stock");

  (* Test 4.2: Find non-existent stock (edge case) *)
  (match find_stock portfolio "TSLA" with
  | Some _ -> assert_true false "Should not find non-existent stock"
  | None -> assert_true true "Find non-existent - returns None");

  (* Test 4.3: Find in empty portfolio (edge case) *)
  let empty_portfolio = [] in
  (match find_stock empty_portfolio "AAPL" with
  | Some _ -> assert_true false "Should not find in empty portfolio"
  | None -> assert_true true "Find in empty - returns None");

  (* Test 4.4: Case-sensitive search *)
  (match find_stock portfolio "aapl" with
  | Some _ -> assert_true false "Should be case-sensitive"
  | None -> assert_true true "Case-sensitive search - returns None");

  (* Test 4.5: Find with empty string *)
  (match find_stock portfolio "" with
  | Some _ -> assert_true false "Should not find empty string"
  | None -> assert_true true "Find empty string - returns None");

  (* Test 4.6: Find first occurrence of duplicate *)
  let dup_portfolio = add_stock portfolio "AAPL" 20 160.0 180.0 in
  (match find_stock dup_portfolio "AAPL" with
  | Some stock -> assert_true (stock.quantity = 20) "Find duplicate - returns first"
  | None -> assert_true false "Should find the stock");

  (* Test 4.7: Verify correct stock details *)
  (match find_stock portfolio "GOOGL" with
  | Some stock ->
      assert_true (stock.symbol = "GOOGL") "Correct symbol";
      assert_true (stock.quantity = 5) "Correct quantity";
      assert_true (stock.purchase_price = 2800.0) "Correct purchase price";
      assert_true (stock.current_price = 2900.0) "Correct current price"
  | None -> assert_true false "Should find the stock")

(* ========================================================================= *)
(* TEST SUITE 5: Calculation Functions                                      *)
(* ========================================================================= *)

let test_calculations () =
  print_test_header "Testing Calculation Functions";

  (* Setup *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "AAPL" 10 150.0 175.0 in
  let portfolio = add_stock portfolio "GOOGL" 5 2800.0 2900.0 in

  (* Test 5.1: calculate_stock_value *)
  (match find_stock portfolio "AAPL" with
  | Some stock ->
      let value = calculate_stock_value stock in
      assert_true (value = 1750.0) "Calculate stock value: 10 * 175.0"
  | None -> assert_true false "Stock should exist");

  (* Test 5.2: calculate_stock_gain_loss - profit *)
  (match find_stock portfolio "AAPL" with
  | Some stock ->
      let gain = calculate_stock_gain_loss stock in
      assert_true (gain = 250.0) "Calculate gain: (175-150) * 10"
  | None -> assert_true false "Stock should exist");

  (* Test 5.3: calculate_stock_gain_loss - loss *)
  let loss_portfolio = add_stock [] "TSLA" 8 700.0 650.0 in
  (match find_stock loss_portfolio "TSLA" with
  | Some stock ->
      let loss = calculate_stock_gain_loss stock in
      assert_true (loss = (-400.0)) "Calculate loss: (650-700) * 8"
  | None -> assert_true false "Stock should exist");

  (* Test 5.4: calculate_total_value *)
  let total_value = calculate_total_value portfolio in
  assert_true (total_value = 16250.0) "Total value: 1750 + 14500";

  (* Test 5.5: calculate_total_investment *)
  let total_investment = calculate_total_investment portfolio in
  assert_true (total_investment = 15500.0) "Total investment: 1500 + 14000";

  (* Test 5.6: calculate_overall_gain_loss *)
  let overall_gain = calculate_overall_gain_loss portfolio in
  assert_true (overall_gain = 750.0) "Overall gain: 16250 - 15500";

  (* Test 5.7: Calculations on empty portfolio (edge case) *)
  let empty_portfolio = [] in
  assert_true (calculate_total_value empty_portfolio = 0.0) "Empty portfolio - zero value";
  assert_true (calculate_total_investment empty_portfolio = 0.0) "Empty portfolio - zero investment";
  assert_true (calculate_overall_gain_loss empty_portfolio = 0.0) "Empty portfolio - zero gain";

  (* Test 5.8: Zero quantity stock *)
  let zero_qty = add_stock [] "TEST" 0 100.0 150.0 in
  assert_true (calculate_total_value zero_qty = 0.0) "Zero quantity - zero value";

  (* Test 5.9: Large values *)
  let large_portfolio = add_stock [] "BIG" 1000000 100.0 101.0 in
  let large_value = calculate_total_value large_portfolio in
  assert_true (large_value = 101000000.0) "Large quantity calculation"

(* ========================================================================= *)
(* TEST SUITE 6: Edge Cases                                                 *)
(* ========================================================================= *)

let test_edge_cases () =
  print_test_header "Testing Edge Cases and Special Scenarios";

  (* Test 6.1: Empty portfolio operations *)
  let empty_portfolio = [] in
  let result1 = remove_stock empty_portfolio "AAPL" in
  assert_true (result1 = []) "Remove from empty portfolio";

  let result2 = update_price empty_portfolio "AAPL" 100.0 in
  assert_true (result2 = []) "Update price in empty portfolio";

  (* Test 6.2: Empty string symbol *)
  let portfolio = add_stock [] "" 10 100.0 110.0 in
  assert_true (List.length portfolio = 1) "Add stock with empty symbol";

  (* Test 6.3: Multiple operations in sequence *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "A" 1 100.0 100.0 in
  let portfolio = add_stock portfolio "B" 1 100.0 100.0 in
  let portfolio = remove_stock portfolio "A" in
  let portfolio = add_stock portfolio "C" 1 100.0 100.0 in
  let portfolio = update_price portfolio "B" 200.0 in
  assert_true (List.length portfolio = 2) "Multiple operations sequence";

  (* Test 6.4: Same symbol added multiple times then removed once *)
  let portfolio = [] in
  let portfolio = add_stock portfolio "DUP" 10 100.0 110.0 in
  let portfolio = add_stock portfolio "DUP" 5 105.0 115.0 in
  let portfolio = add_stock portfolio "DUP" 3 110.0 120.0 in
  let portfolio = remove_stock portfolio "DUP" in
  assert_true (List.length portfolio = 2) "Remove duplicate - only first removed";

  (* Test 6.5: Very small prices *)
  let portfolio = add_stock [] "PENNY" 1000 0.001 0.002 in
  let gain = calculate_overall_gain_loss portfolio in
  assert_true (abs_float (gain -. 1.0) < 0.0001) "Very small prices calculation"

(* ========================================================================= *)
(* TEST SUITE 7: Immutability Tests                                         *)
(* ========================================================================= *)

let test_immutability () =
  print_test_header "Testing Immutability (Functional Programming)";

  (* Test 7.1: Original portfolio unchanged after add *)
  let original = add_stock [] "AAPL" 10 150.0 175.0 in
  let modified = add_stock original "GOOGL" 5 2800.0 2900.0 in
  assert_true (List.length original = 1) "Original unchanged after add";
  assert_true (List.length modified = 2) "New portfolio has addition";

  (* Test 7.2: Original portfolio unchanged after remove *)
  let original = add_stock [] "AAPL" 10 150.0 175.0 in
  let modified = remove_stock original "AAPL" in
  assert_true (List.length original = 1) "Original unchanged after remove";
  assert_true (List.length modified = 0) "New portfolio has removal";

  (* Test 7.3: Original portfolio unchanged after update *)
  let original = add_stock [] "AAPL" 10 150.0 175.0 in
  let modified = update_price original "AAPL" 200.0 in
  (match find_stock original "AAPL" with
  | Some stock -> assert_true (stock.current_price = 175.0) "Original price unchanged"
  | None -> assert_true false "Stock should exist");
  (match find_stock modified "AAPL" with
  | Some stock -> assert_true (stock.current_price = 200.0) "Modified has new price"
  | None -> assert_true false "Stock should exist")

(* ========================================================================= *)
(* RUN ALL TESTS                                                             *)
(* ========================================================================= *)

let run_all_tests () =
  Printf.printf "\n╔═══════════════════════════════════════════════════════════════════╗\n";
  Printf.printf "║  FINANCIAL PORTFOLIO MANAGER - COMPREHENSIVE TEST SUITE          ║\n";
  Printf.printf "║  Deliverable 2: Test Cases                                       ║\n";
  Printf.printf "╚═══════════════════════════════════════════════════════════════════╝\n";

  test_add_stock ();
  test_remove_stock ();
  test_update_price ();
  test_find_stock ();
  test_calculations ();
  test_edge_cases ();
  test_immutability ();

  print_summary ();

  if !failed_tests = 0 then begin
    Printf.printf "🎉 ALL TESTS PASSED! 🎉\n\n";
    Printf.printf "All edge cases handled correctly:\n";
    Printf.printf "  ✓ Empty portfolio operations\n";
    Printf.printf "  ✓ Non-existent stock operations\n";
    Printf.printf "  ✓ Duplicate symbols\n";
    Printf.printf "  ✓ Case sensitivity\n";
    Printf.printf "  ✓ Zero and edge values\n";
    Printf.printf "  ✓ Pattern matching with Option types\n";
    Printf.printf "  ✓ Immutability of data structures\n";
    Printf.printf "  ✓ Large values and edge conditions\n\n"
  end else begin
    Printf.printf "⚠️  SOME TESTS FAILED ⚠️\n";
    Printf.printf "Please review the failed test cases above.\n\n"
  end

let () = run_all_tests ()