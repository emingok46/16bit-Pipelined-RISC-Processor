module register_file (
    input clk,
    input rst,
    input reg_write_en,
    input [2:0] read_reg1, // RS
    input [2:0] read_reg2, // RT 
    input [2:0] write_reg, // which register is entered  // RD 
    input [15:0] write_data, // data
    output [15:0] read_data1, // RS_out
    output [15:0] read_data2 // RT_out
);

    // 8 registers, each 16 bits 
    reg [15:0] registers [0:7];
    integer i;

    // depending on the status of clk or rst 
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1) begin
                registers[i] <= 16'd0; // reset all registries 
            end
        end else if (reg_write_en && write_reg != 3'b000) begin
            // We always want R0 to be 0. 
            registers[write_reg] <= write_data;
        end
    end

    // Asenkron Read
    assign read_data1 = (read_reg1 == 0) ? 16'd0 : registers[read_reg1];
    assign read_data2 = (read_reg2 == 0) ? 16'd0 : registers[read_reg2];

endmodule