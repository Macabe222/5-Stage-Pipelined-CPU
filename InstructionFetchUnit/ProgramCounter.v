`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Stores the current instruction address
////////////////////////////////////////////////////////////////////////////////

module ProgramCounter(Address, PCResult, Reset, Clk, WriteEnable);

	input [31:0] Address;
	input Reset, Clk, WriteEnable;

	output reg [31:0] PCResult;

    always @(posedge Clk or posedge Reset) begin
        if (Reset == 1)begin
            PCResult <= 32'h00000000;
        end
        else if (WriteEnable == 1) begin
            PCResult <= Address;
        end
    end

endmodule
