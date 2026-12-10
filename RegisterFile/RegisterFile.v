`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Implements a 32x32 Register file, reads on the rising edge of the clock and
// passes through data being read and written in the same cycle to avoid write
// back to instruction decode data hazards
////////////////////////////////////////////////////////////////////////////////

module RegisterFile(ReadRegister1, ReadRegister2, WriteRegister, WriteData, RegWrite, Clk, ReadData1, ReadData2);
	// Inputs
    input [4:0] ReadRegister1;
    input [4:0] ReadRegister2;
    input [4:0] WriteRegister;
    input [31:0] WriteData;
    input RegWrite;
    input Clk;

    // Outputs
    output reg [31:0] ReadData1;
    output reg [31:0] ReadData2;

    // 32 registers, each 32 bits wide
    reg [31:0] registers [0:31];

    // Initialize registers to 0
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1) registers[i] = 32'h0;
        registers[29] = 32'd16380; // Stack pointer
    end

    // Write on the rising edge
    always @(posedge Clk) begin
        if (RegWrite && WriteRegister != 5'b00000) begin
            registers[WriteRegister] <= WriteData;
        end
    end

    // Checks to see if the data being written is also being read in the same cycle, if
    // so it passes it through to avoid WB->ID data hazard
    always @(*) begin
        // Register 0 always contains 0
        if (ReadRegister1 == 5'b00000)
            ReadData1 = 32'b0;
        else if (RegWrite && (WriteRegister == ReadRegister1))
            ReadData1 = WriteData;
        else
            ReadData1 = registers[ReadRegister1];

        if (ReadRegister2 == 5'b00000)
            ReadData2 = 32'b0;
        else if (RegWrite && (WriteRegister == ReadRegister2))
            ReadData2 = WriteData;
        else
            ReadData2 = registers[ReadRegister2];

    end

endmodule
