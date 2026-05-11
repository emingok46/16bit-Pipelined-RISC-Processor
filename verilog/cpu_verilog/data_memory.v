module data_memory (
    input clk,
    input mem_write_en, // for Sw operation
    input mem_read_en,  // for LW operation
    input [15:0] address,
    input [15:0] write_data, // data to be written
    output reg [15:0] read_data // data to be read 
);

     // A RAM with 256 lines, each line being 16 bits 
    reg [15:0] memory [0:255];
    integer i;

    // Inıtıal cleanUp
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            memory[i] = 16'd0; // Hepsini 0 yap
        end
    end

    always @(posedge clk) begin
        if (mem_write_en) begin
            // we only use the lower 8 bits of the address
            memory[address[7:0]] <= write_data;
        end
    end

    always @(*) begin
        if (mem_read_en) begin
            read_data = memory[address[7:0]];
        end else begin
            read_data = 16'd0;
        end
    end

endmodule