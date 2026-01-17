//------------------------------------------------------------------------------
// cpu_pipeline.v
//------------------------------------------------------------------------------
// Purpose:
//   Minimal 5-stage pipelined MIPS-like CPU with basic hazards:
//     - Forwarding for ALU-ALU dependencies.
//     - Stall for load-use hazard.
//     - Flush on taken branch (beq), resolved in EX.
//
// Interface:
//   Inputs:
//     - clk
//     - reset
//   Outputs:
//     - dbg_pc        : PC in IF stage
//     - dbg_instr_if  : fetched instruction in IF
//     - dbg_instr_id  : instruction in ID (after IF/ID)
//
// Notes:
//   - This intentionally keeps the structure close to the textbook design,
//     with explicit pipeline registers and a small hazard/forward unit.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module cpu_pipeline (
    input  wire        clk,
    input  wire        reset,
    output wire [31:0] dbg_pc,
    output wire [31:0] dbg_instr_if,
    output wire [31:0] dbg_instr_id
);

    //----------------------------------------------------------------------------
    // IF stage
    //----------------------------------------------------------------------------
    reg [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4_if = pc + 32'd4;

    assign dbg_pc       = pc;

    wire [31:0] instr_if;
    assign dbg_instr_if = instr_if;

    // Instruction memory
    imem imem_i (
        .addr (pc),
        .instr(instr_if)
    );

    //----------------------------------------------------------------------------
    // IF/ID pipeline register
    //----------------------------------------------------------------------------
    wire        if_id_stall;
    wire        if_id_flush;
    wire        pc_write;

    wire [31:0] if_id_pc;
    wire [31:0] if_id_instr;
    assign dbg_instr_id = if_id_instr;

    if_id if_id_i (
        .clk     (clk),
        .reset   (reset),
        .stall   (if_id_stall),
        .flush   (if_id_flush),
        .pc_in   (pc_plus4_if),
        .instr_in(instr_if),
        .pc_out  (if_id_pc),
        .instr_out(if_id_instr)
    );

    //----------------------------------------------------------------------------
    // ID stage
    //----------------------------------------------------------------------------
    wire [5:0]  id_opcode = if_id_instr[31:26];
    wire [4:0]  id_rs     = if_id_instr[25:21];
    wire [4:0]  id_rt     = if_id_instr[20:16];
    wire [4:0]  id_rd     = if_id_instr[15:11];
    wire [15:0] id_imm16  = if_id_instr[15:0];
    wire [31:0] id_imm_ext= {{16{id_imm16[15]}}, id_imm16};
    wire [5:0]  id_funct  = if_id_instr[5:0];

    // Main control
    wire       id_reg_dst;
    wire       id_alu_src;
    wire       id_mem_to_reg;
    wire       id_reg_write;
    wire       id_mem_read;
    wire       id_mem_write;
    wire       id_branch;
    wire [1:0] id_alu_op;

    control ctrl_i (
        .opcode    (id_opcode),
        .reg_dst   (id_reg_dst),
        .alu_src   (id_alu_src),
        .mem_to_reg(id_mem_to_reg),
        .reg_write (id_reg_write),
        .mem_read  (id_mem_read),
        .mem_write (id_mem_write),
        .branch    (id_branch),
        .alu_op    (id_alu_op)
    );

    // Register file
    wire [31:0] rf_rdata1;
    wire [31:0] rf_rdata2;
    wire [4:0]  wb_write_reg;
    wire [31:0] wb_write_data;
    wire        wb_reg_write;

    regfile rf_i (
        .clk   (clk),
        .we    (wb_reg_write),
        .waddr (wb_write_reg),
        .wdata (wb_write_data),
        .raddr1(id_rs),
        .raddr2(id_rt),
        .rdata1(rf_rdata1),
        .rdata2(rf_rdata2)
    );

    //----------------------------------------------------------------------------
    // ID/EX pipeline register
    //----------------------------------------------------------------------------
    wire        id_ex_flush;

    wire        ex_reg_dst;
    wire        ex_alu_src;
    wire        ex_mem_to_reg;
    wire        ex_reg_write;
    wire        ex_mem_read;
    wire        ex_mem_write;
    wire        ex_branch;
    wire [1:0]  ex_alu_op;
    wire [31:0] ex_pc_plus4;
    wire [31:0] ex_reg_rs_data;
    wire [31:0] ex_reg_rt_data;
    wire [31:0] ex_imm_ext;
    wire [4:0]  ex_rs;
    wire [4:0]  ex_rt;
    wire [4:0]  ex_rd;
    wire [5:0]  ex_funct;

    id_ex id_ex_i (
        .clk          (clk),
        .reset        (reset),
        .flush        (id_ex_flush),
        .id_reg_dst   (id_reg_dst),
        .id_alu_src   (id_alu_src),
        .id_mem_to_reg(id_mem_to_reg),
        .id_reg_write (id_reg_write),
        .id_mem_read  (id_mem_read),
        .id_mem_write (id_mem_write),
        .id_branch    (id_branch),
        .id_alu_op    (id_alu_op),
        .id_pc_plus4  (if_id_pc),
        .id_reg_rs_data(rf_rdata1),
        .id_reg_rt_data(rf_rdata2),
        .id_imm_ext   (id_imm_ext),
        .id_rs        (id_rs),
        .id_rt        (id_rt),
        .id_rd        (id_rd),
        .id_funct     (id_funct),

        .ex_reg_dst   (ex_reg_dst),
        .ex_alu_src   (ex_alu_src),
        .ex_mem_to_reg(ex_mem_to_reg),
        .ex_reg_write (ex_reg_write),
        .ex_mem_read  (ex_mem_read),
        .ex_mem_write (ex_mem_write),
        .ex_branch    (ex_branch),
        .ex_alu_op    (ex_alu_op),
        .ex_pc_plus4  (ex_pc_plus4),
        .ex_reg_rs_data(ex_reg_rs_data),
        .ex_reg_rt_data(ex_reg_rt_data),
        .ex_imm_ext   (ex_imm_ext),
        .ex_rs        (ex_rs),
        .ex_rt        (ex_rt),
        .ex_rd        (ex_rd),
        .ex_funct     (ex_funct)
    );

    //----------------------------------------------------------------------------
    // EX stage
    //----------------------------------------------------------------------------
    wire [3:0] ex_alu_ctrl;

    alu_control alu_ctrl_i (
        .alu_op  (ex_alu_op),
        .funct   (ex_funct),
        .alu_ctrl(ex_alu_ctrl)
    );

    // Destination reg mux
    wire [4:0] ex_write_reg = (ex_reg_dst) ? ex_rd : ex_rt;

    // Forwarding
    wire [1:0] fwd_a;
    wire [1:0] fwd_b;

    wire [31:0] mem_alu_result;
    wire [4:0]  mem_write_reg;
    wire        mem_reg_write;

    wire [31:0] wb_alu_result;
    wire [31:0] wb_read_data;

    forwarding_unit fwd_i (
        .ex_rs        (ex_rs),
        .ex_rt        (ex_rt),
        .mem_reg_write(mem_reg_write),
        .mem_write_reg(mem_write_reg),
        .wb_reg_write (wb_reg_write),
        .wb_write_reg (wb_write_reg),
        .forward_a    (fwd_a),
        .forward_b    (fwd_b)
    );

    // Select operands with forwarding
    reg [31:0] alu_src_a_pre;
    reg [31:0] alu_src_b_pre;

    always @(*) begin
        // A
        case (fwd_a)
            2'b10: alu_src_a_pre = mem_alu_result;
            2'b01: alu_src_a_pre = wb_write_data;
            default: alu_src_a_pre = ex_reg_rs_data;
        endcase

        // B
        case (fwd_b)
            2'b10: alu_src_b_pre = mem_alu_result;
            2'b01: alu_src_b_pre = wb_write_data;
            default: alu_src_b_pre = ex_reg_rt_data;
        endcase
    end

    // Second operand mux: immediate vs register (after forwarding)
    wire [31:0] ex_alu_in_b = (ex_alu_src) ? ex_imm_ext : alu_src_b_pre;

    wire [31:0] ex_alu_result;
    wire        ex_zero;

    alu alu_i (
        .a     (alu_src_a_pre),
        .b     (ex_alu_in_b),
        .alu_op(ex_alu_ctrl),
        .result(ex_alu_result),
        .zero  (ex_zero)
    );

    // Branch calculation in EX
    wire [31:0] ex_branch_offset = {ex_imm_ext[29:0], 2'b00};
    wire [31:0] ex_pc_branch     = ex_pc_plus4 + ex_branch_offset;
    wire        branch_taken_ex  = ex_branch & ex_zero;

    //----------------------------------------------------------------------------
    // EX/MEM pipeline register
    //----------------------------------------------------------------------------
    wire        mem_mem_to_reg;
    wire        mem_mem_read;
    wire        mem_mem_write;
    wire        mem_branch;
    wire [31:0] mem_pc_branch;
    wire        mem_zero;
    wire [31:0] mem_reg_rt_data;

    ex_mem ex_mem_i (
        .clk          (clk),
        .reset        (reset),
        .ex_mem_to_reg(ex_mem_to_reg),
        .ex_reg_write (ex_reg_write),
        .ex_mem_read  (ex_mem_read),
        .ex_mem_write (ex_mem_write),
        .ex_branch    (ex_branch),
        .ex_pc_branch (ex_pc_branch),
        .ex_zero      (ex_zero),
        .ex_alu_result(ex_alu_result),
        .ex_reg_rt_data(ex_reg_rt_data),
        .ex_write_reg (ex_write_reg),
        .mem_mem_to_reg(mem_mem_to_reg),
        .mem_reg_write (mem_reg_write),
        .mem_mem_read  (mem_mem_read),
        .mem_mem_write (mem_mem_write),
        .mem_branch    (mem_branch),
        .mem_pc_branch (mem_pc_branch),
        .mem_zero      (mem_zero),
        .mem_alu_result(mem_alu_result),
        .mem_reg_rt_data(mem_reg_rt_data),
        .mem_write_reg (mem_write_reg)
    );

    //----------------------------------------------------------------------------
    // MEM stage
    //----------------------------------------------------------------------------
    wire [31:0] mem_read_data;

    dmem dmem_i (
        .clk       (clk),
        .addr      (mem_alu_result),
        .write_en  (mem_mem_write),
        .read_en   (mem_mem_read),
        .write_data(mem_reg_rt_data),
        .read_data (mem_read_data)
    );

    // Branch resolve in MEM (using values from EX/MEM)
    wire branch_taken_mem = mem_branch & mem_zero;

    // Next PC logic: either branch target or sequential
    assign pc_next = (branch_taken_mem) ? mem_pc_branch : pc_plus4_if;

    //----------------------------------------------------------------------------
    // MEM/WB pipeline register
    //----------------------------------------------------------------------------
    mem_wb mem_wb_i (
        .clk         (clk),
        .reset       (reset),
        .mem_mem_to_reg(mem_mem_to_reg),
        .mem_reg_write (mem_reg_write),
        .mem_read_data (mem_read_data),
        .mem_alu_result(mem_alu_result),
        .mem_write_reg (mem_write_reg),
        .wb_mem_to_reg (wb_mem_to_reg),
        .wb_reg_write  (wb_reg_write),
        .wb_read_data  (wb_read_data),
        .wb_alu_result (wb_alu_result),
        .wb_write_reg  (wb_write_reg)
    );

    //----------------------------------------------------------------------------
    // WB stage
    //----------------------------------------------------------------------------
    wire wb_mem_to_reg;

    assign wb_write_data = (wb_mem_to_reg) ? wb_read_data : wb_alu_result;

    //----------------------------------------------------------------------------
    // Hazard unit
    //----------------------------------------------------------------------------
    hazard_unit hazard_i (
        .id_rs          (id_rs),
        .id_rt          (id_rt),
        .ex_rt          (ex_rt),
        .ex_mem_read    (ex_mem_read),
        .branch_taken_ex(branch_taken_mem),
        .pc_write       (pc_write),
        .if_id_write    (if_id_stall),
        .id_ex_flush    (id_ex_flush),
        .if_id_flush    (if_id_flush)
    );

    //----------------------------------------------------------------------------
    // PC update with stall support
    //----------------------------------------------------------------------------
    always @(posedge clk) begin
        if (reset) begin
            pc <= 32'd0;
        end else if (pc_write) begin
            pc <= pc_next;
        end
    end

endmodule















