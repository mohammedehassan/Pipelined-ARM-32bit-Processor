// IF/ID pipeline register (Fetch → Decode)
// Flush has priority over stall: flush inserts a NOP bubble even when stalled.
module if_id_reg (
    input  logic        clk, reset_n,
    input  logic        en,       // ~StallD  — 1: update, 0: hold
    input  logic        flush,    // FlushD   — 1: insert NOP bubble
    input  logic [31:0] instr_f,
    //input  logic [31:0] pcplus8_f,
    output logic [31:0] instr_d
    //output logic [31:0] pcplus8_d
);
    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n | flush) begin
            instr_d   <= 32'h0;
         //   pcplus8_d <= 32'h0;
        end else if (en) begin
            instr_d   <= instr_f;
          //  pcplus8_d <= pcplus8_f;
        end
        // else: hold (StallD asserted, no flush)
    end
endmodule
