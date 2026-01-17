//------------------------------------------------------------------------------
// id_ex.v
//------------------------------------------------------------------------------
// Purpose:
//   ID/EX pipeline register.
//
//   Carries decoded control signals and operand values from ID to EX.
//
// Interface:
//   Inputs:
//     - clk, reset
//     - flush         : when 1, turns this stage into a bubble (NOP)
//     - control and data signals from ID stage
//   Outputs:
//     - latched control and data to EX stage
//
// Assumptions:
//   - On flush, all control signals are forced to 0 (bubble).
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module id_ex (
    input  wire        clk,
    input  wire        reset,
    input  wire        flush,

    // Control signals from ID
    input  wire        id_reg_dst,
    input  wire        id_alu_src,
    input  wire        id_mem_to_reg,
    input  wire        id_reg_write,
    input  wire        id_mem_read,
    input  wire        id_mem_write,
    input  wire        id_branch,
    input  wire [1:0]  id_alu_op,

    // Data from ID
    input  wire [31:0] id_pc_plus4,
    input  wire [31:0] id_reg_rs_data,
    input  wire [31:0] id_reg_rt_data,
    input  wire [31:0] id_imm_ext,
    input  wire [4:0]  id_rs,
    input  wire [4:0]  id_rt,
    input  wire [4:0]  id_rd,
    input  wire [5:0]  id_funct,

    // Latched control to EX
    output reg         ex_reg_dst,
    output reg         ex_alu_src,
    output reg         ex_mem_to_reg,
    output reg         ex_reg_write,
    output reg         ex_mem_read,
    output reg         ex_mem_write,
    output reg         ex_branch,
    output reg  [1:0]  ex_alu_op,

    // Latched data to EX
    output reg  [31:0] ex_pc_plus4,
    output reg  [31:0] ex_reg_rs_data,
    output reg  [31:0] ex_reg_rt_data,
    output reg  [31:0] ex_imm_ext,
    output reg  [4:0]  ex_rs,
    output reg  [4:0]  ex_rt,
    output reg  [4:0]  ex_rd,
    output reg  [5:0]  ex_funct
);

    always @(posedge clk) begin
        if (reset) begin
            ex_reg_dst    <= 1'b0;
            ex_alu_src    <= 1'b0;
            ex_mem_to_reg <= 1'b0;
            ex_reg_write  <= 1'b0;
            ex_mem_read   <= 1'b0;
            ex_mem_write  <= 1'b0;
            ex_branch     <= 1'b0;
            ex_alu_op     <= 2'b00;

            ex_pc_plus4   <= 32'd0;
            ex_reg_rs_data<= 32'd0;
            ex_reg_rt_data<= 32'd0;
            ex_imm_ext    <= 32'd0;
            ex_rs         <= 5'd0;
            ex_rt         <= 5'd0;
            ex_rd         <= 5'd0;
            ex_funct      <= 6'd0;
        end else if (flush) begin
            // Convert into bubble by zeroing control; data don't matter
            ex_reg_dst    <= 1'b0;
            ex_alu_src    <= 1'b0;
            ex_mem_to_reg <= 1'b0;
            ex_reg_write  <= 1'b0;
            ex_mem_read   <= 1'b0;
            ex_mem_write  <= 1'b0;
            ex_branch     <= 1'b0;
            ex_alu_op     <= 2'b00;

            ex_pc_plus4   <= 32'd0;
            ex_reg_rs_data<= 32'd0;
            ex_reg_rt_data<= 32'd0;
            ex_imm_ext    <= 32'd0;
            ex_rs         <= 5'd0;
            ex_rt         <= 5'd0;
            ex_rd         <= 5'd0;
            ex_funct      <= 6'd0;
        end else begin
            ex_reg_dst    <= id_reg_dst;
            ex_alu_src    <= id_alu_src;
            ex_mem_to_reg <= id_mem_to_reg;
            ex_reg_write  <= id_reg_write;
            ex_mem_read   <= id_mem_read;
            ex_mem_write  <= id_mem_write;
            ex_branch     <= id_branch;
            ex_alu_op     <= id_alu_op;

            ex_pc_plus4   <= id_pc_plus4;
            ex_reg_rs_data<= id_reg_rs_data;
            ex_reg_rt_data<= id_reg_rt_data;
            ex_imm_ext    <= id_imm_ext;
            ex_rs         <= id_rs;
            ex_rt         <= id_rt;
            ex_rd         <= id_rd;
            ex_funct      <= id_funct;
        end
    end

endmodule















