module control_unit (
    input [3:0] opcode,      // Instruction[15:12]

    // --- Control Signals ---
    output reg reg_dst,      // 0->rt, 1->rd
    output reg branch,       // BEQ
    output reg branch_ne,    // BNE
    output reg mem_read,     // LW
    output reg mem_to_reg,   // 0->ALU, 1->Mem
    output reg [1:0] alu_op, // 00->Add, 01->Sub, 10->Func
    output reg mem_write,    // SW
    output reg alu_src,      // 0->Reg, 1->Imm
    output reg reg_write,    // Enable Reg Write
    output reg jump,         // JUMP / JAL
    output reg jal_mode      // JAL specific
);

    always @(*) begin
        // Defaults (Reset state for each cycle)
        reg_dst    = 0; branch     = 0; branch_ne  = 0;
        mem_read   = 0; mem_to_reg = 0; alu_op     = 2'b00;
        mem_write  = 0; alu_src    = 0; reg_write  = 0;
        jump       = 0; jal_mode   = 0;

        case (opcode)
            // --- R-TYPE (ADD, SUB, AND, OR, SLT, etc.) ---
            4'b0000: begin 
                reg_dst   = 1;
                reg_write = 1;
                alu_op    = 2'b10;
            end

            // --- I-TYPE: ADDI (0001) ---
            4'b0001: begin 
                alu_src   = 1;
                reg_write = 1;
                alu_op    = 2'b00; // Addition
            end

            // --- I-TYPE: LW (0010) ---
            4'b0010: begin 
                alu_src    = 1;
                mem_to_reg = 1;
                reg_write  = 1;
                mem_read   = 1;
                alu_op     = 2'b00; // Addition (Base + Offset)
            end

            // --- I-TYPE: SW (0011) ---
            4'b0011: begin 
                alu_src   = 1;
                mem_write = 1;
                alu_op    = 2'b00; // Addition (Base + Offset)
            end

            // --- I-TYPE: BEQ (0100) ---
            4'b0100: begin 
                branch = 1;
                alu_op = 2'b01; // Subtraction (Comparison)
            end

            // --- I-TYPE: BNE (0101) ---
            4'b0101: begin 
                branch_ne = 1;
                alu_op    = 2'b01; // Subtraction
            end

            // --- J-TYPE: JUMP (0110) ---
            4'b0110: begin 
                jump = 1;
            end

            // --- J-TYPE: JAL (0111) ---
            4'b0111: begin 
                jump      = 1;
                jal_mode  = 1;
                reg_write = 1; // Writes PC+1 to R7
            end

            default: ; // NOP
        endcase
    end

endmodule