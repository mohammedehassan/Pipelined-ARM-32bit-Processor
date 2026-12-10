module Data_Memory_4KB(
input logic clk, WE, reset_n,
input logic [31:0] A, WD,
output logic [31:0] RD
);

logic [31:0] RAM[0:1023];

assign RD = RAM[A[11:2]];
 
always_ff @(posedge clk or negedge reset_n) begin
if(!reset_n) begin
		for(int i = 0; i<1024; i = i + 1) begin
			RAM[i] = 32'b0;
		end
	end else if (WE) RAM[A[11:2]] <= WD;
end

endmodule

module Memory_Read_Write(
input logic clk,reset_n, MemWriteM,
input logic [31:0] ALUOutM, WriteDataM,
input logic [3:0] WA3M,
output logic [31:0] ALUOutW,ReadDataW,
output logic [3:0] WA3W
);

logic [31:0] ReadDataM;

Data_Memory_4KB dmem(
        .clk(clk),
        .WE(MemWriteM),
	.reset_n(reset_n),
        .A(ALUOutM),
        .WD(WriteDataM),
        .RD(ReadDataM)
    );


always_ff @(posedge clk or negedge reset_n) begin
if (!reset_n) begin
ReadDataW <= 32'b0;
ALUOutW   <= 32'b0;
WA3W      <= 4'b0;
end else begin
ReadDataW <= ReadDataM;
ALUOutW   <= ALUOutM;
WA3W      <= WA3M;
end
end
endmodule
