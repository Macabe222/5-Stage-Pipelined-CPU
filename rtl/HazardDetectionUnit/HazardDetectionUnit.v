`timescale 1ns/1ps

////////////////////////////////////////////////////////////////////////////////
// Detects read after write hazards in the instruction decode stage and stalls
// the pipeline if necessary
////////////////////////////////////////////////////////////////////////////////

module HazardDetectionUnit(ID_Instruction, ID_Branch, ID_JumpReg, EX_RegWrite, EX_MemRead, EX_WriteReg, MEM_RegWrite, MEM_WriteReg, MEM_CanForwardToID, UsesRs, UsesRt, Stall);
    input [31:0] ID_Instruction;
    input ID_Branch, ID_JumpReg;
    input EX_RegWrite, EX_MemRead;
    input [4:0] EX_WriteReg;
    input MEM_RegWrite, MEM_CanForwardToID;
    input [4:0] MEM_WriteReg;
    input UsesRs, UsesRt;
    output reg Stall;

    wire [4:0] rs = ID_Instruction[25:21];
    wire [4:0] rt = ID_Instruction[20:16];

    // ID instruction reads a register that EX will write
    wire EX_Dep  = EX_RegWrite && (EX_WriteReg != 5'd0) &&
                   ((UsesRs && rs == EX_WriteReg) || (UsesRt && rt == EX_WriteReg));

    // ID instruction reads a register that MEM will write
    wire MEM_Dep = MEM_RegWrite && (MEM_WriteReg != 5'd0) &&
                   ((UsesRs && rs == MEM_WriteReg) || (UsesRt && rt == MEM_WriteReg));

    // Branches and jr need their operands in ID.
    wire ResolvesInID = ID_Branch || ID_JumpReg;

    always @(*) begin
        Stall = 1'b0;

        // Load-use: lw result isn't ready in time to forward to the next EX
        if (EX_MemRead && EX_Dep)
            Stall = 1'b1;

        // Branch/jr: wait for EX producers and MEM results that cannot be forwarded.
        if (ResolvesInID && (EX_Dep || (MEM_Dep && !MEM_CanForwardToID)))
            Stall = 1'b1;
    end
endmodule
