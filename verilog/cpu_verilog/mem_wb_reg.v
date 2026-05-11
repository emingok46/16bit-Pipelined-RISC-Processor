module mem_wb_reg (
    input clk,
    input rst,
    // Kcontrol signals (input)
    input reg_write_in,
    input mem_to_reg_in,
    input jal_mode_in,
    // Data (input)
    input [15:0] pc_in,
    input [15:0] mem_read_data_in,
    input [15:0] alu_result_in,
    input [2:0]  write_reg_in,

    // Control signals (output)
    output reg reg_write_out,
    output reg mem_to_reg_out,
    output reg jal_mode_out,
    // Data (output)
    output reg [15:0] pc_out,
    output reg [15:0] mem_read_data_out,
    output reg [15:0] alu_result_out,
    output reg [2:0]  write_reg_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            reg_write_out     <= 0;
            mem_to_reg_out    <= 0;
            jal_mode_out      <= 0;
            pc_out            <= 0;
            mem_read_data_out <= 0;
            alu_result_out    <= 0;
            write_reg_out     <= 0;
        end else begin
            reg_write_out     <= reg_write_in;
            mem_to_reg_out    <= mem_to_reg_in;
            jal_mode_out      <= jal_mode_in;
            pc_out            <= pc_in;
            mem_read_data_out <= mem_read_data_in;
            alu_result_out    <= alu_result_in;
            write_reg_out     <= write_reg_in;
        end
    end

endmodule