`include "Control_Unit.sv"
`include "Hazard_Unit.sv"
`include "fetch_stage.sv"
`include "decode_stage.sv"
`include "execute_stage.sv"
`include "Memory_Read_Write.sv"
module Top_of_the_world(input wire clk, reset_n);
 
	logic [31:0] InstrD;
    //==========================================================================
    // Decode?stage outputs (to Execute)
    //==========================================================================
    logic [31:0] RD1E, RD2E, ExtImmE;
    logic [3:0]  WA3E;

    //==========================================================================
    // Execute?stage outputs (to Memory)
    //==========================================================================
    logic [31:0] ALUOutM, WriteDataM;
    logic [3:0]  WA3M;
    logic [3:0]  ALUFlagsE;           // N, Z, C, V

    //==========================================================================
    // Memory?stage outputs (to Writeback)
    //==========================================================================
    logic [31:0] ALUOutW, ReadDataW;
    logic [3:0]  WA3W;

    //==========================================================================
    // Control Unit ? instruction fields
    //==========================================================================
    logic [1:0]  OP;
    logic [5:0]  funct;               // I + op + S
    logic [3:0]  Rd;

    assign OP    = InstrD[27:26];
    assign funct = InstrD[25:20];
    assign Rd    = InstrD[15:12];

    // Control outputs ? Decode
    logic [1:0]  RegSrcD;             // 2 bits
    logic [1:0]  ImmSrcD;             // 2 bits

    // Control outputs ? Execute
    logic        ALUSrcE;
    logic [2:0]  ALUControlE;         

    // Control outputs ? Memory
    logic        MemWriteM;

    // Control outputs ? Writeback
    logic        MemToRegW;
    logic        PCSrcW;

    //==========================================================================
    // Hazard Unit signals ? all must be explicitly declared
    //==========================================================================
    logic        StallF, StallD, FlushD, FlushE;
    logic [1:0]  ForwardAE, ForwardBE;   // 2 bits each

    // Source register indices for forwarding detection
    logic [3:0]  RA1D, RA2D;             // 4 bits
    logic [3:0]  RA1E, RA2E;             // 4 bits

    // Control signals needed by Hazard Unit
    logic        RegWriteM;             // in MEM stage
    logic        MemToRegE;             // in EX stage
    logic        PCSrcD, PCSrcE, PCSrcM; // PC source in D/E/M
    logic        BranchTakenE;           // from EX stage

    //==========================================================================
    // Decode?stage pipelined control outputs (D/E register)
    //==========================================================================
  
    logic        RegWriteE, MemWriteE, BranchE;

    //==========================================================================
    // Execute?stage extra outputs needed by Fetch
    //==========================================================================
    logic [31:0] ALUResultE;            // combinational ALU result (for branch target)
	
	//Writeback stage control register
    wire RegWriteW;
				//======================Control Unit===================//
 full_control u_full_control (
        .clk           (clk),
        .reset_n       (reset_n),
	.Flush_E       (FlushE),
        .Cond_D        (InstrD[31:28]),
        .OP            (OP),
        .funct         (funct),
        .Rd            (Rd),
        .ALUFlags      (ALUFlagsE),
        .RegSrc_D      (RegSrcD),
        .ImmSrc_D      (ImmSrcD),
        .RegWrite_W    (RegWriteW),
        .ALUSrc_E      (ALUSrcE),
      	.ALUControl_E  (ALUControlE),
	.BranchTaken_E (BranchTakenE),
        .MemWrite_M    (MemWriteM),
        .MemToReg_W    (MemToRegW),
	.MemToReg_E    (MemToRegE),
        .PCSrc_W       (PCSrcW),

	.PCSrc_D	(PCSrcD),
	.PCSrc_E	(PCSrcE),
	.PCSrc_M	(PCSrcM),
	.RegWrite_E	(RegWriteE),
	.MemWrite_E	(MemWriteE),
	.RegWrite_M	(RegWriteM)
    );

				//======================Hazard Unit===================//
Hazard_Unit Hazel (
        .RegWriteM(RegWriteM), .RegWriteW(RegWriteW), .MemtoRegE(MemToRegE), .reset_n(reset_n),
        .PCSrcD(PCSrcD), .PCSrcE(PCSrcE), .PCSrcM(PCSrcM), .PCSrcW(PCSrcW), .BranchTakenE(BranchTakenE),
        .RA1E(RA1E), .RA2E(RA2E), .WA3M(WA3M), .WA3W(WA3W), .RA1D(RA1D), .RA2D(RA2D), .WA3E(WA3E),
        .ForwardAE(ForwardAE), .ForwardBE(ForwardBE),
        .StallF(StallF), .StallD(StallD), .FlushE(FlushE), .FlushD(FlushD), .clk(clk)
    );
				//======================Fetch stage===================//
    //logic        StallF, StallD, FlushD;
    //logic        PCSrcW;
    logic [31:0] ResultW;
    logic [31:0] PCPlus8D;

    fetch_stage Flick (
        .clk      (clk),
        .reset_n    (reset_n),
        .StallF   (StallF),
        .StallD   (StallD),
        .FlushD   (FlushD),
	.BranchTakenE(BranchTakenE),
	.ALUResultE(ALUResultE),
        .PCSrcW   (PCSrcW),
        .ResultW  (ResultW),
        .InstrD   (InstrD),
        .PCPlus8D (PCPlus8D)
    );
	
			//======================Decode stage===================//
decode_stage Darling (
    // Clock and Reset
    .clk         (clk),
    .reset_n       (reset_n),

    // Forwarding / Flush control from Hazard Unit
    .FlushE      (FlushE),

    // Inputs from Fetch/Decode (F/D) pipeline register
    .InstrD      (InstrD),
    .PCPlus8D    (PCPlus8D),

    // Writeback inputs from MEM/WB stage
    .RegWriteW   (RegWriteW),
    .WA3W        (WA3W),
    .ResultW     (ResultW),

    // Control signals from main Controller (generated in Decode stage)
    /*.PCSrcD      (PCSrcD),
    .RegWriteD   (RegWriteD),
    .MemtoRegD   (MemtoRegD),
    .MemWriteD   (MemWriteD),
    .BranchD     (BranchD),
    .ALUSrcD     (ALUSrcD),
    .ALUControlD (ALUControlD),
    .FlagWriteD  (FlagWriteD),
    .FlagsD      (FlagsD),
    .CondD       (CondD),
*/
    	.RegSrcD     (RegSrcD),
    	.ImmSrcD     (ImmSrcD),

    // Outputs to Execute (D/E) pipeline register
    /*.PCSrcE      (PCSrcE),
    .RegWriteE   (RegWriteE),
    .MemtoRegE   (MemtoRegE),
    .MemWriteE   (MemWriteE),
    .BranchE     (BranchE),
    .ALUSrcE     (ALUSrcE),
    .ALUControlE (ALUControlE),
    .FlagWriteE  (FlagWriteE),
    .FlagsE      (FlagsE),
    .CondE       (CondE),
*/
   	.WA3E        (WA3E),

	.RA1D        (RA1D),
    	.RA2D        (RA2D),

   	.RD1E        (RD1E),
    	.RD2E        (RD2E),
	.RA1E        (RA1E),
    	.RA2E        (RA2E),

    	.ExtImmE     (ExtImmE)
);


				//======================Execute stage===================//

EXCUTE Xavier (
    // Control inputs
	.clk(clk),
	.reset_n(reset_n),
	.WA3E(WA3E),
    .ALUSrcE      (ALUSrcE),
    .ForwardBE    (ForwardBE),
    .ForwardAE    (ForwardAE),

    // Operand inputs (register file outputs / forwarded data)
    .RD1          (RD1E),          // From D/E pipeline register
    .RD2          (RD2E),
    //.MForward     (ALUOutM),      // Forwarded result from MEM stage
    .WForward     (ResultW),      // Forwarded result from WB stage
    .Ext          (ExtImmE),       // Extended immediate from D/E

    // ALU control
    .ALUcontrolE  (ALUControlE),   // From D/E

    // Outputs to Memory stage (E/M pipeline register)
    .ALUOutM   		(ALUOutM),
     .ALUResultE	(ALUResultE),
    .WriteDataM  	(WriteDataM),
    .WA3M		(WA3M),
    	.ALUFlags     	(ALUFlagsE)
	
);

				//======================Memory stage===================//

Memory_Read_Write Mandelbrot (
    // Clock and Reset
    .clk         (clk),
    .reset_n       (reset_n),

    // Control input
    .MemWriteM   (MemWriteM),     // From E/M pipeline register

    // Inputs from E/M pipeline register
    .ALUOutM     (ALUOutM),
    .WriteDataM  (WriteDataM),
    .WA3M        (WA3M),

    // Outputs to M/W pipeline register
    .ALUOutW     (ALUOutW),
    .ReadDataW   (ReadDataW),     // Data read from memory
    .WA3W        (WA3W)
);

				//======================Writeback stage===================//

always_comb begin

	ResultW = MemToRegW? ReadDataW: ALUOutW;

end


endmodule