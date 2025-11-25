module ALU_16b (intf.DUT dut_intf);

  //internal signals
  reg [16:0] temp_out; //17 bits(sum with carry)

  always @(posedge dut_intf.clk)

  begin
    if (!dut_intf.reset_n)
    begin
      dut_intf.ALU_out <= 0;
      dut_intf.carry_flag <= 0;
      dut_intf.logic_flag <= 0;
      dut_intf.arith_flag <= 0;
      dut_intf.shift_flag <= 0;
      dut_intf.cmp_flag <= 0;
    end
    else
    case (dut_intf.ALU_fun)
      4'b0000 :
      begin
        temp_out <= dut_intf.A + dut_intf.B; // Store the whole result for carry flag calculation
        dut_intf.ALU_out <= dut_intf.A + dut_intf.B;
      end
      4'b0001 :
      begin
        dut_intf.ALU_out <= dut_intf.A - dut_intf.B;
      end
      4'b0010 :
      begin
        dut_intf.ALU_out <= dut_intf.A * dut_intf.B;
      end
      4'b0011 :
      begin
        if (dut_intf.B !== 16'd0)
        begin
          dut_intf.ALU_out <= dut_intf.A / dut_intf.B;
        end
        else
        begin //invalid division
          dut_intf.ALU_out <= 16'bxxxx;
        end
      end
      4'b0100 :
      begin
        dut_intf.ALU_out <= dut_intf.A & dut_intf.B;
      end
      4'b0101 :
      begin
        dut_intf.ALU_out <= dut_intf.A | dut_intf.B;
      end
      4'b0110 :
      begin
        dut_intf.ALU_out <= ~(dut_intf.A & dut_intf.B);
      end
      4'b0111 :
      begin
        dut_intf.ALU_out <= ~(dut_intf.A | dut_intf.B);
      end
      4'b1000 :
      begin
        dut_intf.ALU_out <= dut_intf.A ^ dut_intf.B;
      end
      4'b1001 :
      begin
        dut_intf.ALU_out <= ~(dut_intf.A ^ dut_intf.B);
      end
      4'b1010 :
      begin
        if (dut_intf.A === dut_intf.B)
        begin
          dut_intf.ALU_out <= 16'd1;
        end
        else
        begin
          dut_intf.ALU_out <= 16'd0;
        end
      end
      4'b1011 :
      begin
        if (dut_intf.A > dut_intf.B)
        begin
          dut_intf.ALU_out <= 16'd2;
        end
        else
        begin
          dut_intf.ALU_out <= 16'd0;
        end
      end
      4'b1100 :
      begin
        if (dut_intf.A < dut_intf.B)
        begin
          dut_intf.ALU_out <= 16'd3;
        end
        else
        begin
          dut_intf.ALU_out <= 16'd0;
        end
      end
      4'b1101 :
      begin
        dut_intf.ALU_out <= dut_intf.A>>1;
      end
      4'b1110 :
      begin
        dut_intf.ALU_out <= dut_intf.A<<1;
      end
      default:
        dut_intf.ALU_out <= 0 ;
    endcase
  end

  always @(*)
  begin
    dut_intf.arith_flag = 0;
    dut_intf.logic_flag = 0;
    dut_intf.shift_flag = 0;
    dut_intf.cmp_flag = 0;
    dut_intf.carry_flag = 0;
    casex (dut_intf.ALU_fun)
      4'b00xx :
      begin
        dut_intf.arith_flag = 1;
        if (dut_intf.ALU_fun === 4'b0000)
        begin
          dut_intf.carry_flag = (temp_out[16] == 1); // Carry bit in addition
        end
        else if (dut_intf.ALU_fun === 4'b0001)
        begin
          dut_intf.carry_flag = ((dut_intf.A < dut_intf.B)); // borrow bit in subtraction
        end
      end
      4'b1010 :
      begin
        dut_intf.cmp_flag = 1; // Comparison operation
      end
      4'b1011 :
      begin
        dut_intf.cmp_flag = 1; // Comparison operation
      end
      4'b1100 :
      begin
        dut_intf.cmp_flag = 1; // Comparison operation
      end
      4'b1101 :
      begin
        dut_intf.shift_flag = 1; // Shift right operation
      end
      4'b1110 :
      begin
        dut_intf.shift_flag = 1; // Shift left operation
      end
      4'b1111 :
      begin

        dut_intf.logic_flag        = 0; // No logical operation for the default case
      end
      default:

        dut_intf.logic_flag      = 1 ; //as the logical operations are in the range of 4'b0100 to 4'b1001
    endcase
  end
endmodule
