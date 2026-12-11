# 5-Stage Pipelined MIPS CPU

32-bit, 5-Stage pipelined MIPS processor implement on an Artix-7 FPGA. Runs a full search motion estimation program, commonly
used in H.264 video encoding. It finds the best matching 4x4 block in 64x64 frame in 131,104 cycles, at a clock period of 
13.4 ns (74.6 MHz), or about 1.76 ms. 

## Supported Instructions
| Type | Instructions |
|---|---|
| Arithmetic / logic | `add`, `sub`, `mul`, `and`, `or`, `xor`, `nor`, `slt`, `sll`, `srl`, `absd` |
| Immediate | `addi`, `andi`, `ori`, `xori`, `slti` |
| Memory | `lw`, `lh`, `lb`, `sw`, `sh`, `sb` |
| Branch | `beq`, `bne`, `blez`, `bgtz`, `bltz`, `bgez` |
| Jump | `j`, `jal`, `jr` |

