`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.12.2026 11:16:26
// Design Name: 
// Module Name: tb_mux2
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module tb_mux2;

    reg a, b, sel;
    wire y;

    integer i;
    reg expected;

    mux2 dut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    initial begin
        // Apply all eight combinations of the three inputs.
        for (i = 0; i < 8; i = i + 1) begin
            {sel, a, b} = i;
            #10;

            // Independent truth-table check.
            case ({sel, a, b})
                3'b000: expected = 0;
                3'b001: expected = 0;
                3'b010: expected = 1;
                3'b011: expected = 1;
                3'b100: expected = 0;
                3'b101: expected = 1;
                3'b110: expected = 0;
                3'b111: expected = 1;
            endcase

            if (y !== expected) begin
                $display("FAIL: sel=%b a=%b b=%b y=%b expected=%b",
                         sel, a, b, y, expected);
                $fatal(1, "Mux test failed");
            end
        end

        $display("PASS: all 8 input combinations passed");
        $finish;
    end

endmodule