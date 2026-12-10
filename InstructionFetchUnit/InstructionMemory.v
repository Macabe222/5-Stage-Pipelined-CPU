`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Implements a 1024 word instruction memory
////////////////////////////////////////////////////////////////////////////////

module InstructionMemory(Address, Instruction);

    input [31:0] Address;       // Input Address

    reg [31:0] Memory [1023:0];
    integer i;

    output reg [31:0] Instruction;    // Instruction at memory location Address

    // Initialize instruction memory
    initial begin
        for (i = 0; i < 1024; i = i + 1) begin
            Memory[i] = 32'd0;
        end
        $readmemh("competition_instruction_memory_fast.mem", Memory);
    end

    always @(*) begin
        Instruction = Memory[Address[11:2]];
    end

endmodule
