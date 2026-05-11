module forwarding_unit (


    // Rs in the Ex stage
    input wire [2:0] rs_EX,

    // Rt in Ex stage
    input wire [2:0] rt_EX,
    
    // write_reg in Mem stage (Rd or Rt in Mem stage)
    input wire [2:0] write_reg_MEM,

    //  Is it writing to a register?
    input wire reg_write_MEM,       
    
    //  write_reg in WB stage (Rd or Rt in WB stage)
    input wire [2:0] write_reg_WB,

    // Is it writing to a register?
    input wire reg_write_WB,        
    
    
    // Forwarding Control Codes:
    // 00: No Forwarding (Use data from Register File)
    // 10: Forward from MEM stage (Priority 1 - Most recent data)
    // 01: Forward from WB stage (Priority 2 - Less recent data)
    
    output reg [1:0] forward_a, // Control signal for ALU Operand A (Rs)
    output reg [1:0] forward_b  // Control signal for ALU Operand B (Rt)
);

    always @(*) begin
        
        // Forwarding Logic for ALU Input A (Rs)

        forward_a = 2'b00; // Default: No forwarding
        
        // if the RS in the Ex phase is the same as the write_reg in the Mem phase
        if (reg_write_MEM && (write_reg_MEM != 3'd0) && (write_reg_MEM == rs_EX)) begin
            forward_a = 2'b10;
        end

        // if the RS in the Ex phase is the same as the write_reg in the WB phase
        else if (reg_write_WB && (write_reg_WB != 3'd0) && (write_reg_WB == rs_EX)) begin
            forward_a = 2'b01;
        end

        // Forwarding Logic for ALU Input B (Rt)

        forward_b = 2'b00; // Default: No forwarding

        // if the Rt in the Ex phase is the same as the write_reg in the Mem phase
        if (reg_write_MEM && (write_reg_MEM != 3'd0) && (write_reg_MEM == rt_EX)) begin
            forward_b = 2'b10;
        end

        // if the RS in the Ex phase is the same as the write_reg in the WB phase
        else if (reg_write_WB && (write_reg_WB != 3'd0) && (write_reg_WB == rt_EX)) begin
            forward_b = 2'b01;
        end
    end

endmodule