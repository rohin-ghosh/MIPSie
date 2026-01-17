`timescale 1ns/1ps

module imem #(
    parameter IMEM_INIT = "programs/prog_basic.mem",
    parameter IMEM_DEPTH_WORDS = 256
) (
    input  wire [31:0] addr,
    output wire [31:0] instr
);

    // IMPORTANT: this must exist BEFORE the initial block
    reg [31:0] mem [0:IMEM_DEPTH_WORDS-1];
    integer i;

    initial begin
        // Default to NOPs so out-of-range fetch doesn't become X
        for (i = 0; i < IMEM_DEPTH_WORDS; i = i + 1) begin
            mem[i] = 32'h00000000;
        end

        $display("IMEM: loading program from %s", IMEM_INIT);
        $readmemh(IMEM_INIT, mem);
    end

    wire [31:0] word_index = addr[31:2];
    assign instr = mem[word_index];

endmodule
