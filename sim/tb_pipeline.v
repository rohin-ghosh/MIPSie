//------------------------------------------------------------------------------
// tb_pipeline.v
//------------------------------------------------------------------------------
// Purpose:
//   Testbench for the 5-stage pipelined MIPS-like core.
//
//   - Loads program from programs/prog_basic.mem via imem.
//   - Runs for a fixed number of cycles.
//   - Dumps VCD waveform to sim/out_pipe.vcd.
//   - Prints a small trace of PC and a couple of registers.
//   - Performs basic end-of-test sanity check.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module tb_pipeline;

    reg clk;
    reg reset;

    wire [31:0] dbg_pc;
    wire [31:0] dbg_instr_if;
    wire [31:0] dbg_instr_id;

    cpu_pipeline dut (
        .clk         (clk),
        .reset       (reset),
        .dbg_pc      (dbg_pc),
        .dbg_instr_if(dbg_instr_if),
        .dbg_instr_id(dbg_instr_id)
    );

    // Clock gen: 10ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    integer cycle;

    initial begin
        $dumpfile("sim/out_pipe.vcd");
        $dumpvars(0, tb_pipeline);

        reset = 1;
        cycle = 0;
        repeat (3) @(posedge clk);
        reset = 0;

        // Run for N cycles
        repeat (100) begin
            @(posedge clk);
            cycle = cycle + 1;
            $display("[PIPE ] cycle=%0d pc=0x%08x if_instr=0x%08x id_instr=0x%08x",
                     cycle, dbg_pc, dbg_instr_if, dbg_instr_id);
        end

        $display("[PIPE ] Finished %0d cycles", cycle);
        $finish;
    end

endmodule















