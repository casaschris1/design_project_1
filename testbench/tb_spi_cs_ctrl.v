`timescale 1ns / 1ps

module tb_spi_cs_ctrl;

    reg sys_clk;
    reg sys_rst_n;
    reg assert_cs;
    reg deassert_cs;

    wire cs_n;

    integer errors = 0;

    spi_cs_ctrl dut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .assert_cs(assert_cs),
        .deassert_cs(deassert_cs),
        .cs_n(cs_n)
    );

    // 50 MHz system clock
    initial sys_clk = 0;
    always #10 sys_clk = ~sys_clk;

    initial
    begin
        // Test 1: Reset
        sys_rst_n = 0;
        assert_cs = 0;
        deassert_cs = 0;

        #100;
        sys_rst_n = 1;
        #40;

        if (cs_n !== 1'b1)
            errors = errors + 1;

        // Test 2: Assert chip select
        assert_cs = 1;
        #20;
        assert_cs = 0;

        #100;

        if (cs_n !== 1'b0)
            errors = errors + 1;

        // Test 3: Deassert chip select
        deassert_cs = 1;
        #20;
        deassert_cs = 0;

        #100;

        if (cs_n !== 1'b1)
            errors = errors + 1;

        // Test 4: Simultaneous requests
        assert_cs = 1;
        #20;
        assert_cs = 0;
        #40;

        assert_cs = 1;
        deassert_cs = 1;
        #20;

        assert_cs = 0;
        deassert_cs = 0;
        #40;

        if (cs_n !== 1'b1)
            errors = errors + 1;

        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL CHIP SELECT TESTS PASSED");
        else
            $display("CHIP SELECT TEST FAILED");

        #100;
        $finish;
    end

endmodule
