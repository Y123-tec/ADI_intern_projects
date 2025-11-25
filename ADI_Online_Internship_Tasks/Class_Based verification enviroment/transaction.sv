/* **Transaction**:
    - Represents a transaction with properties like A, B, ALU function, and flags.
    - Contains methods for displaying transaction data and deep copying.
    - Contains constraints for generating valid transaction data.*/

package transaction_pkg;
  import enum_pkg::*; // Importing the ALU_state enum
  class transaction;
    // Class properties
    rand logic [15:0] A;
    rand logic [15:0] B;
    randc ALU_state ALU_fun;
    logic [15:0] ALU_out;
    logic carry_flag;
    logic logic_flag;
    logic arith_flag;
    logic shift_flag;
    logic cmp_flag;

    function new();

    endfunction //new()

    // Display function to print the values of the transaction
    function void display();
      $display("A: %0d, B: %0d, ALU_fun: %0s, ALU_out: %0d, carry_flag: %0b, logic_flag: %0b, arith_flag: %0b, shift_flag: %0b, cmp_flag: %0b",
               A, B, ALU_fun, ALU_out, carry_flag, logic_flag, arith_flag, shift_flag, cmp_flag);
    endfunction

    /* Deep Copy function to create a new instance with the same values,
    So that we send copies of a single object (share history for proper uasage of randc)*/
    function transaction copy();
      copy = new();
      copy.A = this.A;
      copy.B = this.B;
      copy.ALU_fun = this.ALU_fun;
      copy.ALU_out = this.ALU_out;
      copy.carry_flag = this.carry_flag;
      copy.logic_flag = this.logic_flag;
      copy.arith_flag = this.arith_flag;
      copy.shift_flag = this.shift_flag;
      copy.cmp_flag = this.cmp_flag;
    endfunction

    //Add constraints
   constraint c_A {
                 A >= 0 && A <= 16'b1111;
               }
               constraint c_B {
                 B >= 0 && B <= 16'b1111;
                 (ALU_fun == ALU_state::DIVISION) -> (B != 0); // Avoid division by zero
               }
               constraint c_ALU_fun {
                 ALU_fun inside {4'b0000, 4'b0001, 4'b0010, 4'b0011, 4'b0100, 4'b0101, 4'b0110, 4'b0111,
                                 4'b1000, 4'b1001, 4'b1010, 4'b1011, 4'b1100, 4'b1101, 4'b1110};
               }
             endclass //className

           endpackage
