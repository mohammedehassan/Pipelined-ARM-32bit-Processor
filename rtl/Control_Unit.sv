module full_control(
			input wire clk, reset_n,

			//Hazard_Unit input
			input wire Flush_E,
			//Decode stage inputs
			input 	wire [3:0] Cond_D,	// bits 31:28
				wire [1:0] OP, 		// bits 27:26
				wire [5:0] funct,	// bits 25:20
				wire [3:0] Rd, 		// bits 15:12
			//Execute stage inputs
				wire [3:0] ALUFlags,	//From the execute stage
				
			//Decode stage outputs
			output 	reg [1:0] RegSrc_D,
				reg [1:0] ImmSrc_D,
				reg  	  RegWrite_W,
				reg PCSrc_D,
			//Execute stage outptus
				reg 	ALUSrc_E,
				reg [2:0] ALUControl_E,
				wire BranchTaken_E,

				reg PCSrc_E,
				reg MemWrite_E,
				reg RegWrite_E,
				reg MemToReg_E,
			//Memory stage outputs
				reg MemWrite_M,
				reg PCSrc_M,
				reg RegWrite_M,
			//WriteBack stage outputs
				reg MemToReg_W,

			//Fetch stage outputs
				reg PCSrc_W
				
			);

			//==============Register declaration===============//
// Decode stage (D)

reg RegWrite_D;
reg MemToReg_D;
reg MemWrite_D;
reg [2:0] ALUControl_D;   
reg Branch_D;
reg ALUSrc_D;
reg [1:0] FlagWrite_D;		// Bit 1 updates flags N and Z, bit 0 updates flags C and V.
//reg [1:0] ImmSrc_D;       

// Execute stage (E)
//reg [2:0] ALUControl_E;
reg Branch_E;
//reg ALUSrc_E;
reg [1:0] FlagWrite_E;
reg [3:0] Cond_E;
reg [3:0] Flags_E;        // NZCV flags

// Memory stage (M)
reg MemToReg_M;
//reg MemWrite_M;

// Writeback stage (W)
//reg PCSrc_W;
//reg RegWrite_W;
//reg MemtoReg_W;


					//==============Decoder Logic===============//

//1. ============== Main Decoder Logic
reg ALUOP;
always_comb begin


casex({OP, funct[5], funct[0]})

	4'b00_0_x: begin	//DP Reg
RegWrite_D 	= 1'b1;
MemWrite_D 	= 1'b0;
MemToReg_D 	= 1'b0;

ALUSrc_D 	= 1'b0;
ImmSrc_D 	= 2'bxx;
RegSrc_D 	= 2'b00;
ALUOP 		= 1'b1;

Branch_D	= 1'b0;
	end

4'b00_1_x: begin		//DP Immediate
RegWrite_D 	= 1'b1;
MemWrite_D 	= 1'b0;
MemToReg_D 	= 1'b0;

ALUSrc_D 	= 1'b1;
ImmSrc_D 	= 2'b00;
RegSrc_D 	= 2'b00;	//RegSrc_D 	= 2'bx0; We used 0 instead of Don't care to avoid glitches.
ALUOP 		= 1'b1;

Branch_D	= 1'b0;
	end

4'b01_x_1: begin 	//LDR //OP bits then I_bar and L bits
RegWrite_D 	= 1'b1;
MemWrite_D 	= 1'b0;
MemToReg_D 	= 1'b1;

ALUSrc_D 	= 1'b1;
ImmSrc_D 	= 2'b01;
RegSrc_D 	= 2'b00;	//RegSrc_D 	= 2'bx0; We used 0 instead of Don't care to avoid glitches.
ALUOP 		= 1'b0;

Branch_D	= 1'b0;
	end

4'b01_x_0: begin 	//STR //OP bits then I_bar and L bits
RegWrite_D 	= 1'b0;
MemWrite_D 	= 1'b1;
MemToReg_D 	= 1'bx;

ALUSrc_D 	= 1'b1;
ImmSrc_D 	= 2'b01;
RegSrc_D 	= 2'b10;
ALUOP 		= 1'b0;

Branch_D	=1'b0;
	end

4'b10_x_x: begin 	//Branch //OP bits then I_bar and L bits
RegWrite_D 	= 1'b0;
MemWrite_D 	= 1'b0;
MemToReg_D 	= 1'b0;

ALUSrc_D 	= 1'b1;
ImmSrc_D 	= 2'b10;
RegSrc_D 	= 2'b01;	//RegSrc_D 	= 2'bx0; We used 0 instead of Don't care to avoid glitches.
ALUOP 		= 1'b0;

Branch_D	= 1'b1;
	end


default: begin
RegWrite_D 	= 1'bz;
MemWrite_D 	= 1'bz;
MemToReg_D 	= 1'bz;

ALUSrc_D 	= 1'bz;
ImmSrc_D 	= 2'bzz;
RegSrc_D 	= 2'bzz;
ALUOP 		= 1'bz;
end

endcase

end

//2. ============== ALU Decoder Logic
always_comb begin

if (ALUOP == 1'b1) begin

case(funct[4:0])

5'b0100_0:	begin	//ADD //NO Flag updates
ALUControl_D = 	3'b000;   
FlagWrite_D = 	2'b00;
end

5'b0100_1:	begin	//ADD //WITH Flag updates
ALUControl_D = 	3'b000;   
FlagWrite_D = 	2'b11;
end

5'b0010_0:	begin	//SUB //NO Flag updates
ALUControl_D = 	3'b001;   
FlagWrite_D = 	2'b00;
end

5'b0010_1:	begin	//SUB //WITH Flag updates
ALUControl_D = 	3'b001;   
FlagWrite_D = 	2'b11;
end

5'b0000_0:	begin	//AND //NO Flag updates
ALUControl_D = 	3'b010;   
FlagWrite_D = 	2'b00;
end

5'b0000_1:	begin	//AND //WITH Flag updates
ALUControl_D = 	3'b010;   
FlagWrite_D = 	2'b10;
end

5'b1100_0:	begin	//ORR //NO Flag updates
ALUControl_D = 	3'b011;   
FlagWrite_D = 	2'b00;
end

5'b1100_1:	begin	//ORR //WITH Flag updates
ALUControl_D = 	3'b011;   
FlagWrite_D = 	2'b10;
end

5'b1110_0:	begin	//BIC //NO Flag updates
ALUControl_D = 	3'b100;   
FlagWrite_D = 	2'b00;
end

5'b1110_1:	begin	//BIC //WITH Flag updates
ALUControl_D = 	3'b100;   
FlagWrite_D = 	2'b11;
end

5'b0001_0:	begin	//EOR //NO Flag updates
ALUControl_D = 	3'b101;   
FlagWrite_D = 	2'b00;
end

5'b0001_1:	begin	//EOR //WITH Flag updates
ALUControl_D = 	3'b101;   
FlagWrite_D = 	2'b10;
end

default: begin
ALUControl_D = 	3'b000;   
FlagWrite_D = 	2'b00;
end

endcase

end else begin		//For non-DP instructions, the ALU only adds operands and doesn't update flags.

ALUControl_D = 	3'b000;   
FlagWrite_D = 	2'b00;

end



end


//3. ============== PC (Branch) logic Decoder Logic

always_comb begin

	if ((Rd== 4'b1111) && (RegWrite_D == 1'b1)) begin	//If we will write to the PC register directly.
		PCSrc_D = 1'b1;
	end else if (Branch_D == 1'b1) begin			//If there's a Branch or Branch & Link instruction.
		PCSrc_D = 1'b1;
	end else begin
		PCSrc_D = 1'b0; //To make the next PC = PC + 4;	end
	
	end
end

//==============Pipeline Register Declaration

// D ? E pipeline register
always @(posedge clk or negedge reset_n) begin
    if (!reset_n  || Flush_E) begin
        PCSrc_E     	<= 1'b0;
        RegWrite_E  	<= 1'b0;
        MemToReg_E  	<= 1'b0;
        MemWrite_E  	<= 1'b0;
        ALUControl_E 	<= 1'b0;   
	Branch_E 	<= 1'b0;
	ALUSrc_E 	<= 1'b0;
	FlagWrite_E 	<= 1'b0;
        Cond_E      	<= 4'b0;
	Flags_E 	<= 4'b0;
        // Flags_E is generated in Execute, not from D
    end
    else begin
        PCSrc_E     	<= PCSrc_D;
        RegWrite_E  	<= RegWrite_D;
        MemToReg_E  	<= MemToReg_D;
        MemWrite_E  	<= MemWrite_D;
        ALUControl_E 	<= ALUControl_D;   
	Branch_E 	<= Branch_D;
	ALUSrc_E 	<= ALUSrc_D;
        FlagWrite_E 	<= FlagWrite_D;
        Cond_E     	<= Cond_D;
	Flags_E 	<= Flags_E;
    end
end



						//==============Execute stage=================//

//////Conditional Logic
//reg [3:0] Flags_E;		//the CPSR register
reg CondEx;

always @ (posedge clk) begin

//CPSR update logic
	if(FlagWrite_E[1]) begin		//N and Z flag update (updated on their own only if the instruction is logical.
		Flags_E[3:2] <= ALUFlags[3:2];
	end
	if(FlagWrite_E[0]) begin		//C and V flag update.
		Flags_E[1:0] <= ALUFlags[1:0];
	end
//Logic for execution of RegWrite, MemWrite and Branch instructions
end

always_comb begin
if ((Cond_E&4'b1110)==4'b1110) begin
	CondEx = 1'b1;
end else if ((Cond_E&Flags_E) == Cond_E) begin
	CondEx = 1'b1;
end else begin
	CondEx = 1'b0;
end


end

//BranchTaken sent to Fetch stage
assign BranchTaken_E = CondEx&Branch_E;


// E ? M pipeline register
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        PCSrc_M     <= 0;
        RegWrite_M  <= 0;
        MemToReg_M  <= 0;
	MemWrite_M   <= 0;
    end 
    else begin
        PCSrc_M     <= PCSrc_E&CondEx;
        RegWrite_M  <= RegWrite_E&CondEx;
        MemToReg_M  <= MemToReg_E&CondEx;
	MemWrite_M   <= MemWrite_E&CondEx;
    end
end






// M ? W pipeline register
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        PCSrc_W     <= 0;
        RegWrite_W  <= 0;
        MemToReg_W  <= 0;
  
    end
    else begin
        PCSrc_W     <= PCSrc_M;
        RegWrite_W  <= RegWrite_M;
        MemToReg_W  <= MemToReg_M;
    
    end
end
endmodule
