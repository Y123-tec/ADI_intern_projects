module ahb_lite_master (
  input         HCLK,
  input         HRESETn,

  // Control inputs
  input         start_txn,
  input         ctrl_write,
  input  [2:0]  ctrl_burst,   // 000: SINGLE, 011: INCR4, 101: INCR8, 111: INCR16
  input  [31:0] ctrl_addr,

  // Slave response
  input         HREADY,
  input         HRESP,
  input  [31:0] HRDATA,

  // AHB-Lite outputs
  output logic [31:0] HADDR,
  output logic [31:0] HWDATA, // drive externally as needed
  output logic        HWRITE,
  output logic [2:0]  HSIZE,
  output logic [2:0]  HBURST,
  output logic [3:0]  HPROT,
  output logic [1:0]  HTRANS,
  output logic        HMASTLOCK
);

  typedef enum logic [1:0] {
    IDLE,
    NONSEQ,
    SEQ,
    DONE
  } state_t;

  state_t curr_state, next_state;

  logic [4:0] beat_count;
  logic [4:0] burst_len;
  logic [31:0] addr_reg;

  // Burst length decoding
  always_comb begin
    case (ctrl_burst)
      3'b000: burst_len = 1;   // SINGLE
      3'b011: burst_len = 4;   // INCR4
      3'b101: burst_len = 8;   // INCR8
      3'b111: burst_len = 16;  // INCR16
      default: burst_len = 1;
    endcase
  end

  // FSM state transition
  always_ff @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn) begin
      curr_state <= IDLE;
    end else begin
      curr_state <= next_state;
    end
  end

  // FSM next state logic
  always_comb begin
    next_state = curr_state;
    case (curr_state)
      IDLE: begin
        if (start_txn && HREADY)
          next_state = NONSEQ;
      end

      NONSEQ: begin
        if (!HREADY)
          next_state = NONSEQ;
        else if (burst_len == 1)
          next_state = DONE;
        else
          next_state = SEQ;
      end

      SEQ: begin
        if (!HREADY)
          next_state = SEQ;
        else if (beat_count == burst_len)
          next_state = DONE;
        else
          next_state = SEQ;
      end

      DONE: next_state = IDLE;
    endcase
  end

  // Beat counter and address increment
  always_ff @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn) begin
      beat_count <= 0;
      addr_reg   <= 0;
    end else begin
      case (curr_state)
        NONSEQ, SEQ: begin
          if (HREADY) begin
            beat_count <= beat_count + 1;
            addr_reg   <= HADDR + 4;  // word increment
          end
        end
        IDLE: begin
          beat_count <= 1;
          addr_reg   <= ctrl_addr;
        end
      endcase
    end
  end

  // AHB-Lite outputs
  always_ff @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn) begin
      HADDR     <= 0;
      HWDATA    <= 0;
      HWRITE    <= 0;
      HSIZE     <= 3'b010; // word
      HBURST    <= 3'b000;
      HPROT     <= 4'b0011; // default: data access, non-cacheable, non-bufferable
      HTRANS    <= 2'b00;
      HMASTLOCK <= 0;
    end else begin
      case (next_state)
        IDLE, DONE: begin
          HTRANS <= 2'b00; // IDLE
        end

        NONSEQ: begin
          HADDR   <= ctrl_addr;
          HWRITE  <= ctrl_write;
          HSIZE   <= 3'b010;
          HBURST  <= ctrl_burst;
          HTRANS  <= 2'b10; // NONSEQ
        end

        SEQ: begin
          HADDR   <= addr_reg;
          HTRANS  <= 2'b11; // SEQ
        end
      endcase
    end
  end

endmodule
