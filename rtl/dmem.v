//------------------------------------------------------------------------------
// dmem.v
//------------------------------------------------------------------------------
// Purpose:
//   Simple data memory for lw/sw for a MIPS-like core.
//
// Interface:
//   Inputs:
//     - clk
//     - addr[31:0] : byte address
//     - write_en   : write enable
//     - read_en    : read enable (optional; can be tied high)
//     - write_data[31:0]
//   Outputs:
//     - read_data[31:0]
//
// Assumptions:
//   - Byte-addressed externally, word-aligned accesses.
//   - Internally uses word index addr[31:2].
//   - Synchronous write, asynchronous read.
//   - Optionally initialized from DMEM_INIT file if it exists.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module dmem #(
    parameter DMEM_INIT = "programs/data_init.mem",
    parameter DMEM_DEPTH_WORDS = 256
) (
    input  wire        clk,
    input  wire [31:0] addr,
    input  wire        write_en,
    input  wire        read_en,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);

    reg [31:0] mem[0:DMEM_DEPTH_WORDS-1];

    integer i;
    initial begin
        // Default to zero.
        for (i = 0; i < DMEM_DEPTH_WORDS; i = i + 1) begin
            mem[i] = 32'd0;
        end
        // Try to read initialization file; this will silently do nothing
        // if the file does not exist.
        $display("DMEM: attempting to load data init from %s (if present)", DMEM_INIT);
        $readmemh(DMEM_INIT, mem);
    end

    wire [31:0] word_index = addr[31:2];

    always @(posedge clk) begin
        if (write_en) begin
            mem[word_index] <= write_data;
        end
    end

    assign read_data = (read_en) ? mem[word_index] : 32'd0;

endmodule















