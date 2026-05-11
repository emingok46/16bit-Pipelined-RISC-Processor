module instruction_memory (
    input [15:0] address,  // address from the program counter 
    output reg [15:0] instruction // the value within the address 
);

     // ROM: 256 x 16-bit
    reg [15:0] memory [0:255];
    integer i;

    initial begin
        // 1️⃣ Initialize all memory locations with NOP (0x0000)
        for (i = 0; i < 256; i = i + 1) begin
            memory[i] = 16'h0000;
        end
        // reads the program.hex file and places it in the ROM 
        $readmemh("C:/Users/LENOVO/Downloads/cpu_verilog/program.hex", memory);
    end

    always @(*) begin
        // takes the data from the incoming address and places it in the instruction 
        instruction = memory[address[7:0]];
    end

endmodule