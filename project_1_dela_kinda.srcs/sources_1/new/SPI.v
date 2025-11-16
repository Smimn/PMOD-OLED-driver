module spi (
    input  wire        clk,        // 12 MHz
    input  wire        reset,
    input  wire        start,
    input  wire [7:0]  data_in,
    output reg         busy,
    output reg         mosi,
    output reg         sck         // SPI Clock (Mode 0: idle low)
);

    reg [7:0] shift_reg;
    reg [3:0] bit_cnt;
    reg [2:0] clk_div; // 000 -> 001 -> 010 -> 011 -> 100 (5 states for divide-by-5)

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            busy <= 0;
            shift_reg <= 0;
            bit_cnt <= 0;
            clk_div <= 0;
            sck <= 0; // Mode 0: SCK idles low
            mosi <= 0;
        end else begin
            if (start && !busy) begin
                busy <= 1;
                shift_reg <= data_in;
                bit_cnt <= 8;
                clk_div <= 0; // Start at 000
                sck <= 0;     // SCK starts low (idle state)
                mosi <= data_in[7]; // Prepare first bit before first rising edge
            end else if (busy) begin
                clk_div <= clk_div + 1;

                case (clk_div)
                    3'b000: begin // Rising edge of SCLK
                        // Sample data on this edge for CPHA=0, so data should be stable
                        sck <= 1;
                    end
                    3'b001: begin // SCLK is high, data changes
                        shift_reg <= {shift_reg[6:0], 1'b0}; // Shift out next bit
                        mosi <= shift_reg[6]; // Prepare next bit
                    end
                    3'b010: begin // SCLK is high (extra state for timing)
                        // Hold SCLK high to extend the cycle
                    end
                    3'b011: begin // Falling edge of SCLK
                        sck <= 0; // Bring SCK low
                    end
                    3'b100: begin // SCLK is low (idle state)
                        bit_cnt <= bit_cnt - 1;
                        if (bit_cnt == 1) begin // Last bit was just prepared/sent
                            busy <= 0; // Done with transfer
                        end
                        clk_div <= 0; // Reset to 000 for next cycle
                    end
                endcase
            end else begin
                sck <= 0; // Ensure SCK stays low when idle
                clk_div <= 0; // Reset clk_div when idle
            end
        end
    end
endmodule