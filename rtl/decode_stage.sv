// ================================================
// Complete Decode Stage Package (Decode + D/EX Register)
// ================================================

// ================================================
// 1. Decode Stage (Instantiates the pipeline register)
// ================================================
module decode_stage (
    input  logic        clk, 
    input  logic        reset_n,
    input  logic        FlushE,           // From Hazard Unit

    // From F/D
    input  logic [31:0] InstrD,
    input  logic [31:0] PCPlus8D,

    // Writeback signals from MEM/WB
    input  logic        RegWriteW,
    input  logic [3:0]  WA3W,
    input  logic [31:0] ResultW,

   /* // Control signals from Controller
    input  logic        PCSrcD,
    input  logic        RegWriteD,
    input  logic        MemtoRegD,
    input  logic        MemWriteD,
    input  logic        BranchD,
    input  logic        ALUSrcD,
    input  logic [1:0]  ALUControlD,
    input  logic [3:0]  FlagWriteD,
    input  logic [3:0]  FlagsD,
    input  logic [3:0]  CondD,
    
*/

	input  logic [1:0]  RegSrcD,
    	input  logic [1:0]  ImmSrcD,

    // Outputs to Execute Stage
   /* output logic        PCSrcE,
    output logic        RegWriteE,
    output logic        MemtoRegE,
    output logic        MemWriteE,
    output logic        BranchE,
    output logic        ALUSrcE,
    output logic [1:0]  ALUControlE,
    output logic [3:0]  FlagWriteE,
    output logic [3:0]  FlagsE,
    output logic [3:0]  CondE,
*/
    output logic [3:0] RA1D,
    output logic [3:0] RA2D,	
    output logic [3:0] RA1E,
    output logic [3:0] RA2E,

    output logic [3:0]  WA3E,
    output logic [31:0] RD1E,
    output logic [31:0] RD2E,
    output logic [31:0] ExtImmE
);

    // Internal signals
    logic [31:0] RD1D, RD2D;
    logic [31:0] ExtImmD;
    logic [3:0]  WA3D;
    logic [3:0]  RA1, RA2;

    // Register Source Muxes
    mux2  ra1mux (InstrD[19:16], 4'b1111, RegSrcD[0], RA1);
    mux2  ra2mux (InstrD[3:0],   InstrD[15:12], RegSrcD[1], RA2);

    assign WA3D = InstrD[15:12];

	assign RA1D = RA1;
	assign RA2D = RA2;
    // Register File
    regfile rf (
        .clk  (clk),
        .we3  (RegWriteW),
	.reset_n(reset_n),
        .ra1  (RA1),
        .ra2  (RA2),
        .wa3  (WA3W),
        .wd3  (ResultW),
        .r15  (PCPlus8D),
        .rd1  (RD1D),
        .rd2  (RD2D)
    );

    // Immediate Extend
    extend ext (
        .Instr  (InstrD[23:0]),
        .ImmSrc (ImmSrcD),
        .ExtImm (ExtImmD)
    );

    // Instantiate Decode ? Execute Pipeline Register
    decode_execution_reg id_ex (
        .clk            (clk),
        .reset_n          (reset_n),
        .FlushE         (FlushE),

        /*.PCSrcD         (PCSrcD),
        .RegWriteD      (RegWriteD),
        .MemtoRegD      (MemtoRegD),
        .MemWriteD      (MemWriteD),
        .BranchD        (BranchD),
        .ALUSrcD        (ALUSrcD),
        .ALUControlD    (ALUControlD),
        .FlagWriteD     (FlagWriteD),
        .FlagsD         (FlagsD),
        .CondD          (CondD),*/

        .WA3D           (WA3D),

 	.RD1D           (RD1D),
        .RD2D           (RD2D),
	.RA1D		(RA1),
	.RA2D		(RA2),
       
        .ExtImmD        (ExtImmD),

/*
        .PCSrcE         (PCSrcE),
        .RegWriteE      (RegWriteE),
        .MemtoRegE      (MemtoRegE),
        .MemWriteE      (MemWriteE),
        .BranchE        (BranchE),
        .ALUSrcE        (ALUSrcE),
        .ALUControlE    (ALUControlE),
        .FlagWriteE     (FlagWriteE),
        .FlagsE         (FlagsE),
        .CondE          (CondE),
*/
        .WA3E           (WA3E),

	.RD1E           (RD1E),
        .RD2E           (RD2E),
	.RA1E		(RA1E),
	.RA2E		(RA2E),
        
        .ExtImmE        (ExtImmE)
    );

endmodule


// ================================================
// 2. Decode / Execute Pipeline Register (D/EX)
// ================================================
module decode_execution_reg (
    input  logic        clk, 
    input  logic        reset_n, 
    input  logic        FlushE,

/*
    // Control from Decode
    input  logic        PCSrcD,
    input  logic        RegWriteD,
    input  logic        MemtoRegD,
    input  logic        MemWriteD,
    input  logic        BranchD,
    input  logic        ALUSrcD,
    input  logic [1:0]  ALUControlD,
    input  logic [3:0]  FlagWriteD,
    input  logic [3:0]  FlagsD,
    input  logic [3:0]  CondD,
*/
    // Datapath from Decode
    input  logic [3:0]  WA3D,
    
    input  logic [31:0] ExtImmD,

    
    input  logic [31:0] RD1D,
    input  logic [31:0] RD2D,
    input  logic [3:0] RA1D,
    input  logic [3:0] RA2D,
/*
    // Outputs to Execute
    output logic        PCSrcE,
    output logic        RegWriteE,
    output logic        MemtoRegE,
    output logic        MemWriteE,
    output logic        BranchE,
    output logic        ALUSrcE,
    output logic [1:0]  ALUControlE,
    output logic [3:0]  FlagWriteE,
    output logic [3:0]  FlagsE,
    output logic [3:0]  CondE,
*/
    output logic [3:0]  WA3E,
    output logic [31:0] RD1E,
    output logic [31:0] RD2E,

    output logic [3:0] RA1E,
    output logic [3:0] RA2E,

    output logic [31:0] ExtImmE
);

    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n || FlushE) begin
           /* PCSrcE      <= 1'b0;
            RegWriteE   <= 1'b0;
            MemtoRegE   <= 1'b0;
            MemWriteE   <= 1'b0;
            BranchE     <= 1'b0;
            ALUSrcE     <= 1'b0;
            ALUControlE <= 2'b00;
            FlagWriteE  <= 4'b0000;
            FlagsE      <= 4'b0000;
            CondE       <= 4'b0000;
*/
            WA3E        <= 4'b0000;

            RD1E        <= 32'b0;
            RD2E        <= 32'b0;
	    RA1E	<= 4'b0;
	    RA2E	<= 4'b0;

            ExtImmE     <= 32'b0;
        end else begin
/*            PCSrcE      <= PCSrcD;
            RegWriteE   <= RegWriteD;
            MemtoRegE   <= MemtoRegD;
            MemWriteE   <= MemWriteD;
            BranchE     <= BranchD;
            ALUSrcE     <= ALUSrcD;
            ALUControlE <= ALUControlD;
            FlagWriteE  <= FlagWriteD;
            FlagsE      <= FlagsD;
            CondE       <= CondD;
*/
            WA3E        <= WA3D;
            RD1E        <= RD1D;
            RD2E        <= RD2D;
	    RA1E	<= RA1D;
	    RA2E	<= RA2D;
            ExtImmE     <= ExtImmD;
        end
    end
endmodule











// ================================================
// 3. mux2 (Parameterized)
// ================================================
module mux2 (
    input  logic [3:0] d0, d1,
    input  logic             s,
    output logic [3:0] y
);
    assign y = s ? d1 : d0;
endmodule


// ================================================
// 4. regfile
// ================================================
module regfile(
    input  logic        clk, reset_n,
    input  logic        we3,
    input  logic [3:0]  ra1, ra2, wa3,
    input  logic [31:0] wd3, r15,
    output logic [31:0] rd1, rd2
);
    logic [31:0] rf[0:15];
	
always_ff @(posedge clk or negedge reset_n) begin
	if(!reset_n) begin
		for(int i = 0; i<16; i = i + 1) begin
			rf[i] = 32'b0;
		end
	end else if (we3) begin
		 rf[wa3] <= wd3;
	end
end
    assign rd1 = (ra1 == 4'b1111) ? r15 : rf[ra1];
    assign rd2 = (ra2 == 4'b1111) ? r15 : rf[ra2];
endmodule


// ================================================
// 5. extend
// ================================================
module extend(
    input  logic [23:0] Instr,
    input  logic [1:0]  ImmSrc,
    output logic [31:0] ExtImm
);
    always_comb
        case(ImmSrc)
            2'b00: ExtImm = {24'b0, Instr[7:0]};
            2'b01: ExtImm = {20'b0, Instr[11:0]};
            2'b10: ExtImm = {{6{Instr[23]}}, Instr[23:0], 2'b00};
            default: ExtImm = 32'bx;
        endcase
endmodule
