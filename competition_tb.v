`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////
// Competition testbench: one 64x64 frame / 4x4 window test.
//
// Shows (in the console and in the waveform):
//   PC          - address being fetched (IF stage)
//   WBPC        - address of the instruction whose result is WriteData
//   WriteData   - value being written back to the register file
//   MinSAD      - current minimum SAD ($s3)
//   V0, V1      - coordinates of the current minimum SAD (row, col)
//
// Cycle count follows the handout:
//   cycles = time the program reaches "exit: j exit" / simulation clock period
//
// Expected result for the competition data: (27, 34), minimum SAD = 14
////////////////////////////////////////////////////////////////////////////////
module competition_tb;

    reg Clk = 1'b0;
    reg Rst = 1'b1;
    wire [31:0] V0, V1, PC, WBPC, WriteData, MinSAD;

    CPU32Bit dut(Clk, Rst, V0, V1, PC, WBPC, WriteData, MinSAD);

    // Clock: half period 5 ns -> simulation clock period 10 ns
    localparam HALF_PERIOD = 6.7;
    localparam PERIOD      = 2 * HALF_PERIOD;
    always #HALF_PERIOD Clk = ~Clk;

    // Address of "exit: j exit" (word 128 of competition_instruction_memory.mem)
    localparam [31:0] EXIT_PC = 32'h00000200;

    // Expected answer
    localparam integer EXP_ROW = 27;
    localparam integer EXP_COL = 34;
    localparam integer EXP_SAD = 14;

    localparam integer MAX_CYCLES = 2000000;

    integer cycle = 0;
    reg [31:0] lastSAD = 32'hFFFFFFFF, lastV0 = 32'hFFFFFFFF, lastV1 = 32'hFFFFFFFF;
    reg done = 1'b0;

    // Hold reset briefly (post-implementation sims also need > 100 ns for global reset)
    initial begin
        $display("---- competition simulation started ----");
        #(11 * PERIOD) Rst = 1'b0;
    end

    always @(posedge Clk) begin
        if (!Rst) cycle = cycle + 1;
    end

    // Print every change of the current minimum SAD or its coordinates
    always @(posedge Clk) begin
        if (!Rst && !done && (MinSAD != lastSAD || V0 != lastV0 || V1 != lastV1)) begin
            $display("[t=%0d ns] minSAD = %0d  (row, col) = (%0d, %0d)  PC = %h  WBPC = %h  WriteData = %0d",
                     $time, MinSAD, V0, V1, PC, WBPC, WriteData);
            lastSAD = MinSAD; lastV0 = V0; lastV1 = V1;
        end
    end

    // Detect "exit: j exit"
    always @(posedge Clk) begin
        if (!Rst && !done && PC == EXIT_PC) begin
            done = 1'b1;
            $display("");
            $display("Reached exit at t = %0d ns", $time);
            $display("Simulation cycles (end time / %0d ns) = %0d", PERIOD, $time / PERIOD);
            $display("Cycles since reset released             = %0d", cycle);
            // let the last write-backs ($v0/$v1) finish before checking
            repeat (6) @(posedge Clk);
            $display("Final: minSAD = %0d  (row, col) = (%0d, %0d)", MinSAD, V0, V1);
            if (V0 == EXP_ROW && V1 == EXP_COL && MinSAD == EXP_SAD)
                $display("---- PASS ----");
            else
                $display("---- FAIL: expected minSAD = %0d at (%0d, %0d) ----", EXP_SAD, EXP_ROW, EXP_COL);
            $finish;
        end
        if (cycle > MAX_CYCLES) begin
            $display("---- TIMEOUT after %0d cycles: minSAD = %0d (row, col) = (%0d, %0d) ----",
                     cycle, MinSAD, V0, V1);
            $finish;
        end
    end

endmodule
