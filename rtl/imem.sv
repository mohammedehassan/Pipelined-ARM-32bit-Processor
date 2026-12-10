// Instruction memory: 64 words (256 bytes), word-addressed via byte address[7:2]
module imem (
    input  logic [31:0] addr,
    output logic [31:0] instr
);
    logic [31:0] mem [0:63];

    initial begin
        // --- Simple ARM32 test program ---
        mem[0]  = 32'hE3A00005; // MOV R0, #5
        mem[1]  = 32'hE3A01003; // MOV R1, #3
        mem[2]  = 32'hE0802001; // ADD R2, R0, R1   (R2 = 8)
        mem[3]  = 32'hE0403001; // SUB R3, R0, R1   (R3 = 2)
        mem[4]  = 32'hE1A00000; // MOV R0, R0       (NOP)
        mem[5]  = 32'hEAFFFFFE; // B   .             (branch-to-self / loop)
        // rest filled with NOPs
        for (int i = 6; i < 64; i++)
            mem[i] = 32'hE1A00000;
    end

    // word-aligned: byte address bits [7:2] select the word
    assign instr = mem[addr[7:2]];
endmodule
