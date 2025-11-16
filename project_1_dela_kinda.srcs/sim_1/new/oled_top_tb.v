
`timescale 1ns / 1ps

module tb_oled_display;

    reg clk = 0;
    reg rst = 1;
    reg ctrl = 0;
    wire [7:0] R, G, B;

    wire dled_dc;
    wire dled_res;
    wire dled_vccen;
    wire dled_pmoden;
    wire dled_cs;
    wire [7:0] data_out;
    wire start_out;
    reg spi_busy = 0;

    wire state0, state1, state2, state3, state4, state5, state6, state7, state8;

    // Clock generator: 100 MHz
    always #5 clk = ~clk;

    // Instantiate Color_control
    Color_control color_gen (
        .clk(clk),
        .rst(rst),
        .ctrl(ctrl),
        .R(R),
        .G(G),
        .B(B)
    );

    // Instantiate oled_new
    oled_new uut (
        .clk(clk),
        .reset(rst),
        .r(R),
        .g(G),
        .b(B),
        .dled_dc(dled_dc),
        .dled_res(dled_res),
        .dled_vccen(dled_vccen),
        .dled_pmoden(dled_pmoden),
        .dled_cs(dled_cs),
        .spi_busy(spi_busy),
        .data_out(data_out),
        .start_out(start_out),
        .state0(state0),
        .state1(state1),
        .state2(state2),
        .state3(state3),
        .state4(state4),
        .state5(state5),
        .state6(state6),
        .state7(state7),
        .state8(state8)
    );

    initial begin
        $display("Starting simulation...");
        $dumpfile("tb_oled_display.vcd");
        $dumpvars(0, tb_oled_display);

        #20 rst = 0;

        // Toggle ctrl every 600ms
        repeat (15) begin
            #600_000_0; // wait 600ms
            ctrl = 1;
            #10 ctrl = 0;
        end

        #100_000_000;
        $finish;
    end

endmodule