// SPDX-License-Identifier: SHL-2.1
// SPDX-FileCopyrightText: David Schröder 2026

module shifter #(
    parameter int WIDTH = 8,
    parameter int DEPTH = 4
) (
    input  logic clk_i,
    input  logic [WIDTH-1:0] data_i,
    output logic [WIDTH-1:0] data_o
);

    logic [WIDTH-1:0] data [DEPTH-1:0];

    assign data_o = data[DEPTH-1];

    always_ff @(posedge clk_i) begin
        data[0] <= data_i;
        for (int i = 1; i < DEPTH; i++) begin
            data[i] <= data[i-1];
        end
    end

endmodule
