`timescale 1ns / 1ps

module tb_spi_master;

    reg sys_clk;
    reg sys_rst_n;
    reg spi_en;
    reg [7:0] clk_div;
    reg start;
    reg [15:0] tx_data;
    reg miso;

    wire cs_n;
    wire sclk;
    wire mosi;
    wire [15:0] rx_data;
    wire busy;
    wire done;

    integer i;
    integer errors = 0;
    integer done_count = 0;

    reg [15:0] miso_data;
    reg [15:0] received_mosi;

    spi_master dut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .spi_en(spi_en),
        .clk_div(clk_div),
        .start(start),
        .tx_data(tx_data),
        .miso(miso),
        .cs_n(cs_n),
        .sclk(sclk),
        .mosi(mosi),
        .rx_data(rx_data),
        .busy(busy),
        .done(done)
    );

    // 50 MHz system clock
    initial sys_clk = 0;
    always #10 sys_clk = ~sys_clk;

    // Count completed transfers
    always @(posedge sys_clk)
    begin
        if (!sys_rst_n)
            done_count <= 0;
        else if (done)
            done_count <= done_count + 1;
    end

    // Perform one SPI transfer
    task spi_transfer;
        input inject_start;
        begin
            received_mosi = 0;

            // Start transfer
            @(negedge sys_clk);
            start = 1;

            @(negedge sys_clk);
            start = 0;

            wait (cs_n == 0);

            // Verify clock is initially high
            if (sclk !== 1'b1)
                errors = errors + 1;

            // Transfer 16 bits
            for (i = 15; i >= 0; i = i - 1)
            begin
                @(negedge sclk);

                // Simulate SPI peripheral
                miso = miso_data[i];

                if (cs_n !== 1'b0)
                    errors = errors + 1;

                // Additional start while busy
                if (inject_start && i == 10)
                    start = 1;

                @(posedge sclk);

                #1;
                received_mosi =
                    {received_mosi[14:0], mosi};

                if (mosi !== tx_data[i])
                    errors = errors + 1;

                if (cs_n !== 1'b0)
                    errors = errors + 1;

                start = 0;
            end

            wait (done == 1);

            // Allow receive register to latch
            @(posedge sys_clk);
            #1;

            if (rx_data !== miso_data)
                errors = errors + 1;

            if (received_mosi !== tx_data)
                errors = errors + 1;

            if (cs_n !== 1'b1 ||
                sclk !== 1'b1 ||
                busy !== 1'b0)
                errors = errors + 1;

            $display("Transmitted: %h",
                     received_mosi);

            $display("Received: %h",
                     rx_data);

            $display("ADC value: %0d",
                     (rx_data >> 5) & 16'h00FF);

            miso = 0;
        end
    endtask

    initial
    begin
        // Test 1: Reset
        sys_rst_n = 0;
        spi_en = 0;
        clk_div = 2;
        start = 0;
        tx_data = 16'hA5C3;
        miso_data = 16'h1940;
        miso = 0;
        received_mosi = 0;

        #100;
        sys_rst_n = 1;
        #40;

        if (cs_n !== 1 || sclk !== 1 ||
            busy !== 0 || mosi !== 0)
            errors = errors + 1;

        // Tests 2 and 3: Normal transfer
        spi_en = 1;
        spi_transfer(0);

        // Idle period
        repeat (5)
        begin
            @(negedge sys_clk);

            if (cs_n !== 1 || sclk !== 1 ||
                busy !== 0)
                errors = errors + 1;
        end

        // Test 4: Start while busy
        spi_transfer(1);

        // Verify no extra transfer begins
        repeat (5)
        begin
            @(negedge sys_clk);

            if (busy !== 0 || cs_n !== 1 ||
                sclk !== 1)
                errors = errors + 1;
        end

        // Test 5: Another transfer
        spi_transfer(0);

        repeat (5)
        begin
            @(negedge sys_clk);

            if (cs_n !== 1 || sclk !== 1 ||
                busy !== 0)
                errors = errors + 1;
        end

        // Test 6: Start while disabled
        spi_en = 0;

        @(negedge sys_clk);
        start = 1;

        @(negedge sys_clk);
        start = 0;

        repeat (10)
        begin
            @(negedge sys_clk);

            if (busy !== 0 || cs_n !== 1 ||
                sclk !== 1)
                errors = errors + 1;
        end

        // Verify number of transfers
        if (done_count !== 3)
            errors = errors + 1;

        $display("Completed transfers: %0d",
                 done_count);

        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL SPI MASTER TESTS PASSED");
        else
            $display("SPI MASTER TEST FAILED");

        #100;
        $finish;
    end

    // Simulation timeout protection
    initial
    begin
        #20000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule