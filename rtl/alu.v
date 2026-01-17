//------------------------------------------------------------------------------
// alu.v
//------------------------------------------------------------------------------
// Purpose:
//   Simple ALU for a tiny MIPS-like core.
//   Supports the subset needed for:
//     - add, sub, and, or, slt
//     - addi, lw, sw, beq (via same operations)
//
// Interface:
//   Inputs:
//     - a, b    : 32-bit operands
//     - alu_op  : 4-bit control selecting operation
//   Outputs:
//     - result  : 32-bit ALU result
//     - zero    : asserted when result == 0 (used by beq)
//
// Assumptions:
//   - All operations are combinational.
//   - SLT uses signed comparison.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_op,
    output reg  [31:0] result,
    output wire        zero
);

    // ALU operation encodings (local to this module).
    // These should match the encodings used by alu_control.v.
    localparam ALU_ADD = 4'b0010;
    localparam ALU_SUB = 4'b0110;
    localparam ALU_AND = 4'b0000;
    localparam ALU_OR  = 4'b0001;
    localparam ALU_SLT = 4'b0111;

    always @(*) begin
        case (alu_op)
            ALU_ADD: result = a + b;
            ALU_SUB: result = a - b;
            ALU_AND: result = a & b;
            ALU_OR : result = a | b;
            ALU_SLT: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            default: result = 32'd0;
        endcase
    end

    assign zero = (result == 32'd0);

endmodule















