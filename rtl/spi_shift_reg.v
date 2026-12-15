`timescale 1ns / 1ps

module spi_shift_reg(
    input wire sys_clk,
    input wire sys_rst_n,
    input wire fall_en,
    input wire rise_en,
    input wire load,
    input wire [15:0] tx_data,
    input wire miso,
    input wire latch_rx,
    output reg mosi,
    output reg [15:0] rx_data
);

    reg [15:0] tx_shift;
    reg [15:0] rx_shift;

    always @(posedge sys_clk)
    begin
        if (!sys_rst_n)
        begin
            tx_shift <= 0;
            rx_shift <= 0;
            rx_data <= 0;
            mosi <= 0;
        end
        else
        begin
            // Load transmit data
            if (load)
                tx_shift <= tx_data;

            // Transmit data MSB first
            else if (fall_en)
            begin
                mosi <= tx_shift[15];
                tx_shift <= {tx_shift[14:0], 1'b0};
            end

            // Receive serial data
            if (rise_en)
                rx_shift <= {rx_shift[14:0], miso};

            // Capture received data
            if (latch_rx)
                rx_data <= rx_shift;
        end
    end

endmodule
