// SPDX-License-Identifier: SHL-2.1
// SPDX-FileCopyrightText: David Schröder 2026

// mandelbrot core: processes batches of 32 horizontally
// adjacent pixels on one mandel_stage unit

module mandelbrot_core (
    input  logic clk_i,
    input  logic rst_ni,

    input  logic [ 7:0] iters_i,

    input  logic [31:0] cre_base_i,
    input  logic [31:0] cim_base_i,
    input  logic [31:0] cre_incr_i,

    input  logic        host_valid_i,
    output logic        host_ready_o,

    output logic        res_valid_o,
    output logic [ 4:0] res_idx_o,
    output logic [ 7:0] res_divcnt_o
);

    // temporal behavior:
    // host_ready_o is asserted when idle
    // the cycle after host_valid_i is asserted, the
    // computation begins with iteration = 0 and idx_cnt = 0
    // host_valid_i && host_ready_o also resets the diverged
    // mask to zeroes.
    // then idx_cnt always counts from 0 to 31 before
    // iteration is incremented and idx_cnt is reset.
    // in this time, if the mandel stage indicates
    // divergence, divcnts[idx_cnt] is set to the iteration
    // if the diverged bit isn't yet set; it is then set.
    // if iteration equals iters_i, we no longer input into
    // the stage; we assert res_valid_o with the index
    // corresponding to the cycle and divcnt from divcnts
    // or 0 if the diverged bit is not set.

    logic        busy;
    logic [ 7:0] iteration;
    logic [ 4:0] idx_cnt;
    logic [ 7:0] divcnts [31:0];
    logic [31:0] diverged;
    logic [31:0] cre;

    assign host_ready_o = !busy;
    assign res_valid_o  = iteration == iters_i;
    assign res_idx_o    = idx_cnt;
    assign res_divcnt_o = diverged[idx_cnt] ? divcnts[idx_cnt] : '0;

    logic [31:0] zn_re;
    logic [31:0] zn_im;
    logic        diverge;

    mandel_stage mandel_stage_i (
        .clk_i,
        .z_re_i    (iteration == 0 ? '0 : zn_re),
        .z_im_i    (iteration == 0 ? '0 : zn_im),
        .c_re_i    (cre),
        .c_im_i    (cim_base_i),
        .re_o      (zn_re),
        .im_o      (zn_im),
        .diverges_o(diverge)
    );

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (~rst_ni) begin
            busy      <= '0;
            iteration <= '0;
            idx_cnt   <= '0;
            diverged  <= '0;
            cre       <= '0;
        end else begin
            if (busy) begin
                if (idx_cnt == 5'd31) begin
                    idx_cnt   <= '0;
                    iteration <= iteration + 1;
                    cre       <= cre_base_i;
                    if (iteration == iters_i) begin
                        busy <= '0;
                    end
                end else begin
                    idx_cnt <= idx_cnt + 1;
                    cre     <= cre + cre_incr_i;
                end

                if (iteration > 0) begin
                    if (!diverged[idx_cnt] && diverge) begin
                        diverged[idx_cnt] <= '1;
                    end
                end
            end else if (host_valid_i) begin
                busy      <= '1;
                iteration <= '0;
                idx_cnt   <= '0;
                diverged  <= '0;
                cre       <= cre_base_i;
            end
        end
    end

    always_ff @(posedge clk_i) begin
        if (busy && iteration > 0 && !diverged[idx_cnt] && diverge) begin
            divcnts[idx_cnt] <= iteration - 1;
        end
    end

endmodule
