//------------------------------------------------------------------------------
// if_id.v
//------------------------------------------------------------------------------
// Purpose:
//   IF/ID pipeline register.
//
// Interface:
//   Inputs:
//     - clk, reset
//     - stall      : when 1, hold current contents
//     - flush      : when 1, clear contents to NOP
//     - pc_in      : PC of fetched instruction
//     - instr_in   : fetched instruction
//   Outputs:
//     - pc_out
//     - instr_out
//
// Assumptions:
//   - NOP is encoded as 32'h0000_0000.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module if_id (
    input  wire        clk,
    input  wire        reset,
    input  wire        stall,
    input  wire        flush,
    input  wire [31:0] pc_in,
    input  wire [31:0] instr_in,
    output reg  [31:0] pc_out,
    output reg  [31:0] instr_out
);

    always @(posedge clk) begin
        if (reset || flush) begin
            pc_out    <= 32'd0;
            instr_out <= 32'd0; // NOP
        end else if (!stall) begin
            pc_out    <= pc_in;
            instr_out <= instr_in;
        end
    end

endmodule















