// SPDX-License-Identifier: SHL-2.1
// SPDX-FileCopyrightText: David Schröder 2026

// we use a 4.28 fixed point representation.
// todo: make this configurable in the future

// this module computes z_{n+1} from z_n and c
// i.e. z_n^2 + c
// it is highly pipelined for maximum frequency

(* use_dsp = "yes" *)
module mandel_stage (
    input  logic clk_i,

    input  logic [31:0] z_re_i,
    input  logic [31:0] z_im_i,
    input  logic [31:0] c_re_i,
    input  logic [31:0] c_im_i,
    output logic [31:0] re_o,
    output logic [31:0] im_o,

    // whether |z_n| > 2 (the *input*)
    output logic        diverges_o
);

    // approach:
    // - compute z_re_i^2, z_im_i^2, z_re_i * z_im_i
    // - sqr_re is z_re_i^2 - z_im_i^2
    // - sqr_im is 2 * z_re_i * z_im_i
    // - re_o is sqr_re + c_re_i
    // - im_o is sqr_im + c_im_i
    // - diverges_o is z_re_i^2 + z_im_i^2 > 4

    localparam int STAGES_IN = 8; // *_re_i, *_im_i
    localparam int STAGES_PARTIAL = 8; // zre_sqr, zim_sqr, zreim
    localparam int STAGES_SQUARE = 8; // sqr_re, sqr_im
    localparam int STAGES_C = STAGES_IN + STAGES_PARTIAL + STAGES_SQUARE;
    localparam int STAGES_NEXT = 8; // re_o, im_o

    logic [31:0] z_re, z_im;
    logic [63:0] zre_sqr, zim_sqr, zreim;
    logic [63:0] zre_sqr_q, zim_sqr_q, zreim_q;
    logic [31:0] sqr_re, sqr_im;
    logic [31:0] sqr_re_q, sqr_im_q;
    logic [31:0] c_re, c_im;
    logic [31:0] re, im;

    logic [35:0] abs_sqr, abs_sqr_q;
    logic        diverges;

    shifter #(32, STAGES_IN     ) shift0_i  (clk_i, z_re_i,   z_re);
    shifter #(32, STAGES_IN     ) shift1_i  (clk_i, z_im_i,   z_im);
    shifter #(64, STAGES_PARTIAL) shift2_i  (clk_i, zre_sqr,  zre_sqr_q);
    shifter #(64, STAGES_PARTIAL) shift3_i  (clk_i, zim_sqr,  zim_sqr_q);
    shifter #(64, STAGES_PARTIAL) shift4_i  (clk_i, zreim,    zreim_q);
    shifter #(32, STAGES_SQUARE ) shift5_i  (clk_i, sqr_re,   sqr_re_q);
    shifter #(32, STAGES_SQUARE ) shift6_i  (clk_i, sqr_im,   sqr_im_q);
    shifter #(32, STAGES_C      ) shift7_i  (clk_i, c_re_i,   c_re);
    shifter #(32, STAGES_C      ) shift8_i  (clk_i, c_im_i,   c_im);
    shifter #(32, STAGES_NEXT   ) shift9_i  (clk_i, re,       re_o);
    shifter #(32, STAGES_NEXT   ) shift10_i (clk_i, im,       im_o);

    shifter #(36, STAGES_SQUARE ) shift11_i (clk_i, abs_sqr,  abs_sqr_q);
    shifter #(1,  STAGES_NEXT   ) shift12_i (clk_i, diverges, diverges_o);

    assign zre_sqr  = $signed(z_re) * $signed(z_re);
    assign zim_sqr  = $signed(z_im) * $signed(z_im);
    assign zreim    = $signed(z_re) * $signed(z_im);
    assign sqr_re   = zre_sqr_q[59:28] - zim_sqr_q[59:28];
    assign sqr_im   = zreim_q[58:27];
    assign re       = sqr_re_q + c_re;
    assign im       = sqr_im_q + c_im;

    assign abs_sqr  = zre_sqr_q[63:28] + zim_sqr_q[63:28];
    assign diverges = abs_sqr_q > 36'h40000000;

endmodule
