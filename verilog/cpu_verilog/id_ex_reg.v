module id_ex_reg (
 
    // INPUTS
    
    // --- System Signals ---
    input wire clk,
    input wire rst,
    input wire flush,           // Clears the pipeline register (inserts a bubble)

    // --- Control Unit Signals (For WB: Write Back Stage) ---
    input wire reg_write_in,    // Enables writing to the Register File
    input wire mem_to_reg_in,   // Selects data source for Reg File (ALU vs Memory)

    // --- Control Unit Signals (For MEM: Memory Stage) ---
    input wire mem_read_in,     // Enables reading from Data Memory (LW)
    input wire mem_write_in,    // Enables writing to Data Memory (SW)
    input wire branch_in,       // BEQ signal
    input wire branch_ne_in,    // BNE signal
    input wire jal_mode_in,     // Jump and Link mode indicator

    // --- Control Unit Signals (For EX: Execute Stage) ---
    input wire alu_src_in,      // Selects ALU 2nd operand (Register vs Immediate)
    input wire reg_dst_in,      // Selects destination register (rt vs rd)
    input wire [1:0] alu_op_in, // Operation selector for ALU Control

    // --- Datapath Signals ---
    input wire [15:0] pc_in,            // Program Counter
    input wire [15:0] read_data1_in,    // Data from Rs
    input wire [15:0] read_data2_in,    // Data from Rt
    input wire [15:0] immediate_in,     // Sign-extended immediate value

    // --- Register Addresses ---
    input wire [2:0] rs_in,     // Source Register 1 address
    input wire [2:0] rt_in,     // Source Register 2 address
    input wire [2:0] rd_in,     // Destination Register address

    // OUTPUTS

    // --- Control Unit Outputs ---
    output reg reg_write_out,
    output reg mem_to_reg_out,
    output reg mem_read_out,
    output reg mem_write_out,
    output reg branch_out,
    output reg branch_ne_out,
    output reg jal_mode_out,
    output reg alu_src_out,
    output reg reg_dst_out,
    output reg [1:0] alu_op_out,

    // --- Datapath Outputs ---
    output reg [15:0] pc_out,
    output reg [15:0] read_data1_out,
    output reg [15:0] read_data2_out,
    output reg [15:0] immediate_out,

    // --- Register Address Outputs ---
    output reg [2:0] rs_out,
    output reg [2:0] rt_out,
    output reg [2:0] rd_out
);

    always @(posedge clk or posedge rst) begin
        if (rst || flush) begin
            // RESET / FLUSH STATE (Clear all to 0)
            
            // Control Signals
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            branch_out     <= 1'b0;
            branch_ne_out  <= 1'b0;
            alu_src_out    <= 1'b0;
            reg_dst_out    <= 1'b0;
            jal_mode_out   <= 1'b0;
            alu_op_out     <= 2'b00;

            // Datapath Signals
            pc_out         <= 16'd0;
            read_data1_out <= 16'd0;
            read_data2_out <= 16'd0;
            immediate_out  <= 16'd0;

            // Addresses
            rs_out         <= 3'd0;
            rt_out         <= 3'd0;
            rd_out         <= 3'd0;

        end else begin
            
            // Control Signals
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            branch_out     <= branch_in;
            branch_ne_out  <= branch_ne_in;
            alu_src_out    <= alu_src_in;
            reg_dst_out    <= reg_dst_in;
            jal_mode_out   <= jal_mode_in;
            alu_op_out     <= alu_op_in;

            // Datapath Signals
            pc_out         <= pc_in;
            read_data1_out <= read_data1_in;
            read_data2_out <= read_data2_in;
            immediate_out  <= immediate_in;

            // Addresses
            rs_out         <= rs_in;
            rt_out         <= rt_in;
            rd_out         <= rd_in;
        end
    end

endmodule