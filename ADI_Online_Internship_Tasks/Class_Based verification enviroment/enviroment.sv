/* Enviroment
-This file defines the environment class for the testbench.
- It includes the generator, driver, monitor, and scoreboard components.
- The environment class manages the flow of transactions and ensures proper setup and cleanup.
- It contains methods for pre-test setup, post-test cleanup, and running the environment.
- The run method starts the generator, driver, monitor, and scoreboard tasks concurrently.
- The environment class also handles the communication between the components using mailboxes.

 */
package enviroment_pkg;
  import generator_pkg::*;
  import driver_pkg::*;
  import monitor_pkg::*;
  import scoreboard_pkg::*;
  import transaction_pkg::*;

  class enviroment;
    // Class properties
    generator gen;
    driver drv;
    monitor mon;
    scoreboard sb;
    mailbox #(transaction) mbx_gentodrv;
    mailbox #(transaction) mbx_montosb;
    mailbox #(transaction) mbxref_gentosb;
    virtual intf env_intf; // Testbench interface
    event next_stimulus;


    function new(virtual intf.tb tb_intf,virtual intf.monitor mon_intf);// Constructor
      // Initialize the mailboxes and classes
      env_intf = tb_intf;
      mbxref_gentosb = new();
      mbx_gentodrv = new();
      mbx_montosb = new();
      gen = new(mbxref_gentosb, mbx_gentodrv);
      drv = new(mbx_gentodrv);
      mon = new(mbx_montosb);
      sb = new(mbx_montosb, mbxref_gentosb);
      // Set the interfaces for driver and monitor
      drv.drv_intf = tb_intf;
      mon.mon_intf = mon_intf;
      // Set the event for scoreboard done
      gen.scoreboard_done = next_stimulus;
      sb.scoreboard_done = next_stimulus;
    endfunction

    task pre_test();// Pre-test setup(reset DUT))
      $display("[ENV] : Pre-test setup");
      drv.reset(); // Reset the driver
      $display("[ENV] : DUT reset completed");
    endtask
    task post_test();// Post-test cleanup,triggered after all transactions are processed
      $display("[ENV] : Post-test cleanup");
      wait(gen.stimulus_done.triggered); // Wait for generator to finish
      $display("[ENV] : All transactions processed");
      $finish; // End the simulation
    endtask
    task test(); // Main task to run the environment
      fork
        gen.run();
        drv.run();
        mon.run();
        sb.run();
      join_any
    endtask
    task run();// Main task to run the tests
      pre_test();
      test();
      post_test();
    endtask
  endclass //enviroment

endpackage
