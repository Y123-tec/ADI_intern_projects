/* **Generator**:
     - Generates random transactions and puts them into a mailbox for the driver.
     - Signals when all transactions are done.
     - Contains a run task that generates transactions and sends them to the driver.
     - Uses a mailbox to communicate with the scoreboard.
*/
package generator_pkg;
   import transaction_pkg::*;

  class generator;
    // Class properties
    transaction trans;
    mailbox #(transaction) mbx;
    mailbox #(transaction) mbx_ref;
    event stimulus_done;
    event scoreboard_done;

    function new(mailbox #(transaction) mbx_ref, mailbox #(transaction) mbx);
      this.mbx_ref = mbx_ref;
    this.mbx = mbx;
      trans = new();
    endfunction //new()

    task run();
      // Generate a random transaction
      for (int i = 0; i < 50; i++)
      begin
       assert(trans.randomize() ) else
            begin
              $display("Randomization failed");
              return;
            end
        mbx.put(trans.copy());
        mbx_ref.put(trans.copy());
        $display("-------------------------------------------------");
        $display("[GEN] : DATA SENT TO DRIVER");
        trans.display();
        @(scoreboard_done); // Wait for scoreboard to finish processing
        $display("[GEN] : SCOREBOARD DONE");
        $display("[GEN] : STIMULUS DONE with %0d transactions", i+1);
      end
      ->stimulus_done; // Notify that stimulus is done
      $display("[GEN]:Stimulus Done");
    endtask
  endclass

endpackage
