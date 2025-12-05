# Financial Portfolio Manager

**Author:** Sameer Shaik  
**Course:** MSCS-632-M80: Advanced Programming Languages  
**University:** University of the Cumberlands

## Project Overview

This is a Basic Financial Portfolio Manager built in OCaml that allows users to track a portfolio of investments. The application demonstrates functional programming principles, OCaml's type system, recursion, and pattern matching.

## Features

### 1. Portfolio Data Structure
- Custom `stock` type with fields:
  - `symbol`: Stock ticker symbol (e.g., "AAPL")
  - `quantity`: Number of shares owned
  - `purchase_price`: Price per share at purchase
  - `current_price`: Current market price per share
- `portfolio` type: List of stocks

### 2. Core Functionality
- **Add Stock**: Add new stocks to the portfolio
- **Remove Stock**: Remove stocks by symbol
- **Update Price**: Update current market price of a stock
- **View Portfolio**: Display all stocks with detailed information
- **Find Stock**: Search for a specific stock (returns Option type)

### 3. Portfolio Calculations
- **Individual Stock Value**: Calculate current value of each stock
- **Individual Gain/Loss**: Calculate profit/loss for each stock
- **Total Portfolio Value**: Sum of all stock values
- **Total Investment**: Sum of all purchase costs
- **Overall Gain/Loss**: Total profit/loss across portfolio
- **Return Percentage**: Calculate percentage return on investment

### 4. Functional Programming Concepts Demonstrated

#### Type Safety
- Custom types (`stock`, `portfolio`)
- Option types for safe stock lookups
- Immutable data structures

#### Pattern Matching
- Used in `remove_stock` to filter stocks
- Used in `update_price` to modify stock prices
- Used in `find_stock` to search portfolio
- Handles empty list cases safely

#### Recursion
- All list operations use recursion instead of loops
- `calculate_total_value` uses tail recursion
- `calculate_total_investment` uses tail recursion
- `display_portfolio` recursively displays all stocks

#### Higher-Order Functions
- Functions that work on stock records
- Composable calculation functions

## Requirements

- OCaml compiler (version 4.08 or higher)
- No external dependencies required

## Installation

### On macOS:
```bash
brew install ocaml
```

## How to Run

1. Clone the repository:
```bash
git clone https://github.com/shaiksameer11/MSCS-632-M80-Residency-Project.git
cd MSCS-632-M80-Residency-Project
```

2. Compile the program:
```bash
ocamlc -o portfolio_manager portfolio_manager.ml
```

3. Run the executable:
```bash
./portfolio_manager
```

Alternatively, you can run directly with the interpreter:
```bash
ocaml portfolio_manager.ml
```

## Sample Output

```
*** Financial Portfolio Manager ***
Building portfolio with sample stocks...

Initial Portfolio:

=== PORTFOLIO SUMMARY ===

Symbol | Qty  | Purchase   | Current    | Value        | Gain/Loss   
--------------------------------------------------------------------------------
Symbol: AMZN   | Qty:   12 | Purchase: $3300.00 | Current: $3450.00 | Value: $41400.00 | Gain/Loss: +$1800.00
Symbol: TSLA   | Qty:    8 | Purchase: $700.00 | Current: $650.00 | Value: $5200.00 | Gain/Loss: -$400.00
Symbol: MSFT   | Qty:   15 | Purchase: $300.00 | Current: $380.00 | Value: $5700.00 | Gain/Loss: +$1200.00
Symbol: GOOGL  | Qty:    5 | Purchase: $2800.00 | Current: $2950.00 | Value: $14750.00 | Gain/Loss: +$750.00
Symbol: AAPL   | Qty:   10 | Purchase: $150.00 | Current: $175.50 | Value: $1755.00 | Gain/Loss: +$255.00
--------------------------------------------------------------------------------

Total Investment: $68100.00
Total Portfolio Value: $68805.00
Overall Gain/Loss: +$705.00 (1.04%)

========================
```

## Code Structure

### Type Definitions
```ocaml
type stock = {
  symbol: string;
  quantity: int;
  purchase_price: float;
  current_price: float;
}

type portfolio = stock list
```

### Main Functions

#### Portfolio Management
- `add_stock`: Adds a new stock to the portfolio
- `remove_stock`: Removes a stock by symbol (uses recursion and pattern matching)
- `update_price`: Updates the current price of a stock (uses recursion)
- `find_stock`: Finds a stock by symbol (returns `Option` type)

#### Calculations (All use recursion)
- `calculate_stock_value`: Current value of a single stock
- `calculate_stock_gain_loss`: Profit/loss for a single stock
- `calculate_total_value`: Total portfolio value
- `calculate_total_investment`: Total investment amount
- `calculate_overall_gain_loss`: Overall portfolio gain/loss

#### Display Functions
- `display_stock`: Formats and displays a single stock
- `display_portfolio`: Recursively displays all stocks
- `view_portfolio`: Shows complete portfolio with summary

## Key OCaml Concepts Used

1. **Custom Types**: Defined `stock` and `portfolio` types
2. **Records**: Used OCaml records for stock data
3. **Pattern Matching**: Extensively used for list operations
4. **Recursion**: All iterations done recursively
5. **Option Types**: Safe handling of optional values
6. **Immutability**: All data structures are immutable
7. **Type Safety**: Compiler ensures type correctness
8. **Tail Recursion**: Used for efficient calculations

## Project Requirements Met

✅ Portfolio Data Structure with custom types  
✅ Add Stock functionality  
✅ Remove Stock functionality  
✅ Update Price functionality  
✅ View Portfolio with detailed information  
✅ Total Portfolio Value calculation  
✅ Individual Gain/Loss calculation  
✅ Overall Gain/Loss calculation  
✅ Recursive data processing for all list operations  
✅ Type safety with custom types  
✅ Pattern matching for safe operations  
✅ Option types for find operations  

## Example Usage in Code

```ocaml
(* Create empty portfolio *)
let portfolio = [] in

(* Add stocks *)
let portfolio = add_stock portfolio "AAPL" 10 150.00 175.50 in
let portfolio = add_stock portfolio "GOOGL" 5 2800.00 2950.00 in

(* Update price *)
let portfolio = update_price portfolio "AAPL" 180.00 in

(* Find stock *)
match find_stock portfolio "AAPL" with
| Some stock -> Printf.printf "Found: %s\n" stock.symbol
| None -> Printf.printf "Not found\n"

(* Remove stock *)
let portfolio = remove_stock portfolio "GOOGL" in

(* View portfolio *)
view_portfolio portfolio
```
