import enum_pkg::*; // Importing the ALU_state enum
interface intf;
    logic clk;
    logic [15:0] A;
    logic [15:0] B;
    logic reset_n;
    ALU_state ALU_fun;
    logic [15:0] ALU_out;
    logic carry_flag;
    logic logic_flag;
    logic arith_flag;
    logic shift_flag;
    logic cmp_flag;

    modport DUT (
    input clk,
    input A,
    input B,
    input ALU_fun,
    input reset_n,
    output ALU_out,
    output carry_flag,
    output logic_flag,
    output arith_flag,
    output shift_flag,
    output cmp_flag
    );
        modport tb (
    output clk,
    output A,
    output B,
    output ALU_fun,
    output reset_n,
    input ALU_out,
    input carry_flag,
    input logic_flag,
    input arith_flag,
    input shift_flag,
    input cmp_flag
    );
        modport monitor (
    input clk,
    input A,
    input B,
    input ALU_fun,
    input ALU_out,
    input carry_flag,
    input logic_flag,
    input arith_flag,
    input shift_flag,
    input cmp_flag,
    input reset_n
    );
endinterface 