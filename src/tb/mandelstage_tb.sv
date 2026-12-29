// SPDX-License-Identifier: SHL-2.1
// SPDX-FileCopyrightText: David Schröder 2026

module mandelstage_tb;

    logic clk;

    always begin
        clk <= '1;
        #5000;
        clk <= '0;
        #5000;
    end

    logic [31:0] zre, zim, cre, cim, re, im;
    logic        diverge;

    mandel_stage DUT (
        .clk_i(clk),
        .z_re_i(zre),
        .z_im_i(zim),
        .c_re_i(cre),
        .c_im_i(cim),
        .re_o(re),
        .im_o(im),
        .diverges_o(diverge)
    );

    initial begin
        zre <= '0;
        zim <= '0;
        cre <= '0;
        cim <= '0;
        @(posedge clk);
        @(posedge clk);
        cre <= 32'h04200000;

        for (int i = 0; i < 40; i++) begin
            for (int j = 0; j < 31; j++) @(posedge clk);
            #1;
            zre <= re;
            zim <= im;
            @(posedge clk);
            zre <= '0;
            zim <= '0;
        end

        $finish;
    end

endmodule
