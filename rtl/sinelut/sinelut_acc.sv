module sinelut_acc #(
    parameter PHASE_W=32,
    parameter DATAW =8,
    parameter INIT_FILE  = "../../rtl/sinelut/sinelut_256x8.mem",
    parameter LUT_D =256,
    parameter CLK_HZ     = 10_000_000,
    parameter FREQ_HZ    = 261
)(
    input  logic clk,
    input  logic rst,
    input logic rst_phase,
    input  logic [PHASE_W-1:0] phase_step, // phase increment
    output logic [DATAW-1:0] sine_out
);
     //Fout = PH_STEP*Fclk / 2^PHASE_W, PH_STEP = Fout*2^PHASE_W/Fclk

    logic [DATAW-1:0] sine_lut [0:LUT_D-1];
    logic [7:0] lut_addr;
    initial $readmemh(INIT_FILE, sine_lut);

    logic [PHASE_W-1:0] phase_acc;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) phase_acc <= 0;
        else if (rst_phase) phase_acc <= 0;
        else phase_acc <= phase_acc + phase_step;
    end

    assign lut_addr  = phase_acc[31:24];  // top 8 bits → 256-entry LUT
    assign sine_out = sine_lut[lut_addr];

endmodule