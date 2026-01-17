//------------------------------------------------------------------------------
// hazard_unit.v
//------------------------------------------------------------------------------
// Purpose:
//   Simple hazard detection unit for a 5-stage MIPS-like pipeline.
//
//   Handles:
//     - Load-use hazard: stall 1 cycle and insert bubble.
//     - Control hazard for beq: flush IF/ID and ID/EX on taken branch
//       (control for that comes from EX/MEM in the top-level).
//
// Interface:
//   Inputs:
//     - id_rs, id_rt      : source registers in ID stage
//     - ex_rt             : rt register in EX stage (potential load destination)
//     - ex_mem_read       : asserted if EX-stage instruction is a load
//     - branch_taken_ex   : asserted when branch is resolved taken in EX
//   Outputs:
//     - pc_write          : when 0, prevent PC update (stall)
//     - if_id_write       : when 0, hold IF/ID register (stall)
//     - id_ex_flush       : when 1, turn ID/EX into bubble
//     - if_id_flush       : when 1, flush IF/ID (for branch)
//
// Assumptions:
//   - branch_taken_ex is generated in EX/MEM stage logic.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module hazard_unit (
    input  wire [4:0] id_rs,
    input  wire [4:0] id_rt,
    input  wire [4:0] ex_rt,
    input  wire       ex_mem_read,
    input  wire       branch_taken_ex,

    output reg        pc_write,
    output reg        if_id_write,
    output reg        id_ex_flush,
    output reg        if_id_flush
);

    always @(*) begin
        // Defaults: no stall, no flush
        pc_write   = 1'b1;
        if_id_write= 1'b1;
        id_ex_flush= 1'b0;
        if_id_flush= 1'b0;

        // Load-use hazard:
        //   if EX is load and ID uses its destination as a source,
        //   stall PC and IF/ID; insert bubble into ID/EX.
        if (ex_mem_read &&
            ((ex_rt == id_rs) || (ex_rt == id_rt)) &&
            (ex_rt != 5'd0)) begin
            pc_write    = 1'b0;
            if_id_write = 1'b0;
            id_ex_flush = 1'b1;
        end

        // Control hazard: on taken branch, flush IF/ID.
        if (branch_taken_ex) begin
            if_id_flush = 1'b1;
            // Also create a bubble in ID/EX; this will be handled in top-level
            // by asserting id_ex_flush when branch_taken_ex is seen.
        end
    end

endmodule















