`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Increments the current program counter by 4
////////////////////////////////////////////////////////////////////////////////

module PCAdder(PCResult, PCAddResult);

    input [31:0] PCResult;

    output reg [31:0] PCAddResult;

    always @(*) begin
        PCAddResult = PCResult + 32'd4;
    end
endmodule
