module if_id_reg (
    input clk, rst, 
    input flush,           // When commands such as branch jump jal come, we will flush the next incoming insruction. 
    input stall,           // When load use hazard occurs, it will stall.  
    
    input [15:0] pc_in,    //  PC from if stage 
    input [15:0] instr_in, // insruction from if stage 
    
    output reg [15:0] pc_out,
    output reg [15:0] instr_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin  //If rst occurs, reset pc_out and instr_out  
            pc_out <= 0;
            instr_out <= 0;
        end
        else if (flush) begin
            pc_out <= 0; // If flush occours , flush pc_out and insrt_out
            instr_out <= 0;
        end
        else if (!stall) begin
            pc_out <= pc_in; // If stall not occours  
            instr_out <= instr_in;
        end
    end
endmodule