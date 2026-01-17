//------------------------------------------------------------------------------
// cpu_singlecycle.v
//------------------------------------------------------------------------------
// Purpose:
//   Minimal single-cycle MIPS-like CPU implementing a tiny subset:
//     - R-type: add, sub, and, or, slt
//     - I-type: addi, lw, sw, beq
//
//   This is intentionally simple and closely follows the standard textbook
//   single-cycle MIPS datapath.
//
// Interface:
//   Inputs:
//     - clk
//     - reset      : synchronous reset, PC <- 0
//   Outputs:
//     - dbg_pc     : current PC (for debug / testbench)
//     - dbg_instr  : current instruction word
//
// Assumptions:
//   - Byte-addressed memory.
//   - PC increments by 4.
//   - Branch target: PC+4 + (signext(imm) << 2).
//   - imem/dmem modules handle initialization and are simple.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module cpu_singlecycle (
    input  wire        clk,
    input  wire        reset,
    output wire [31:0] dbg_pc,
    output wire [31:0] dbg_instr
);

    // Program counter
    reg [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4;

    assign pc_plus4 = pc + 32'd4;
    assign dbg_pc   = pc;

    // Instruction fetch
    wire [31:0] instr;
    assign dbg_instr = instr;

    imem imem_i (
        .addr (pc),
        .instr(instr)
    );

    // Instruction fields
    wire [5:0]  opcode = instr[31:26];
    wire [4:0]  rs     = instr[25:21];
    wire [4:0]  rt     = instr[20:16];
    wire [4:0]  rd     = instr[15:11];
    wire [15:0] imm16  = instr[15:0];
    wire [5:0]  funct  = instr[5:0];

    // Sign-extend immediate
    wire [31:0] imm_ext = {{16{imm16[15]}}, imm16};

    // Control signals
    wire       reg_dst;
    wire       alu_src;
    wire       mem_to_reg;
    wire       reg_write;
    wire       mem_read;
    wire       mem_write;
    wire       branch;
    wire [1:0] alu_op;

    control ctrl_i (
        .opcode    (opcode),
        .reg_dst   (reg_dst),
        .alu_src   (alu_src),
        .mem_to_reg(mem_to_reg),
        .reg_write (reg_write),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .branch    (branch),
        .alu_op    (alu_op)
    );

    // Register file
    wire [31:0] reg_rs_data;
    wire [31:0] reg_rt_data;
    wire [4:0]  write_reg;
    wire [31:0] write_data;

    assign write_reg = (reg_dst) ? rd : rt;

    regfile rf_i (
        .clk   (clk),
        .we    (reg_write),
        .waddr (write_reg),
        .wdata (write_data),
        .raddr1(rs),
        .raddr2(rt),
        .rdata1(reg_rs_data),
        .rdata2(reg_rt_data)
    );

    // ALU control
    wire [3:0] alu_ctrl;

    alu_control alu_ctrl_i (
        .alu_op  (alu_op),
        .funct   (funct),
        .alu_ctrl(alu_ctrl)
    );

    // ALU input mux
    wire [31:0] alu_in_b = (alu_src) ? imm_ext : reg_rt_data;
    wire [31:0] alu_result;
    wire        alu_zero;

    alu alu_i (
        .a     (reg_rs_data),
        .b     (alu_in_b),
        .alu_op(alu_ctrl),
        .result(alu_result),
        .zero  (alu_zero)
    );

    // Data memory
    wire [31:0] dmem_read_data;

    dmem dmem_i (
        .clk       (clk),
        .addr      (alu_result),
        .write_en  (mem_write),
        .read_en   (mem_read),
        .write_data(reg_rt_data),
        .read_data (dmem_read_data)
    );

    // Write-back mux
    assign write_data = (mem_to_reg) ? dmem_read_data : alu_result;

    // Branch target
    wire [31:0] branch_offset = {imm_ext[29:0], 2'b00}; // imm << 2
    wire [31:0] pc_branch     = pc_plus4 + branch_offset;
    wire        take_branch   = branch & alu_zero;

    assign pc_next = (take_branch) ? pc_branch : pc_plus4;

    // PC update
    always @(posedge clk) begin
        if (reset) begin
            pc <= 32'd0;
        end else begin
            pc <= pc_next;
        end
    end

endmodule















