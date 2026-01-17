//------------------------------------------------------------------------------
// ex_mem.v
//------------------------------------------------------------------------------
// Purpose:
//   EX/MEM pipeline register.
//
//   Carries ALU results, branch outcome, and control signals from EX to MEM.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module ex_mem (
    input  wire        clk,
    input  wire        reset,

    // Control from EX
    input  wire        ex_mem_to_reg,
    input  wire        ex_reg_write,
    input  wire        ex_mem_read,
    input  wire        ex_mem_write,
    input  wire        ex_branch,

    // Data from EX
    input  wire [31:0] ex_pc_branch,
    input  wire        ex_zero,
    input  wire [31:0] ex_alu_result,
    input  wire [31:0] ex_reg_rt_data,
    input  wire [4:0]  ex_write_reg,

    // Latched control to MEM
    output reg         mem_mem_to_reg,
    output reg         mem_reg_write,
    output reg         mem_mem_read,
    output reg         mem_mem_write,
    output reg         mem_branch,

    // Latched data to MEM
    output reg  [31:0] mem_pc_branch,
    output reg         mem_zero,
    output reg  [31:0] mem_alu_result,
    output reg  [31:0] mem_reg_rt_data,
    output reg  [4:0]  mem_write_reg
);

    always @(posedge clk) begin
        if (reset) begin
            mem_mem_to_reg <= 1'b0;
            mem_reg_write  <= 1'b0;
            mem_mem_read   <= 1'b0;
            mem_mem_write  <= 1'b0;
            mem_branch     <= 1'b0;

            mem_pc_branch  <= 32'd0;
            mem_zero       <= 1'b0;
            mem_alu_result <= 32'd0;
            mem_reg_rt_data<= 32'd0;
            mem_write_reg  <= 5'd0;
        end else begin
            mem_mem_to_reg <= ex_mem_to_reg;
            mem_reg_write  <= ex_reg_write;
            mem_mem_read   <= ex_mem_read;
            mem_mem_write  <= ex_mem_write;
            mem_branch     <= ex_branch;

            mem_pc_branch  <= ex_pc_branch;
            mem_zero       <= ex_zero;
            mem_alu_result <= ex_alu_result;
            mem_reg_rt_data<= ex_reg_rt_data;
            mem_write_reg  <= ex_write_reg;
        end
    end

endmodule















