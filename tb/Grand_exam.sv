`include "Top_of_Everest.sv"

module Alpha_test;

reg clk, reset_n;
integer i; //For debugging purposes
Top_of_the_world Torvalds(.clk(clk), .reset_n(reset_n));


 initial begin
        clk = 1;
        forever #10 clk = ~clk;   // 20ns period
    end

 initial begin
        i = 0;
        forever #20 i = i + 1;   // To know the current instruction to be executed
    end

initial begin

//Register initialization for performing tests
Torvalds.Flick.instr_mem.mem[0] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd1, 4'd1, 4'b0000, 8'd1}; 		//ADD R1, R1, #1. (Imm)
Torvalds.Flick.instr_mem.mem[1] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd0, 4'd0, 4'b0000, 8'd0}; 		//ADD R0, R0, #0. (Imm)
Torvalds.Flick.instr_mem.mem[2] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd0, 4'd7, 4'b0000, 8'b00001111}; 	//ADD R7, R0, 8'b00001111. (Imm)
Torvalds.Flick.instr_mem.mem[3] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd0, 4'd8, 4'b0000, 8'b01010101}; 	//ADD R8, R0, 8'b01010101. (Imm)
Torvalds.Flick.instr_mem.mem[4] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd2, 4'd2, 4'b0000, 8'd5}; 		//ADD R2, R2, #5. (Imm)
Torvalds.Flick.instr_mem.mem[5] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd3, 4'd3, 4'b0000, 8'd32}; 		//ADD R3, R3, #32. (Imm)

//RAW Hazard control test
Torvalds.Flick.instr_mem.mem[6] = {4'b1110, 2'b00, 1'b0, 4'b0100, 1'b0, 4'd3, 4'd4, 8'b00000_00_0, 4'd2}; 	//ADD R4, R3, R2. (reg) (R4 = 10101)

//DP operation test
Torvalds.Flick.instr_mem.mem[7] = {4'b1110, 2'b00, 1'b0, 4'b0010, 1'b0, 4'd7, 4'd10, 8'b00000_00_0, 4'd2}; 	//SUB R10, R7, R8. (R10 = 0101)
Torvalds.Flick.instr_mem.mem[8] = {4'b1110, 2'b00, 1'b0, 4'b0010, 1'b0, 4'd1, 4'd10, 8'b00000_00_0, 4'd2}; 	//SUB R10, R1, R2. (reg) (R10 = -4)
Torvalds.Flick.instr_mem.mem[9] = {4'b1110, 2'b00, 1'b1, 4'b0010, 1'b0, 4'd2, 4'd10, 4'b0000, 8'd3}; 		//SUB R15, R2, R3. (Imm) (R10 = 5 - 3 = 2)

Torvalds.Flick.instr_mem.mem[10] = {4'b1110, 2'b00, 1'b0, 4'b0000, 1'b0, 4'd7, 4'd10, 8'b00000_00_0, 4'd2}; 	//AND R10, R7, R8.
Torvalds.Flick.instr_mem.mem[11] = {4'b1110, 2'b00, 1'b0, 4'b1100, 1'b1, 4'd7, 4'd10, 8'b00000_00_0, 4'd2}; 	//ORS R10, R7, R8.
Torvalds.Flick.instr_mem.mem[12] = {4'b1110, 2'b00, 1'b0, 4'b1110, 1'b0, 4'd7, 4'd10, 8'b00000_00_0, 4'd2}; 	//BIC R10, R7, R8.
Torvalds.Flick.instr_mem.mem[13] = {4'b1110, 2'b00, 1'b0, 4'b0001, 1'b0, 4'd7, 4'd10, 8'b00000_00_0, 4'd2}; 	//EOR R10, R7, R8.
Torvalds.Flick.instr_mem.mem[14] = {4'b1110, 2'b00, 1'b1, 4'b0001, 1'b0, 4'd7, 4'd10, 4'b0000, 8'b00010110}; 	//EOR R10, R7, #22.

//Load and store test
Torvalds.Flick.instr_mem.mem[15] = {4'b1110, 2'b01, 6'b0xxxx0, 4'd2, 4'd3, 4'b0, 8'd3}; //STR R3, [R2, #3]. (store R2 at memory location R2 + #3 = 8 (memory location 8/4 = 2).
Torvalds.Flick.instr_mem.mem[16] = {4'b1110, 2'b01, 6'b0xxxx1, 4'd2, 4'd12, 4'b0, 8'd3}; //LDR R12, [R2, #3].


Torvalds.Flick.instr_mem.mem[17] = {4'b1110, 2'b01, 6'b0xxxx0, 4'd3, 4'd8, 4'b0, 8'd0}; //STR R7, [R3, #0]. (store R2 at memory location 8 = 32/4).
Torvalds.Flick.instr_mem.mem[18] = {4'b1110, 2'b01, 6'b0xxxx1, 4'd3, 4'd12, 4'b0, 8'd0}; //LDR R12, [R3, #0].

//ALU Decoder test cases
Torvalds.Flick.instr_mem.mem[19] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd2, 4'd7, 4'b0000, 8'b00001111}; //ADD R7, R0, 8'b00001111. (Imm)
Torvalds.Flick.instr_mem.mem[20] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd7, 4'd13, 4'b0000, 8'b00000010}; //ADD R8, R0, 8'b01010101. (Imm)
Torvalds.Flick.instr_mem.mem[21] = {4'b1110, 2'b00, 1'b1, 4'b0100, 1'b0, 4'd7, 4'd14, 4'b0000, 8'b10000001}; //ADD R8, R0, 8'b01010101. (Imm)
Torvalds.Flick.instr_mem.mem[22] = {4'b1110, 2'b00, 1'b0, 4'b0100, 1'b0, 4'd7, 4'd14, 8'b0000, 4'd14}; //ADD R8, R0, 8'b01010101. (Imm)


Torvalds.Flick.instr_mem.mem[23] = {4'b1110, 2'b10, 2'b10, 24'd48}; //Branch R10, R5, #32.

//PC Logic test cases
//Torvalds.Darling.rf.rf[10] = {4'b1110, 2'b00, 1'b0, 4'b0100, 1'b0, 4'd5, 4'd15, 8'b00000_00_0, 4'd6}; //ADD R15, R5, R6.


/*
IR_memory[6] = {4'b1110, 2'b00, 1'b1, 4'b0010, 1'b0, 4'd5, 4'd10, 4'b0000, 8'd32}; //ADD R10, R5, #32.
IR_memory[7] = {4'b1110, 2'b00, 1'b1, 4'b0010, 1'b1, 4'd5, 4'd11, 4'b0000, 8'd65}; //Add R11, R5, #65.
IR_memory[8] = {4'b1110, 2'b00, 1'b0, 4'b0100, 1'b0, 4'd10, 4'd13, 8'b00000_00_0, 4'd11}; //Add R13, R10, R11.
IR_memory[9] = {4'b1110, 2'b00, 1'b0, 4'b1110, 1'b1, 4'd5, 4'd10, 8'b00000_00_0, 4'd6}; //SUB R10, R5, R6.
*/
reset_n = 1'b0; #15
reset_n = 1'b1;
end

endmodule
