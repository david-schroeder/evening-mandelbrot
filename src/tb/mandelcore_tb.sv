// SPDX-License-Identifier: SHL-2.1
// SPDX-FileCopyrightText: David Schröder 2026

module mandelcore_tb;

    logic clk, rstn;

    always begin
        clk <= '1;
        #5000;
        clk <= '0;
        #5000;
    end

    logic [31:0] cre_base, cim_base, cre_incr;
    logic host_valid, host_ready, res_valid;
    logic [4:0] res_idx;
    logic [7:0] res_divcnt;

    mandelbrot_core DUT (
        .clk_i       (clk),
        .rst_ni      (rstn),
        .iters_i     (8'd42),
        .cre_base_i  (cre_base),
        .cim_base_i  (cim_base),
        .cre_incr_i  (cre_incr),
        .host_valid_i(host_valid),
        .host_ready_o(host_ready),
        .res_valid_o (res_valid),
        .res_idx_o   (res_idx),
        .res_divcnt_o(res_divcnt)
    );

    initial begin
        rstn       <= '0;
        cre_base   <= '0;
        cim_base   <= '0;
        cre_incr   <= '0;
        host_valid <= '0;
        @(posedge clk);
        @(posedge clk);
        rstn <= '1;
        @(posedge clk);

        while (!host_ready) @(posedge clk);
        
        // c0 ~= -0.75 + 0.6i, incr ~= 0.045
        // precise: -0.75 + 0.59375i, incr = 0.046875
        cre_base   <= 32'hF4000000;
        cim_base   <= 32'h09800000;
        cre_incr   <= 32'h00C00000;
        host_valid <= '1;
        @(posedge clk);
        host_valid <= '0;
        @(posedge clk);

        while (!host_ready) @(posedge clk);

        @(posedge clk);
        $finish;
    end

endmodule
