module negedge_detector 
    (
        input logic rst, clk,
        input logic sig_in,
        output logic out
    );

    logic din_prev;

    always_ff @(posedge clk) begin
        if(rst) 
            din_prev <=0;
        else 
            din_prev <= sig_in;
    end

    assign out = din_prev && !sig_in;
endmodule