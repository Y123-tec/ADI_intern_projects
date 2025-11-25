import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from cocotb.result import TestFailure
import random

# Define opcodes 
ADD = 0b0000
SUB = 0b0001
MUL = 0b0010
AND = 0b0100
OR  = 0b0101

@cocotb.coroutine
def apply_inputs(dut, A, B, ALU_fun):
    """
    Drive input signals to the ALU and wait for a clock edge.
    """
    dut.A.value = A               # Set operand A
    dut.B.value = B               # Set operand B
    dut.ALU_fun.value = ALU_fun  # Set operation code
    yield RisingEdge(dut.clk)    # Wait for rising edge of clk to evaluate
    yield Timer(1, units='ns')   # Small delay to allow outputs to settle

@cocotb.test()
def test_basic_operations(dut):
    """
    Test selected ALU operations: ADD, SUB, MUL, AND, OR
    """
    # Start the ALU clock with a period of 10ns
    cocotb.fork(Clock(dut.clk, 10, units='ns').start())

    # Wait a few clock cycles for initialization
    for _ in range(2):
        yield RisingEdge(dut.clk)

    for i in range(10):  # Run 10 random test cases
        A = random.randint(0, 0xFFFF)
        B = random.randint(0, 0xFFFF)

        # --- Test ADD ---
        yield apply_inputs(dut, A, B, ADD)
        expected = (A + B) & 0xFFFF
        if int(dut.ALU_out.value) != expected:
            raise TestFailure(f"ADD failed: {A} + {B} = {expected}, got {int(dut.ALU_out.value)}")
        
        # --- Test SUB ---
        yield apply_inputs(dut, A, B, SUB)
        expected = (A - B) & 0xFFFF
        if int(dut.ALU_out.value) != expected:
            raise TestFailure(f"SUB failed: {A} - {B} = {expected}, got {int(dut.ALU_out.value)}")
        
        # --- Test MUL ---
        yield apply_inputs(dut, A, B, MUL)
        expected = (A * B) & 0xFFFF
        if int(dut.ALU_out.value) != expected:
            raise TestFailure(f"MUL failed: {A} * {B} = {expected}, got {int(dut.ALU_out.value)}")

        # --- Test AND ---
        yield apply_inputs(dut, A, B, AND)
        expected = A & B
        if int(dut.ALU_out.value) != expected:
            raise TestFailure(f"AND failed: {A} & {B} = {expected}, got {int(dut.ALU_out.value)}")

        # --- Test OR ---
        yield apply_inputs(dut, A, B, OR)
        expected = A | B
        if int(dut.ALU_out.value) != expected:
            raise TestFailure(f"OR failed: {A} | {B} = {expected}, got {int(dut.ALU_out.value)}")

    dut._log.info("All selected ALU operations passed successfully.")
