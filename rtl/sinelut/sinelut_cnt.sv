module sine_261hz_gen #(
    parameter DATAW =8,
    parameter INIT_FILE  = "../../rtl/data/sinelut_256x8.mem",
    parameter LUT_D =256,
    parameter CLK_HZ     = 10_000_000,
    parameter FREQ_HZ    = 261
)(
    input  logic clk,
    input  logic rst,
    output logic [DATAW-1:0] sine_out
);
    localparam DIV = 150; //Decimal F_out = Fs/LUT_D, F_s = F_clk/DIV, DIV = F_clk/(F_out*LUT_D) 
    logic phase_inc;
    cnt #(DIV) counter (.clk(clk),.rst(rst),.out(), .done(phase_inc) );

    logic [DATAW-1:0] sine_lut [0:LUT_D-1];
    initial $readmemh(INIT_FILE, sine_lut);

    logic [$clog2(LUT_D)-1:0] phase_acc;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) phase_acc <= 0;
        else if(phase_inc) phase_acc <= phase_acc + 1;
    end

    assign sine_out = sine_lut[phase_acc];

endmodule