`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Computes all necessary ALU operations for  a RISC architecture
////////////////////////////////////////////////////////////////////////////////

module ALU32Bit(ALUControl, A, B, Shamt, ALUResult, Zero);

	input [3:0] ALUControl; // control bits for ALU operation
    input [4:0] Shamt; // Shift Amount
	input signed [31:0] A, B;	    // inputs

	output reg [31:0] ALUResult;	// answer
	output reg Zero;	    // Zero=1 if ALUResult == 0

    always @(*) begin
        case (ALUControl)
            4'b0000: ALUResult = A + B; // Addition
            4'b0001: ALUResult = A - B; // Subtraction
            4'b0010: ALUResult = A * B; // Multiplication
            4'b0011: ALUResult = A & B; // Bitwise AND
            4'b0100: ALUResult = A | B; // Bitwise OR
            4'b0101: ALUResult = (A < B) ? 32'd1 : 32'd0; // Set on less than
            4'b0110: ALUResult = A ^ B; // Bitwise XOR
            4'b0111: ALUResult = ~(A | B); // Bitwise NOR
            4'b1000: ALUResult = B << Shamt; // Shift left logical
            4'b1001: ALUResult = B >> Shamt; // Shift right logical
            4'b1010: ALUResult = (A > B) ? A - B : B - A; //Absolute difference |A - B|
            default: ALUResult = 0;
        endcase

        Zero = (ALUResult == 32'd0);
    end

endmodule
