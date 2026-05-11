module program_counter (
    input clk, // Start signal
    input rst, // reset signal
    input stall, // stop signal
    input [15:0] next_pc, // address of the next command
    output reg [15:0] pc_out // the address of the current command
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_out <= 16'd0; // set to 0 when reset 
        end else begin
            if (stall == 1'b0) begin // If there is no stall, update
                pc_out <= next_pc;
            end
            // If there is a stall, pc_out remains unchanged.
        end
    end

endmodule