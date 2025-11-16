/* ------------------------------------------------ *
 * Title       : Testbench for Pmod COLOR Control   *
 * Project     : Pmod COLOR interface               *
 * ------------------------------------------------ *
 * File        : color_control_top_tb.v             *
 * Author      : [Your Name]                        *
 * Last Edit   : 24/05/2025                         *
 * Licence     : CERN-OHL-W                         *
 * ------------------------------------------------ *
 * Description : Testbench for color_control_top    *
 *               module, simulating I2C and user     *
 *               interface interactions             *
 * ------------------------------------------------ */

`timescale 1ns / 1ps

module color_control_top_tb;

    // Parameters
    parameter CLK_PERIOD = 83.333; // 12 MHz clock (~83.33 ns period)
    parameter CHIPADDRS = 7'h29; // TCS3472 I2C address

    // Testbench signals
    reg clk;
    reg rst;
    reg start;
    reg [1:0] gain;
    reg reflective_mode;
    wire [15:0] red;
    wire [15:0] green;
    wire [15:0] blue;
    wire data_valid;
    wire busy;
    wire SCL;
    wire SDA;
    wire LED_enable;

    // I2C slave simulation signals
    reg SDA_out;
    wire SDA_in;
    reg [7:0] i2c_data [0:7]; // Simulated I2C response data
    reg [2:0] i2c_bit_count;
    reg [2:0] i2c_byte_count;
    reg i2c_ack;
    reg i2c_read_mode;
    reg [7:0] received_addr;
    reg i2c_start_detected;
    reg i2c_stop_detected;

    // Tri-state control for SDA
    assign SDA = (SDA_out === 1'b0) ? 1'b0 : 1'bz;
    assign SDA_in = SDA;

    // Instantiate the DUT (Device Under Test)
    color_control_top #(
        .CHIPADDRS(CHIPADDRS)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .gain(gain),
        .reflective_mode(reflective_mode),
        .red(red),
        .green(green),
        .blue(blue),
        .data_valid(data_valid),
        .busy(busy),
        .SCL(SCL),
        .SDA(SDA),
        .LED_enable(LED_enable)
    );

    // Clock generation (12 MHz)
    initial begin
        clk = 0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // I2C slave model (inferred from SCL and SDA)
    initial begin
        // Initialize I2C data for simulation (mock RGB data)
        i2c_data[0] = 8'h12; // Red low byte
        i2c_data[1] = 8'h34; // Red high byte (0x3412)
        i2c_data[2] = 8'h56; // Green low byte
        i2c_data[3] = 8'h78; // Green high byte (0x7856)
        i2c_data[4] = 8'h9A; // Blue low byte
        i2c_data[5] = 8'hBC; // Blue high byte (0xBC9A)
        i2c_data[6] = 8'h00; // Dummy
        i2c_data[7] = 8'h00; // Dummy
        SDA_out = 1'bz;
        i2c_bit_count = 0;
        i2c_byte_count = 0;
        i2c_ack = 0;
        i2c_read_mode = 0;
        received_addr = 0;
        i2c_start_detected = 0;
        i2c_stop_detected = 0;
    end

    // Detect I2C start and stop conditions
    always @(posedge SCL or negedge SCL) begin
        if (SCL == 1'b0 && SDA_in == 1'b0 && !i2c_start_detected) begin
            // START condition: SDA falls while SCL is high (detected on next low)
            i2c_start_detected = 1;
            i2c_stop_detected = 0;
            i2c_bit_count = 0;
            i2c_byte_count = 0;
            i2c_read_mode = 0;
            SDA_out = 1'bz;
        end else if (SCL == 1'b1 && SDA_in == 1'b1 && i2c_start_detected && !i2c_stop_detected) begin
            // STOP condition: SDA rises while SCL is high
            i2c_stop_detected = 1;
            i2c_start_detected = 0;
            SDA_out = 1'bz;
        end
    end

    // I2C data transfer logic
    always @(negedge SCL) begin
        if (i2c_start_detected && !i2c_stop_detected) begin
            if (i2c_bit_count < 8) begin
                // Receiving address or data
                received_addr[7 - i2c_bit_count] = SDA_in;
                i2c_bit_count = i2c_bit_count + 1;
            end else if (i2c_bit_count == 8) begin
                // Address byte received (including R/W bit)
                i2c_read_mode = received_addr[0]; // LSB is R/W bit
                if (received_addr[7:1] == CHIPADDRS) begin
                    SDA_out = 1'b0; // ACK the address
                end else begin
                    SDA_out = 1'b1; // NACK if address mismatch
                end
                i2c_bit_count = 0;
            end else if (i2c_read_mode && i2c_bit_count < 8 && i2c_byte_count < 6) begin
                // Sending data during read
                SDA_out = i2c_data[i2c_byte_count][7 - i2c_bit_count];
                i2c_bit_count = i2c_bit_count + 1;
            end else if (i2c_bit_count == 8 && i2c_read_mode) begin
                // ACK/NACK after data byte
                SDA_out = (i2c_byte_count < 5) ? 1'b0 : 1'b1; // ACK all but last byte
                i2c_bit_count = 0;
                if (i2c_byte_count < 5) i2c_byte_count = i2c_byte_count + 1;
            end
        end
    end

    // Test stimulus
    initial begin
        // Initialize signals
        rst = 1;
        start = 0;
        gain = 2'b00; // 1x gain
        reflective_mode = 1; // Reflective mode enabled
        #200;
        rst = 0;

        // Test Case 1: Single measurement with 1x gain
        $display("Test Case 1: Starting measurement with 1x gain");
        start = 1;
        #CLK_PERIOD;
        start = 0;
        wait (data_valid);
        $display("Measurement complete: Red=0x%h, Green=0x%h, Blue=0x%h", red, green, blue);
        #200;

        // Test Case 2: Measurement with 4x gain
        $display("Test Case 2: Starting measurement with 4x gain");
        gain = 2'b01; // 4x gain
        start = 1;
        #CLK_PERIOD;
        start = 0;
        wait (data_valid);
        $display("Measurement complete: Red=0x%h, Green=0x%h, Blue=0x%h", red, green, blue);
        #200;

        // Test Case 3: Measurement with reflective mode off
        $display("Test Case 3: Starting measurement with reflective mode off");
        reflective_mode = 0;
        gain = 2'b10; // 16x gain
        start = 1;
        #CLK_PERIOD;
        start = 0;
        wait (data_valid);
        $display("Measurement complete: Red=0x%h, Green=0x%h, Blue=0x%h", red, green, blue);
        #200;

        // End simulation
        $display("Simulation completed");
        $finish;
    end

    // Monitor
    initial begin
        $monitor("Time=%t, State=%b, Busy=%b, DataValid=%b, SCL=%b, SDA=%b, LED_enable=%b",
                 $time, dut.state, busy, data_valid, SCL, SDA_in, LED_enable);
    end

endmodule