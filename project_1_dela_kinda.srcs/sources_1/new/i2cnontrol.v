

module color_control_top #(
    parameter CHIPADDRS = 7'h29 // Default I2C address for TCS3472
)(
    input clk, // 12 MHz system clock
    input rst, // Active-high reset
    // User interface
    input start, // Start a measurement
    input [1:0] gain, // Gain setting: 00=1x, 01=4x, 10=16x, 11=60x
    input reflective_mode, // Reflective mode enable
    output reg [15:0] red, // Red channel data
    output reg [15:0] green, // Green channel data
    output reg [15:0] blue, // Blue channel data
    output reg data_valid, // Data is valid
    output reg busy, // Module is busy
    // I2C interface to Pmod COLOR
    output SCL, // I2C clock
    inout SDA, // I2C data
    output LED_enable // LED enable signal
);

    // Internal signals
    wire i2c_clk; // I2C clock (~781.25 kHz, 2x390.625 kHz)
    wire ready; // Colorlite module ready signal
    wire [15:0] red_int, green_int, blue_int; // Internal RGB data
    reg enable; // Enable signal for colorlite
    reg measure; // Measure trigger for colorlite

    // State machine states
    localparam IDLE = 2'b00,
               INIT = 2'b01,
               MEASURE = 2'b10,
               READ = 2'b11;
    reg [1:0] state;

    // Instantiate clock generator for I2C
    clockGen_i2c clock_gen (
        .clk(clk),
        .rst(rst),
        .i2c_clk(i2c_clk)
    );

    // Instantiate colorlite module
    colorlite #(
        .CHIPADDRS(CHIPADDRS)
    ) colorlite_inst (
        .clk(clk),
        .rst(rst),
        .i2c_clk(i2c_clk),
        .SCL(SCL),
        .SDA(SDA),
        .LEDenable(LED_enable),
        .measure(measure),
        .enable(enable),
        .gain(gain),
        .reflectiveMode(reflective_mode),
        .red(red_int),
        .green(green_int),
        .blue(blue_int),
        .ready(ready)
    );

    // State machine and control logic
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            enable <= 1'b0;
            measure <= 1'b0;
            red <= 16'd0;
            green <= 16'd0;
            blue <= 16'd0;
            data_valid <= 1'b0;
            busy <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    enable <= 1'b0;
                    measure <= 1'b0;
                    data_valid <= 1'b0;
                    busy <= 1'b0;
                    if (start) begin
                        state <= INIT;
                        enable <= 1'b1;
                        busy <= 1'b1;
                    end
                end
                INIT: begin
                    if (ready) begin
                        state <= MEASURE;
                        measure <= 1'b1;
                    end
                end
                MEASURE: begin
                    measure <= 1'b0; // Pulse measure for one cycle
                    if (ready) begin
                        state <= READ;
                    end
                end
                READ: begin
                    if (ready) begin
                        red <= red_int;
                        green <= green_int;
                        blue <= blue_int;
                        data_valid <= 1'b1;
                        state <= IDLE;
                        busy <= 1'b0;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end

endmodule