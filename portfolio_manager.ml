(* Financial Portfolio Manager in OCaml *)
(* Author: Sameer Shaik *)
(* Course: Advanced Programming Languages (MSCS-632-M80) *)

(* Type Definitions *)

(* Custom type to represent a single stock/asset *)
type stock = {
  symbol: string;
  quantity: int;
  purchase_price: float;
  current_price: float;
}

(* Type alias for portfolio - a list of stocks *)
type portfolio = stock list

(* Helper Functions *)

(* Calculate gain/loss for a single stock *)
let calculate_stock_gain_loss stock =
  let gain_per_share = stock.current_price -. stock.purchase_price in
  gain_per_share *. (float_of_int stock.quantity)

(* Calculate current value of a single stock *)
let calculate_stock_value stock =
  stock.current_price *. (float_of_int stock.quantity)

(* Calculate initial investment for a single stock *)
let calculate_stock_investment stock =
  stock.purchase_price *. (float_of_int stock.quantity)

(* Portfolio Management Functions *)

(* Add a new stock to the portfolio *)
let add_stock portfolio symbol quantity purchase_price current_price =
  let new_stock = {
    symbol = symbol;
    quantity = quantity;
    purchase_price = purchase_price;
    current_price = current_price;
  } in
  new_stock :: portfolio

(* Remove a stock from the portfolio by symbol using recursion and pattern matching *)
let rec remove_stock portfolio symbol =
  match portfolio with
  | [] -> []
  | stock :: rest ->
      if stock.symbol = symbol then
        rest
      else
        stock :: (remove_stock rest symbol)

(* Update the current price of a stock using recursion and pattern matching *)
let rec update_price portfolio symbol new_price =
  match portfolio with
  | [] -> []
  | stock :: rest ->
      if stock.symbol = symbol then
        { stock with current_price = new_price } :: rest
      else
        stock :: (update_price rest symbol new_price)

(* Find a stock by symbol - returns option type for type safety *)
let rec find_stock portfolio symbol =
  match portfolio with
  | [] -> None
  | stock :: rest ->
      if stock.symbol = symbol then
        Some stock
      else
        find_stock rest symbol

(* Portfolio Calculation Functions using Recursion *)

(* Calculate total portfolio value using tail recursion *)
let rec calculate_total_value portfolio =
  match portfolio with
  | [] -> 0.0
  | stock :: rest ->
      calculate_stock_value stock +. calculate_total_value rest

(* Calculate total investment using tail recursion *)
let rec calculate_total_investment portfolio =
  match portfolio with
  | [] -> 0.0
  | stock :: rest ->
      calculate_stock_investment stock +. calculate_total_investment rest

(* Calculate overall gain/loss for the entire portfolio *)
let calculate_overall_gain_loss portfolio =
  let total_value = calculate_total_value portfolio in
  let total_investment = calculate_total_investment portfolio in
  total_value -. total_investment

(* Display Functions *)

(* Format a float to 2 decimal places *)
let format_money value =
  Printf.sprintf "$%.2f" value

(* Display a single stock with all details *)
let display_stock stock =
  let gain_loss = calculate_stock_gain_loss stock in
  let current_value = calculate_stock_value stock in
  let gain_loss_str = if gain_loss >= 0.0 then
    Printf.sprintf "+%s" (format_money gain_loss)
  else
    format_money gain_loss
  in
  Printf.printf "Symbol: %-6s | Qty: %4d | Purchase: %s | Current: %s | Value: %s | Gain/Loss: %s\n"
    stock.symbol
    stock.quantity
    (format_money stock.purchase_price)
    (format_money stock.current_price)
    (format_money current_value)
    gain_loss_str

(* Display entire portfolio using recursion *)
let rec display_portfolio portfolio =
  match portfolio with
  | [] -> ()
  | stock :: rest ->
      display_stock stock;
      display_portfolio rest

(* View portfolio with summary *)
let view_portfolio portfolio =
  Printf.printf "\n=== PORTFOLIO SUMMARY ===\n\n";
  if portfolio = [] then
    Printf.printf "Portfolio is empty.\n"
  else begin
    Printf.printf "%-6s | %4s | %10s | %10s | %12s | %12s\n"
      "Symbol" "Qty" "Purchase" "Current" "Value" "Gain/Loss";
    Printf.printf "%s\n" (String.make 80 '-');
    display_portfolio portfolio;
    Printf.printf "%s\n" (String.make 80 '-');
    let total_value = calculate_total_value portfolio in
    let total_investment = calculate_total_investment portfolio in
    let overall_gain_loss = calculate_overall_gain_loss portfolio in
    Printf.printf "\nTotal Investment: %s\n" (format_money total_investment);
    Printf.printf "Total Portfolio Value: %s\n" (format_money total_value);
    Printf.printf "Overall Gain/Loss: %s (%.2f%%)\n"
      (format_money overall_gain_loss)
      (if total_investment > 0.0 then
        (overall_gain_loss /. total_investment) *. 100.0
      else 0.0)
  end;
  Printf.printf "\n========================\n\n"

(* Main function demonstrating the portfolio manager *)
let main () =
  Printf.printf "\n*** Financial Portfolio Manager ***\n";
  Printf.printf "Building portfolio with sample stocks...\n\n";
  
  (* Create an empty portfolio *)
  let portfolio = [] in
  
  (* Add some stocks *)
  let portfolio = add_stock portfolio "AAPL" 10 150.00 175.50 in
  let portfolio = add_stock portfolio "GOOGL" 5 2800.00 2950.00 in
  let portfolio = add_stock portfolio "MSFT" 15 300.00 380.00 in
  let portfolio = add_stock portfolio "TSLA" 8 700.00 650.00 in
  let portfolio = add_stock portfolio "AMZN" 12 3300.00 3450.00 in
  
  (* View initial portfolio *)
  Printf.printf "Initial Portfolio:\n";
  view_portfolio portfolio;
  
  (* Update a stock price *)
  Printf.printf "Updating AAPL price to $180.00...\n";
  let portfolio = update_price portfolio "AAPL" 180.00 in
  view_portfolio portfolio;
  
  (* Find a specific stock *)
  Printf.printf "Looking up GOOGL stock:\n";
  (match find_stock portfolio "GOOGL" with
  | Some stock ->
      Printf.printf "Found: %s with %d shares\n" stock.symbol stock.quantity;
      Printf.printf "Purchase price: %s, Current price: %s\n"
        (format_money stock.purchase_price)
        (format_money stock.current_price)
  | None ->
      Printf.printf "Stock not found\n");
  Printf.printf "\n";
  
  (* Remove a stock *)
  Printf.printf "Removing TSLA from portfolio...\n";
  let portfolio = remove_stock portfolio "TSLA" in
  view_portfolio portfolio;
  
  (* Try to find removed stock *)
  Printf.printf "Trying to find TSLA (should not be found):\n";
  (match find_stock portfolio "TSLA" with
  | Some stock ->
      Printf.printf "Found: %s\n" stock.symbol
  | None ->
      Printf.printf "TSLA not found in portfolio (as expected)\n");
  Printf.printf "\n";
  
  (* Display final statistics *)
  let total_value = calculate_total_value portfolio in
  let total_investment = calculate_total_investment portfolio in
  let overall_gain = calculate_overall_gain_loss portfolio in
  
  Printf.printf "=== FINAL STATISTICS ===\n";
  Printf.printf "Number of stocks: %d\n" (List.length portfolio);
  Printf.printf "Total Investment: %s\n" (format_money total_investment);
  Printf.printf "Total Value: %s\n" (format_money total_value);
  Printf.printf "Overall Gain/Loss: %s\n" (format_money overall_gain);
  Printf.printf "Return: %.2f%%\n" 
    (if total_investment > 0.0 then
      (overall_gain /. total_investment) *. 100.0
    else 0.0);
  Printf.printf "========================\n\n"

(* Run the main function *)
let () = main ()
