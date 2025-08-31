package grid_param;

    localparam GRID_W = 256;
    localparam GRID_H = 256;
    localparam CELL_SIZE = 10;

    localparam SINE_FILE = "../../rtl/sinelut/sinelut_256x8.mem";
    localparam SINE_DATAW = 8;

    localparam T_STEP_DEFAULT = 10; //10ns
endpackage