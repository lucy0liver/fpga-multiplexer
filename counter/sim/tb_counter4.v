`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.01.2027 21:38:59
// Design Name: 
// Module Name: tb_counter4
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

module tb_counter4;

    reg clk;
    reg reset;
    reg enable;
    wire [3:0] count;

    integer i;
    integer checks;

    counter4 dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .count(count)
    );

    // Clock: 5 ns low, 5 ns high.
    initial clk = 0;
    always #5 clk = ~clk;

    // Compare the output with an expected value.
    task check_count;
        input [3:0] expected;
        begin
            checks = checks + 1;

            if (count !== expected) begin
                $display(
                    "FAIL: time=%0t reset=%b enable=%b count=%0d expected=%0d",
                    $time, reset, enable, count, expected
                );
                $fatal(1, "Counter test failed");
            end
        end
    endtask

    // Apply inputs before a rising edge, then check after it.
    task step;
        input rst;
        input en;
        input [3:0] expected;
        begin
            @(negedge clk);
            reset = rst;
            enable = en;

            @(posedge clk);
            #1;
            check_count(expected);
        end
    endtask

    initial begin
        reset = 0;
        enable = 0;
        checks = 0;

        // Establish a known starting value.
        step(1, 0, 0);

        // Disabled: hold zero.
        step(0, 0, 0);

        // Enabled: count upwards.
        step(0, 1, 1);
        step(0, 1, 2);

        // Disabled: hold a non-zero value.
        step(0, 0, 2);
        step(0, 0, 2);

        // Reset must win even when enable is high.
        step(1, 1, 0);
        step(1, 1, 0);

        // Check every value from 1 through 15.
        for (i = 1; i <= 15; i = i + 1) begin
            step(0, 1, i);
        end

        // Check wraparound and continued counting.
        step(0, 1, 0);
        step(0, 1, 1);

        // Synchronous reset must wait for a rising edge.
        @(negedge clk);
        reset = 1;
        enable = 0;
        #1;
        check_count(1);

        @(posedge clk);
        #1;
        check_count(0);

        $display("PASS: all %0d counter checks passed", checks);
        $finish;
    end

endmodule