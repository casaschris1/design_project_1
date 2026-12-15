`timescale 1ns / 1ps

module tb_spi_clk_div;

    reg sys_clk;
    reg sys_rst_n;
    reg [7:0] clk_div;
    reg en;

    wire fall_en;
    wire rise_en;

    spi_clk_div dut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .clk_div(clk_div),
        .en(en),
        .fall_en(fall_en),
        .rise_en(rise_en)
    );

    // 50 MHz system clock
    initial sys_clk = 0;
    always #10 sys_clk = ~sys_clk;

    initial
    begin
        // Test 1: Reset for five clock cycles
        sys_rst_n = 0;
        clk_div = 2;
        en = 0;

        #100;
        sys_rst_n = 1;
        #40;

        // Test 2: Clock divider = 2
        en = 1;
        #360;

        // Test 3: Disable clock divider
        en = 0;
        #100;

        // Test 4: Clock divider = 0
        clk_div = 0;
        en = 1;
        #200;

        // End simulation
        en = 0;
        #100;

        $finish;
    end

endmodule