module ALU(	input logic [31:0] SrcA, SrcB, [2:0]control,
		input wire reset_n, clk,
		output logic [3:0] flags,[31:0]Result);

// falgs[0] = N, falgs[1] = Z, falgs[2] = C, falgs[3] = V

logic b;
always_comb begin

if (!reset_n) begin
Result = 32'b0;
end else begin
case(control)

3'b000: begin
 {flags[2],Result} = SrcA + SrcB;
flags[3] = (SrcA[31]~^ SrcB[31])& ( SrcA[31] ^ Result[31]);
end

3'b001: begin  
{b,Result} = SrcA - SrcB;
flags[3] = (SrcA[31] ^ SrcB[31])& ( SrcA[31] ^ Result[31]);
flags[2] = ~b;
end

3'b010: begin
 Result = SrcA & SrcB;
flags[3] = 0; flags[2] =0;
end

3'b011: begin
Result = SrcA | SrcB;
flags[3] = 0; flags[2] =0;
end

3'b100:begin		//BIC
Result = SrcA & ~SrcB;
flags[3] = 0; flags[2] =0;
end

3'b101:begin		//EOR
Result = SrcA ^ SrcB;
flags[3] = 0; flags[2] =0;
end

default: begin 
Result = SrcA + SrcB;
flags[3] = (SrcA[31]~^ SrcB[31])& ( SrcA[31] ^ Result[31]);
end
endcase

end

flags[0] = Result[31];
flags[1] = ~|Result;

end
endmodule


module regE(input logic reset_n,E,CLK,[31:0]D [7],output logic [31:0] Q [7] );

always_ff @(posedge CLK or negedge reset_n) begin 

	if(!reset_n)begin
		Q <= '{default: 0};
	end else if(E) begin 
		Q <= D;
	end


end 

endmodule



module MUX2 ( input logic S, clk,[31:0] A, B,output logic[31:0] Y);

//always @ (negedge clk) begin
assign Y = S? B:A ;
//end

endmodule

module MUX3(input logic clk, [1:0]S,[31:0] A, B, C,output logic[31:0] Y);

//always @ (negedge clk) begin
assign Y = S[1]? (S[0]? 'x:C) :(S[0]? B:A) ;
//end

endmodule



module EXCUTE(input wire clk, reset_n, 
input logic ALUSrcE,[1:0]ForwardBE,ForwardAE, [31:0] RD1, RD2, WForward, Ext,[2:0]ALUcontrolE,
input wire [3:0] WA3E,
output logic [31:0] ALUOutM, ALUResultE, WriteDataM, [3:0] ALUFlags, WA3M);

wire [31:0] WA, WB, WC, WriteDataE;

MUX3 muxA(.S(ForwardAE),.A(RD1),.B(WForward),.C(ALUOutM),.Y(WA), .clk(clk));

MUX3 muxB(.S(ForwardBE),.A(RD2),.B(WForward),.C(ALUOutM),.Y(WB), .clk(clk));

MUX2 muxC (.S(ALUSrcE),.A(WB),.B(Ext),.Y(WC), .clk(clk));

ALU alu(.SrcA(WA),.SrcB(WC), .control(ALUcontrolE),.flags(ALUFlags),.Result(ALUResultE) , .reset_n(reset_n), .clk(clk));
//WA is SRCA. WC is SRCB

assign WriteDataE = WB;

				//====================== EX--->MEM Pipeline register ============================//
always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
           	ALUOutM <= 32'b0;
		WriteDataM <= 32'b0;
		WA3M <= 32'b0;
        end else begin
		ALUOutM <= ALUResultE;
		WriteDataM <= WriteDataE;
		WA3M <= WA3E;
        end
    end

endmodule