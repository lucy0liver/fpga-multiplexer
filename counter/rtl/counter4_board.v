`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.01.2027 22:08:01
// Design Name: 
// Module Name: counter4_board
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


module counter4_board (
    input  wire       clk,
    input  wire       reset_sw,
    input  wire       enable_sw,
    output wire [3:0] led
);

    // Bring the physical switch signals into the clock domain.
    (* ASYNC_REG = "TRUE" *)
    reg [1:0] reset_sync = 2'b00;

    (* ASYNC_REG = "TRUE" *)
    reg [1:0] enable_sync = 2'b00;

    always @(posedge clk) begin
        reset_sync  <= {reset_sync[0], reset_sw};
        enable_sync <= {enable_sync[0], enable_sw};
    end

    // Count 100 million clock cycles for a one-second interval.
    reg [26:0] timer = 27'd0;

    wire tick;
    assign tick = (timer == 27'd99_999_999);

    always @(posedge clk) begin
        if (reset_sync[1] || !enable_sync[1]) begin
            timer <= 27'd0;
        end
        else if (tick) begin
            timer <= 27'd0;
        end
        else begin
            timer <= timer + 27'd1;
        end
    end

    // Reuse the counter that passed the simulation tests.
    counter4 counter (
        .clk(clk),
        .reset(reset_sync[1]),
        .enable(enable_sync[1] && tick),
        .count(led)
    );

endmodule
