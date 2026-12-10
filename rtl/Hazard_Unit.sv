module Hazard_Unit(
input reset_n, clk,
input logic RegWriteM, RegWriteW, MemtoRegE, PCSrcD,PCSrcE, PCSrcM,PCSrcW,BranchTakenE,
input logic [3:0] RA1E , RA2E, WA3M, WA3W, RA1D , RA2D, WA3E,
output logic [1:0] ForwardAE, ForwardBE, 
output logic StallF, StallD, FlushE, FlushD
);

logic PCWrPendingF;
// Data Forwrarding

assign ForwardAE = (RegWriteM & (RA1E == WA3M))?2'b10:(RegWriteW & (RA1E == WA3W))?2'b01: 2'b00;

assign ForwardBE = (RegWriteM & (RA2E == WA3M))?2'b10:(RegWriteW & (RA2E == WA3W))?2'b01: 2'b00;
// Stalling Logic 
assign PCWrPendingF = (PCSrcD|PCSrcE |PCSrcM);

assign StallD = (MemtoRegE & ((RA1D == WA3E)|(RA2D==WA3E)));
assign StallF = MemtoRegE & ((RA1D == WA3E)|(RA2D==WA3E)) | PCWrPendingF;
assign FlushE = MemtoRegE & ((RA1D == WA3E)|(RA2D==WA3E)) | BranchTakenE;
assign FlushD = PCWrPendingF | PCSrcW | BranchTakenE;
endmodule 




module tesrbench_hazard_unit();
logic       RegWriteM, RegWriteW, MemtoRegE, PCSrcD, PCSrcE, PCSrcM, PCSrcW, BranchTakenE;
logic [3:0] RA1E, RA2E, WA3M, WA3W, RA1D, RA2D, WA3E;
logic [1:0] ForwardAE, ForwardBE;
logic       StallF, StallD, FlushE, FlushD;

Hazard_Unit dut (
        .RegWriteM(RegWriteM), .RegWriteW(RegWriteW), .MemtoRegE(MemtoRegE),
        .PCSrcD(PCSrcD), .PCSrcE(PCSrcE), .PCSrcM(PCSrcM), .PCSrcW(PCSrcW), .BranchTakenE(BranchTakenE),
        .RA1E(RA1E), .RA2E(RA2E), .WA3M(WA3M), .WA3W(WA3W), .RA1D(RA1D), .RA2D(RA2D), .WA3E(WA3E),
        .ForwardAE(ForwardAE), .ForwardBE(ForwardBE),
        .StallF(StallF), .StallD(StallD), .FlushE(FlushE), .FlushD(FlushD)
    );

logic [43:0] testvectors [0:49999]; 
logic [7:0]  expected_outputs;
integer i, errors;
   
initial begin
$readmemb("vectors.tv", testvectors);
errors = 0;
$display("---------------------------------------------------------");
        for (i = 0; i < 50000; i = i + 1) begin
            {RegWriteM, RegWriteW, MemtoRegE, PCSrcD, PCSrcE, PCSrcM, PCSrcW, BranchTakenE, 
             RA1E, RA2E, WA3M, WA3W, RA1D, RA2D, WA3E} = testvectors[i][43:8];
            expected_outputs = testvectors[i][7:0];
            #10
            if ({ForwardAE, ForwardBE, StallF, StallD, FlushE, FlushD} !== expected_outputs) begin
                $display("ERROR at vector %0d!", i+1);
                $display("  Expected: %b", expected_outputs);
                $display("  Got     : %b_%b_%b_%b_%b_%b", ForwardAE, ForwardBE, StallF, StallD, FlushE, FlushD);
                errors = errors + 1;
            end
         end
        $display("---------------------------------------------------------");
        if (errors == 0) begin
            $display("SUCCESS: All vectors passed perfectly!");
        end else begin
            $display("FAILED: %0d errors found.", errors);
        end
        $display("---------------------------------------------------------"); 
    end
endmodule
