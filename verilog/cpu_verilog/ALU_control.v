module alu_control (
    input [1:0] alu_op,     // Control Unit'ten gelen sinyal
    input [2:0] funct,      // Komutun son 3 biti
    output reg [2:0] alu_ctrl, // ALU'ya gidecek işlem kodu
    output reg jr_mode      // JR komutu tespiti
);

    always @(*) begin
        // Default value
        alu_ctrl = 3'b000;
        jr_mode = 1'b0;

        case (alu_op)
            2'b00: alu_ctrl = 3'b000; // LW, SW, ADDI (ADD)
            2'b01: alu_ctrl = 3'b001; // BEQ, BNE (SUB)
            2'b10: begin             // R-Tipi Komutlar (Funct)
                case (funct)
                    3'b000: alu_ctrl = 3'b000; // ADD
                    3'b001: alu_ctrl = 3'b001; // SUB
                    3'b010: alu_ctrl = 3'b010; // AND
                    3'b011: alu_ctrl = 3'b011; // OR
                    3'b100: alu_ctrl = 3'b100; // SLT
                    3'b101: alu_ctrl = 3'b101; // SLL
                    3'b110: alu_ctrl = 3'b110; // SRL
                    3'b111: begin              // JR
                        jr_mode = 1'b1;
                        alu_ctrl = 3'b000;
                    end
                    default: alu_ctrl = 3'b000;
                endcase
            end
            default: alu_ctrl = 3'b000;
        endcase
    end

endmodule