`timescale 1ns / 1ps

module tb_spi_fsm;

    reg sys_clk;
    reg sys_rst_n;
    reg spi_en;
    reg start;
    reg fall_en;
    reg rise_en;

    wire sclk;
    wire clk_div_en;
    wire load;
    wire latch_rx;
    wire assert_cs;
    wire deassert_cs;
    wire busy;
    wire done;

    integer i;
    integer errors = 0;

    spi_fsm dut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .spi_en(spi_en),
        .start(start),
        .fall_en(fall_en),
        .rise_en(rise_en),
        .sclk(sclk),
        .clk_div_en(clk_div_en),
        .load(load),
        .latch_rx(latch_rx),
        .assert_cs(assert_cs),
        .deassert_cs(deassert_cs),
        .busy(busy),
        .done(done)
    );

    // 50 MHz system clock
    initial sys_clk = 0;
    always #10 sys_clk = ~sys_clk;

    initial
    begin
        // Test 1: Reset
        sys_rst_n = 0;
        spi_en = 0;
        start = 0;
        fall_en = 0;
        rise_en = 0;

        #100;
        sys_rst_n = 1;
        #40;

        if (sclk !== 1 || busy !== 0 || done !== 0)
            errors = errors + 1;

        // Test 2: Start SPI transfer
        spi_en = 1;
        start = 1;
        #20;
        start = 0;

        if (busy !== 1 || load !== 1 ||
            assert_cs !== 1 || clk_div_en !== 1)
            errors = errors + 1;

        #20;

        if (load !== 0 || assert_cs !== 0)
            errors = errors + 1;

        // Test 3: Transfer 16 bits
        for (i = 0; i < 16; i = i + 1)
        begin
            fall_en = 1;
            #20;
            fall_en = 0;

            if (sclk !== 0)
                errors = errors + 1;

            // Test 4: Start request while busy
            if (i == 5)
                start = 1;

            rise_en = 1;
            #20;
            rise_en = 0;
            start = 0;

            if (sclk !== 1)
                errors = errors + 1;

            if (i < 15)
            begin
                if (busy !== 1 || done !== 0 ||
                    load !== 0 || assert_cs !== 0)
                    errors = errors + 1;
            end
        end

        // Verify transfer completion
        if (done !== 1 || latch_rx !== 1 ||
            deassert_cs !== 1 || clk_div_en !== 0 ||
            busy !== 1)
            errors = errors + 1;

        #20;

        // Verify return to IDLE
        if (busy !== 0 || done !== 0 ||
            sclk !== 1 || latch_rx !== 0 ||
            deassert_cs !== 0)
            errors = errors + 1;

        // Verify no second transfer begins
        repeat (5)
        begin
            #20;

            if (busy !== 0 || clk_div_en !== 0 ||
                load !== 0 || assert_cs !== 0)
                errors = errors + 1;
        end

        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL SPI FSM TESTS PASSED");
        else
            $display("SPI FSM TEST FAILED");

        #100;
        $finish;
    end

endmodule
