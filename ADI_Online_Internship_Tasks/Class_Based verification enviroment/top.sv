/*  **Testbench**:
    - Instantiates the environment and runs the testbench.
    - Calls the run method of the environment to start the simulation.
    - Contains the main task to run the testbench.
    -Clock generation 
*/
import transaction_pkg::*;
import generator_pkg::*;
import driver_pkg::*;
import monitor_pkg::*;
import scoreboard_pkg::*;
import enviroment_pkg::*;
module tb();
intf tb_intf();
ALU_16b dut(tb_intf.DUT);
initial begin
    tb_intf.clk = 0;
end
always #5 tb_intf.clk = ~tb_intf.clk; // Clock generation
enviroment env;
initial begin
    env = new(tb_intf.tb,tb_intf.monitor);
    env.run(); // Start the environment
end
  initial
  begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end

endmodule