/* **Driver**:
  - Drives the DUT interface with transaction data.
  - Receives transactions from a mailbox and assigns them to the DUT interface.
  - Contains a run task that continuously sends transactions to the DUT.
  - Resets the DUT before starting the transaction processing.
*/
package driver_pkg;
  import transaction_pkg::*;

  class driver;
    // Class properties
    virtual intf.tb drv_intf;
    mailbox #(transaction) mbx;
    transaction trans;
    function new( mailbox #(transaction) mbx);
      this.mbx = mbx;
    endfunction //new()
    task reset();
      drv_intf.reset_n <= 0; // Assert reset
      $display("[DRV] : Reset Asserted");
      repeat(2) @(posedge drv_intf.clk);
      drv_intf.reset_n <= 1; // Deassert reset
      $display("[DRV] : Reset Deasserted");
    endtask

    task run();
        forever //
        begin
          mbx.get(trans);// Get transaction from mailbox
          $display("[DRV] : DATA RECEIVED FROM GENERATOR");
          @(negedge drv_intf.clk);
          drv_intf.A <= trans.A;// Assign transaction data to driver interface
          drv_intf.B <= trans.B;
          drv_intf.ALU_fun <= trans.ALU_fun;
          @(posedge drv_intf.clk); // Wait for ALU_out and flags to be updated
          $display("[DRV] : DATA ASSIGNED TO DRIVER INTERFACE A: %0d, B: %0d, ALU_fun: %0s",
                  drv_intf.A, drv_intf.B, drv_intf.ALU_fun);
                  $display("[DRV] : DATA SENT TO DUT");
                  //$stop;
          trans.display();
        end
      
    endtask
  endclass //driver

endpackage
