`timescale 1ns / 1ps

module spi_clk_div(
    input wire sys_clk,
    input wire sys_rst_n,
    input wire [7:0] clk_div,
    input wire en,
    output reg fall_en,
    output reg rise_en
);

    reg [7:0] counter;
    reg phase;

    always @(posedge sys_clk)
    begin
        if (!sys_rst_n)
        begin
            counter <= 0;
            phase <= 0;
            fall_en <= 0;
            rise_en <= 0;
        end
        else if (!en)
        begin
            counter <= 0;
            phase <= 0;
            fall_en <= 0;
            rise_en <= 0;
        end
        else
        begin
            fall_en <= 0;
            rise_en <= 0;

            if (counter >= clk_div)
            begin
                counter <= 0;
                phase <= ~phase;

                if (phase == 0)
                    fall_en <= 1;
                else
                    rise_en <= 1;
            end
            else
                counter <= counter + 1'b1;
        end
    end

endmodule
