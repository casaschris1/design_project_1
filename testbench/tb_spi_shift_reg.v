`timescale 1ns / 1ps

module tb_spi_shift_reg;

    reg sys_clk;
    reg sys_rst_n;
    reg fall_en;
    reg rise_en;
    reg load;
    reg [15:0] tx_data;
    reg miso;
    reg latch_rx;

    wire mosi;
    wire [15:0] rx_data;

    integer i;
    integer errors = 0;
    reg [15:0] received_mosi;

    spi_shift_reg dut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .fall_en(fall_en),
        .rise_en(rise_en),
        .load(load),
        .tx_data(tx_data),
        .miso(miso),
        .latch_rx(latch_rx),
        .mosi(mosi),
        .rx_data(rx_data)
    );

    // 50 MHz system clock
    initial sys_clk = 0;
    always #10 sys_clk = ~sys_clk;

    initial
    begin
        // Test 1: Reset
        sys_rst_n = 0;
        fall_en = 0;
        rise_en = 0;
        load = 0;
        tx_data = 0;
        miso = 0;
        latch_rx = 0;
        received_mosi = 0;

        #100;
        sys_rst_n = 1;
        #40;

        if (mosi !== 1'b0 || rx_data !== 16'h0000)
            errors = errors + 1;

        // Test 2: Load transmit data
        tx_data = 16'hA5C3;
        load = 1;
        #20;
        load = 0;
        #20;

        // Test 3: Transmit and receive 16 bits
        for (i = 15; i >= 0; i = i - 1)
        begin
            // Falling-edge event
            fall_en = 1;

            // Receive 0xFF00
            if (i >= 8)
                miso = 1;
            else
                miso = 0;

            #20;
            fall_en = 0;

            // Rising-edge event
            rise_en = 1;
            #20;

            received_mosi = {received_mosi[14:0], mosi};

            if (mosi !== tx_data[i])
                errors = errors + 1;

            rise_en = 0;
        end

        // Capture received data
        latch_rx = 1;
        #20;
        latch_rx = 0;
        #40;

        // Verify received data
        if (rx_data !== 16'hFF00)
            errors = errors + 1;

        $display("Transmitted data: %h", received_mosi);
        $display("Received data: %h", rx_data);
        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL SHIFT REGISTER TESTS PASSED");
        else
            $display("SHIFT REGISTER TEST FAILED");

        #100;
        $finish;
    end

endmodule