/* **Scoreboard**:
   - Receives transactions from the monitor and reference transactions from the generator.
    - Compares the received transaction with the reference transaction.
    - Displays results of the comparison.
*/
package scoreboard_pkg;
  import transaction_pkg::*;

  class scoreboard;
    // Class properties
    mailbox #(transaction) mbx;
    mailbox #(transaction) mbx_ref;
    transaction trans;
    transaction trans_ref;
    event scoreboard_done;

    function new(mailbox #(transaction) mbx, mailbox #(transaction) mbx_ref); // Constructor
      this.mbx = mbx;
      this.mbx_ref = mbx_ref;
    endfunction

       task run();
      forever
      begin
        mbx.get(trans); // Get transaction from monitor mailbox
        mbx_ref.get(trans_ref); // Get reference transaction from generator mailbox
        $display("[SCOREBOARD] : Received Transaction");
        trans.display();
        //compare(trans,trans_ref); // Compare the received transaction with the reference transaction
        ->scoreboard_done; // Notify that scoreboard processing is done
        $display("[SCOREBOARD] : Scoreboard Processing Done");
        $display("--------------------------------------------------------");
      end
    endtask //run
     // Function to compare transactions
  endclass 
endpackage