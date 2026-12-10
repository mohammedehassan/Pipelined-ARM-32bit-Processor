// ARM32 Pipelined Processor — Fetch Stage
//
// Ports for teammate integration:
//   Inputs  from Hazard Unit : StallF, StallD, FlushD
//   Inputs  from WB stage    : PCSrcW (select), ResultW (branch target)
//   Outputs to Decode stage  : InstrD, PCPlus8D
//
// PCPlus8D carries PC+8 of the instruction now in Decode, which is the
// "architected PC" value that ARM instructions use for branch-target and
// BL return-address calculations.
module fetch_stage (
    input  logic        clk,
    input  logic        reset_n,
    // Hazard unit controls
    input  logic        StallF,     // freeze PC register
    input  logic        StallD,     // freeze IF/ID register
    input  logic        FlushD,     // flush IF/ID register (insert NOP bubble)
    // Execute stage control signal
    input logic BranchTakenE,
    input logic [31:0] ALUResultE,
    // Writeback stage feedback
    input  logic        PCSrcW,     // 0 = sequential, 1 = branch target
    input  logic [31:0] ResultW,    // branch target address
    // Outputs to Decode stage
    output logic [31:0] InstrD,
    output logic [31:0] PCPlus8D
);

    logic [31:0] PCF;
    logic [31:0] PCNextF;
    logic [31:0] PCPlus4F;
    //logic [31:0] PCPlus8F;
    logic [31:0] InstrF;

    logic [31:0] mux_1;

    // ── Next-PC mux ─────────────────────────────────────────────────────────
    // 0: sequential (PCPlus4F)   1: branch target (ResultW)
    mux2F #(.WIDTH(32)) pc_mux (
        .d0  (PCPlus4F),
        .d1  (ResultW),
        .sel (PCSrcW),
        .y   (mux_1)
    );
	

    // ── PC register ─────────────────────────────────────────────────────────
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n)       PCF <= 32'h0;
        else if (!StallF) PCF <= PCNextF;
    end

	//2nd MUX
	always_comb begin
		PCNextF = BranchTakenE? ALUResultE: mux_1;
	end

    // ── Instruction memory ──────────────────────────────────────────────────
    imem instr_mem (
        .addr  (PCF),
        .instr (InstrF)
    );

    // ── PC adders ───────────────────────────────────────────────────────────
    adder add4 (
        .a (PCF),
        .b (32'd4),
        .y (PCPlus4F)
    );

assign PCPlus8D = PCPlus4F;

    // ── IF/ID pipeline register ─────────────────────────────────────────────
    if_id_reg if_id (
        .clk      (clk),
        .reset_n    (reset_n),
        .en       (~StallD),
        .flush    (FlushD),
        .instr_f  (InstrF),
        //.pcplus8_f(PCPlus8F),
        .instr_d  (InstrD)
        //.pcplus8_d(PCPlus8D)
    );

endmodule
