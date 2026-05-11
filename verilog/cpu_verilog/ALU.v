module alu (
    input  [15:0] a,        //  first operand
    input  [15:0] b,        //  second operand
    input  [2:0]  alu_ctrl, // control  signal
    output reg [15:0] result, 
    output zero             
);

    // Zero bayrağı: Sonuç 0 ise 1 olur
    assign zero = (result == 16'b0);

    always @(*) begin
        case (alu_ctrl)
            3'b000: result = a + b;       // ADD
            3'b001: result = a - b;       // SUB
            3'b010: result = a & b;       // AND
            3'b011: result = a | b;       // OR
            3'b100: begin                 // SLT
                if (a < b)                
                    result = 16'h0001;
                else 
                    result = 16'h0000;
            end                           
            3'b101: result = a << b[3:0]; // SLL
            3'b110: result = a >> b[3:0]; // SRL 
            default: result = 16'b0;
        endcase
    end

endmodule