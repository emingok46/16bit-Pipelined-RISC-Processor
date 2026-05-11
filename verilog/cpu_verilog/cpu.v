module cpu (
    input clk,
    input rst
);

    // =========================================================================
    // KABLOLAR (WIRES)
    // =========================================================================
    
    // --- IF STAGE ---
    wire [15:0] pc_current_IF, pc_next_IF, pc_plus_1_IF;
    wire [15:0] instruction_IF;
    wire flush_IF_ID;
    
    // --- ID STAGE ---
    wire [15:0] pc_ID, instruction_ID;
    wire [15:0] read_data1_ID, read_data2_ID, immediate_extended_ID, jump_target_ID;
    wire [2:0]  rs_ID, rt_ID, rd_ID;
    
    // Control Unit (ID)
    wire reg_dst_ctrl, branch_ctrl, branch_ne_ctrl, mem_read_ctrl, mem_to_reg_ctrl;
    wire mem_write_ctrl, alu_src_ctrl, reg_write_ctrl;
    wire [1:0] alu_op_ctrl;
    wire jump_ID, jal_mode_ID, jr_mode_ID; 

    // Branch Logic (ID Stage)
    wire branch_taken_ID; 
    wire [15:0] branch_target_ID;
    wire flush_ID_EX;

    wire stall_wire;
    wire [15:0] jr_target_ID;
    // --- EX STAGE ---
    wire [15:0] pc_EX, read_data1_EX, read_data2_EX, immediate_EX;
    wire [2:0]  rs_EX, rt_EX, rd_EX, write_reg_dest_EX;
    wire [15:0] alu_operand1, alu_operand2, forwarded_data2, alu_result_EX;
    wire [2:0]  alu_control_signal;
    wire [1:0]  alu_op_EX; // ALU OP sinyali ID_EX'ten gelecek
    
    // Forwarding Sinyalleri (Artık WIRE, çünkü modülden geliyor)
    wire [1:0]  forward_a_signal, forward_b_signal;
    
    wire reg_write_EX, mem_to_reg_EX, mem_read_EX, mem_write_EX;
    wire jal_mode_EX, alu_src_EX, reg_dst_EX;
    wire zero_flag_EX;

    // --- MEM STAGE ---
    wire [15:0] alu_result_MEM, write_data_MEM, pc_MEM, mem_read_data_MEM;
    wire [2:0]  write_reg_MEM;
    wire [2:0]  eff_write_reg_MEM;
    wire reg_write_MEM, mem_to_reg_MEM, mem_read_MEM, mem_write_MEM;
    wire jal_mode_MEM;


    assign eff_write_reg_MEM = (jal_mode_MEM) ? 3'b111 : write_reg_MEM;
    // --- WB STAGE ---
    wire [15:0] mem_read_data_WB, alu_result_WB, pc_WB, write_data_final_WB;
    wire [2:0]  write_reg_WB, final_write_reg_WB;
    wire reg_write_WB, mem_to_reg_WB, jal_mode_WB;


    // =========================================================================
    // 1. IF STAGE (INSTRUCTION FETCH)
    // =========================================================================

    // PC Mux: Öncelik Branch (ID) > JR > Jump > PC+1
    assign pc_next_IF = (branch_taken_ID) ? branch_target_ID :   
                        (jr_mode_ID)      ? jr_target_ID :              
                        (jump_ID || jal_mode_ID) ? jump_target_ID :   
                        pc_plus_1_IF;                                 

    program_counter PC (
        .clk(clk), .rst(rst), .stall(stall_wire),
        .next_pc(pc_next_IF), .pc_out(pc_current_IF)
    );

    assign pc_plus_1_IF = pc_current_IF + 16'd1;

    instruction_memory IM (
        .address(pc_current_IF), .instruction(instruction_IF)
    );

    // Branch veya Jump durumunda IF_ID temizlenir
    assign flush_IF_ID = branch_taken_ID || jump_ID || jal_mode_ID || jr_mode_ID;

    if_id_reg IF_ID_Pipeline (
        .clk(clk), .rst(rst),
        .flush(flush_IF_ID), .stall(stall_wire),
        .pc_in(pc_plus_1_IF), .instr_in(instruction_IF),
        .pc_out(pc_ID), .instr_out(instruction_ID)
    );

    // =========================================================================
    // 2. ID STAGE (INSTRUCTION DECODE)
    // =========================================================================

    control_unit CU (
        .opcode(instruction_ID[15:12]),
        .reg_dst(reg_dst_ctrl), .branch(branch_ctrl), .branch_ne(branch_ne_ctrl),
        .mem_read(mem_read_ctrl), .mem_to_reg(mem_to_reg_ctrl), .alu_op(alu_op_ctrl),
        .mem_write(mem_write_ctrl), .alu_src(alu_src_ctrl), .reg_write(reg_write_ctrl),
        .jump(jump_ID),       
        .jal_mode(jal_mode_ID)
    );

    alu_control AC_ID (
        .alu_op(alu_op_ctrl), .funct(instruction_ID[2:0]),
        .jr_mode(jr_mode_ID) 
    );

    assign rs_ID = instruction_ID[11:9];
    assign rt_ID = instruction_ID[8:6];
    assign rd_ID = instruction_ID[5:3];


    // Load-use hazard: PC ve IF/ID stall + ID/EX bubble
    hazard_detection_unit HU (
        .rs_ID(rs_ID),
        .rt_ID(rt_ID),
        .rt_EX(rt_EX),
        .mem_read_EX(mem_read_EX),
        .stall(stall_wire)
    );
    // Register File (WB aşamasından gelen final verilere göre yazar)
    register_file RF (
        .clk(clk), .rst(rst), .reg_write_en(reg_write_WB),
        .read_reg1(rs_ID), .read_reg2(rt_ID),
        .write_reg(final_write_reg_WB), .write_data(write_data_final_WB),
        .read_data1(read_data1_ID), .read_data2(read_data2_ID)
    );



    // JR hedef adresi için forwarding (JAL -> JR gibi hazard'ları çözer)
    // Öncelik: EX (bir önceki komut) > MEM > WB > Register File
    wire [15:0] forward_jr_EX  = (jal_mode_EX)  ? pc_EX  : alu_result_EX;
    wire [15:0] forward_jr_MEM = (jal_mode_MEM) ? pc_MEM : alu_result_MEM;
    wire [2:0]  eff_write_reg_EX = (jal_mode_EX) ? 3'b111 : write_reg_dest_EX;

    assign jr_target_ID =
        (reg_write_EX  && (eff_write_reg_EX  == rs_ID)) ? forward_jr_EX  :
        (reg_write_MEM && (eff_write_reg_MEM == rs_ID)) ? forward_jr_MEM :
        (reg_write_WB  && (final_write_reg_WB == rs_ID)) ? write_data_final_WB :
        read_data1_ID;

    assign immediate_extended_ID = {{10{instruction_ID[5]}}, instruction_ID[5:0]};
    assign jump_target_ID = {4'b0000, instruction_ID[11:0]};

    // --- BRANCH KARAR MANTIĞI (ID AŞAMASI) ---
    assign branch_taken_ID = (branch_ctrl && (read_data1_ID == read_data2_ID)) ||
                             (branch_ne_ctrl && (read_data1_ID != read_data2_ID));
                             
    assign branch_target_ID = pc_ID + 16'd1 + immediate_extended_ID;

    // Branch alındıysa ID_EX register temizlenmeli (NOP gönderilmeli)
    assign flush_ID_EX = branch_taken_ID || jr_mode_ID || stall_wire; id_ex_reg ID_EX_Pipeline (
        .clk(clk), .rst(rst), .flush(flush_ID_EX),
        .reg_write_in(reg_write_ctrl), .mem_to_reg_in(mem_to_reg_ctrl),
        .mem_read_in(mem_read_ctrl),   .mem_write_in(mem_write_ctrl),
        .branch_in(1'b0),              .branch_ne_in(1'b0), // Branch artık burada yok
        .alu_src_in(alu_src_ctrl),     .reg_dst_in(reg_dst_ctrl),
        .alu_op_in(alu_op_ctrl),       .jal_mode_in(jal_mode_ID),
        .pc_in(pc_ID),
        .read_data1_in(read_data1_ID), .read_data2_in(read_data2_ID),
        .immediate_in(immediate_extended_ID),
        .rs_in(rs_ID), .rt_in(rt_ID), .rd_in(rd_ID),
        
        // Çıkışlar
        .reg_write_out(reg_write_EX),  .mem_to_reg_out(mem_to_reg_EX),
        .mem_read_out(mem_read_EX),    .mem_write_out(mem_write_EX),
        //.branch_out(), .branch_ne_out(),
        .alu_src_out(alu_src_EX),      .reg_dst_out(reg_dst_EX),
        .alu_op_out(alu_op_EX),        .jal_mode_out(jal_mode_EX),
        .pc_out(pc_EX),
        .read_data1_out(read_data1_EX), .read_data2_out(read_data2_EX),
        .immediate_out(immediate_EX),
        .rs_out(rs_EX), .rt_out(rt_EX), .rd_out(rd_EX)
    );

    // =========================================================================
    // 3. EX STAGE (EXECUTE & FORWARDING)
    // =========================================================================

    // --- FORWARDING UNIT INSTANTIATION (SENİN MODÜLÜN) ---
    forwarding_unit FU (
        .rs_EX(rs_EX),
        .rt_EX(rt_EX),
        .write_reg_MEM(eff_write_reg_MEM),
        .reg_write_MEM(reg_write_MEM),
        .write_reg_WB(final_write_reg_WB), // WB aşamasındaki final register adresi
        .reg_write_WB(reg_write_WB),
        .forward_a(forward_a_signal),
        .forward_b(forward_b_signal)
    );

    // --- MUX A (ALU Kaynağı 1) ---
    wire [15:0] forward_data_MEM = (jal_mode_MEM) ? pc_MEM : alu_result_MEM;
    assign alu_operand1 = (forward_a_signal == 2'b10) ? forward_data_MEM : 
                          (forward_a_signal == 2'b01) ? write_data_final_WB : 
                          read_data1_EX;

    // --- MUX B (Forwarding Kısmı) ---
    // Bu veri hem ALU'ya hem de Memory'ye yazılacak veri olabilir
    assign forwarded_data2 = (forward_b_signal == 2'b10) ? forward_data_MEM : 
                             (forward_b_signal == 2'b01) ? write_data_final_WB : 
                             read_data2_EX;
    
    // --- MUX B (ALU Kaynağı 2 - Immediate Seçimi) ---
    assign alu_operand2 = (alu_src_EX) ? immediate_EX : forwarded_data2;

    alu_control AC_EX (
        .alu_op(alu_op_EX), 
        .funct(immediate_EX[2:0]), 
        .alu_ctrl(alu_control_signal) 
    );

    alu MAIN_ALU (
        .a(alu_operand1), .b(alu_operand2),
        .alu_ctrl(alu_control_signal), 
        .result(alu_result_EX), .zero(zero_flag_EX)
    );

    assign write_reg_dest_EX = (reg_dst_EX) ? rd_EX : rt_EX;

    ex_mem_reg EX_MEM_Pipeline (
        .clk(clk), .rst(rst),
        .reg_write_in(reg_write_EX), .mem_to_reg_in(mem_to_reg_EX),
        .mem_read_in(mem_read_EX),   .mem_write_in(mem_write_EX),
        .branch_in(1'b0),            .branch_ne_in(1'b0), 
        .jal_mode_in(jal_mode_EX),   .pc_in(pc_EX),
        .alu_result_in(alu_result_EX), .write_data_in(forwarded_data2), // Forward edilmiş veriyi yaz
        .write_reg_in(write_reg_dest_EX), .zero_in(zero_flag_EX),

        .reg_write_out(reg_write_MEM), .mem_to_reg_out(mem_to_reg_MEM),
        .mem_read_out(mem_read_MEM),   .mem_write_out(mem_write_MEM),
        //.branch_out(), .branch_ne_out(),
        .jal_mode_out(jal_mode_MEM),   .pc_out(pc_MEM),
        .alu_result_out(alu_result_MEM), .write_data_out(write_data_MEM),
        .write_reg_out(write_reg_MEM), .zero_out()
    );

    // =========================================================================
    // 4. MEM STAGE (MEMORY ACCESS)
    // =========================================================================

    data_memory DM (
        .clk(clk), .mem_write_en(mem_write_MEM), .mem_read_en(mem_read_MEM),
        .address(alu_result_MEM), .write_data(write_data_MEM), .read_data(mem_read_data_MEM)
    );

    mem_wb_reg MEM_WB_Pipeline (
        .clk(clk), .rst(rst),
        .reg_write_in(reg_write_MEM), .mem_to_reg_in(mem_to_reg_MEM),
        .jal_mode_in(jal_mode_MEM),   .pc_in(pc_MEM),
        .mem_read_data_in(mem_read_data_MEM), .alu_result_in(alu_result_MEM), .write_reg_in(write_reg_MEM),

        .reg_write_out(reg_write_WB), .mem_to_reg_out(mem_to_reg_WB),
        .jal_mode_out(jal_mode_WB),   .pc_out(pc_WB),
        .mem_read_data_out(mem_read_data_WB), .alu_result_out(alu_result_WB), .write_reg_out(write_reg_WB)
    );

    // =========================================================================
    // 5. WB STAGE (WRITE BACK)
    // =========================================================================

    assign final_write_reg_WB  = (jal_mode_WB) ? 3'b111 : write_reg_WB;
    assign write_data_final_WB = (jal_mode_WB)  ? pc_WB : 
                                 (mem_to_reg_WB ? mem_read_data_WB : alu_result_WB);

endmodule