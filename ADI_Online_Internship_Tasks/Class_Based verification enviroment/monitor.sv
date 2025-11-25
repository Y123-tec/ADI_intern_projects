/*  **Monitor**:
   - Monitors the DUT interface for transaction data.
    - Receives data from the DUT and puts it into a mailbox for the scoreboard.
    -Assign transaction data from interface to transaction object to send to scoreboard.
    - Contains a run task that continuously monitors the DUT interface.
*/
package monitor_pkg;
  import transaction_pkg::*;

  class monitor;
    // Class properties
    mailbox #(transaction) mbx;
    virtual intf.monitor mon_intf;
    transaction trans;

    function new(mailbox #(transaction) mbx);
      this.mbx = mbx;
    endfunction //new()

    task run();
     
        forever
        begin
          trans = new();
          repeat (2) @(negedge mon_intf.clk);
          trans.A = mon_intf.A; // Assign transaction data from monitor interface
          trans.B = mon_intf.B;
          trans.ALU_fun = mon_intf.ALU_fun;
          trans.ALU_out = mon_intf.ALU_out;
          trans.carry_flag = mon_intf.carry_flag;
          trans.logic_flag = mon_intf.logic_flag;
          trans.arith_flag = mon_intf.arith_flag;
          trans.shift_flag = mon_intf.shift_flag;
          trans.cmp_flag = mon_intf.cmp_flag;
          $display("[MON] : DATA RECEIVED FROM DUT");
          $display("[MON] : Interface Trigger");
          trans.display();
          mbx.put(trans); // Put transaction into mailbox to send to scoreboard
          
        
             end
           endtask
         endclass

       endpackage
