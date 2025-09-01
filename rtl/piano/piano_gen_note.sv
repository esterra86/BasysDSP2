module piano_gen_note 
#(
    parameter DATAW =8
)(
    input  logic clk_gen,
    input  logic rst,
    input  logic pressed,
    input  logic [4:0] btn,
    output logic valid,
    output logic [DATAW-1:0] dout
);
localparam NOTE_FILE = "../../rtl/sinelut/notes.mem";
localparam PHASE_W=32;
localparam NOTES_NR =17;

    logic [19:0] steps [0:NOTES_NR];
    logic [PHASE_W-1:0] phase_step;
    logic [$clog2(NOTES_NR)-1:0] addr_steps;
    logic rst_phase;

    initial $readmemh(NOTE_FILE, steps);
    posedge_detector u_det1 ( .rst(rst), .clk(clk_gen), .sig_in(pressed), .out(rst_phase));
    always_comb begin
        addr_steps = pressed ? btn : 0;
        phase_step = {12'h000, steps[addr_steps]};
    end

    always_ff @( posedge clk_gen ) begin
        valid <= pressed;
    end
    sinelut_acc #( .PHASE_W(PHASE_W), .DATAW(DATAW)) 
    u_sine_lut (
        .clk(clk_gen),
        .rst,
        .rst_phase,
        .phase_step,
        .sine_out(dout)
    );

endmodule