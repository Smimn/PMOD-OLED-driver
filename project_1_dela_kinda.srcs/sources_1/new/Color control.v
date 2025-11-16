module Color_control (
    input  wire clk,
    input  wire rst,
    input  wire ctrl,
    output reg  [7:0] R,
    output reg  [7:0] G,
    output reg  [7:0] B,
    output wire next_color
);
    reg [7:0] colors_r [0:30]; // Expanded to 31 colors
    reg [7:0] colors_g [0:30];
    reg [7:0] colors_b [0:30];
    reg [4:0] index; // Increased to 5 bits to support 31 colors
    reg ctrl_prev;

    assign next_color = ctrl && (index != 0);

    initial begin
        // Existing colors (indices 0 to 15)
        colors_r[ 0] = 8'hFF; colors_g[ 0] = 8'h00; colors_b[ 0] = 8'h00; // rdeča (red)
        colors_r[ 1] = 8'h00; colors_g[ 1] = 8'hFF; colors_b[ 1] = 8'h00; // zelena (green)
        colors_r[ 2] = 8'h00; colors_g[ 2] = 8'h00; colors_b[ 2] = 8'hFF; // modra (blue)
        colors_r[ 3] = 8'hFF; colors_g[ 3] = 8'hFF; colors_b[ 3] = 8'h00; // rumena (yellow)
        colors_r[ 4] = 8'hFF; colors_g[ 4] = 8'h00; colors_b[ 4] = 8'hFF; // magenta
        colors_r[ 5] = 8'h00; colors_g[ 5] = 8'hFF; colors_b[ 5] = 8'hFF; // cyan
        colors_r[ 6] = 8'hFF; colors_g[ 6] = 8'h00; colors_b[ 6] = 8'h00; // temno rdeča (dark red)
        colors_r[ 7] = 8'h00; colors_g[ 7] = 8'hFF; colors_b[ 7] = 8'h00; // temno zelena (dark green)
        colors_r[ 8] = 8'h00; colors_g[ 8] = 8'h00; colors_b[ 8] = 8'hFF; // temno modra (dark blue)
        colors_r[ 9] = 8'hFF; colors_g[ 9] = 8'hFF; colors_b[ 9] = 8'h00; // olivna (olive)
        colors_r[10] = 8'hFF; colors_g[10] = 8'h00; colors_b[10] = 8'hFF; // vijolična (purple)
        colors_r[11] = 8'h00; colors_g[11] = 8'hFF; colors_b[11] = 8'hFF; // teal
        colors_r[12] = 8'hFF; colors_g[12] = 8'hFF; colors_b[12] = 8'hFF; // svetlo siva (light gray)
        colors_r[13] = 8'h80; colors_g[13] = 8'h80; colors_b[13] = 8'h80; // temno siva (dark gray)
        colors_r[14] = 8'hFF; colors_g[14] = 8'hA5; colors_b[14] = 8'h00; // oranžna (orange)
        colors_r[15] = 8'hFF; colors_g[15] = 8'h69; colors_b[15] = 8'hB4; // roza (pink)

        // New colors (indices 16 to 30)
        colors_r[16] = 8'h32; colors_g[16] = 8'hCD; colors_b[16] = 8'h32; // Lime
        colors_r[17] = 8'h80; colors_g[17] = 8'h00; colors_b[17] = 8'h80; // Deep Purple
        colors_r[18] = 8'h8B; colors_g[18] = 8'h45; colors_b[18] = 8'h13; // Brown
        colors_r[19] = 8'h87; colors_g[19] = 8'hCE; colors_b[19] = 8'hEB; // Sky Blue
        colors_r[20] = 8'hFF; colors_g[20] = 8'h7F; colors_b[20] = 8'h7F; // Coral
        colors_r[21] = 8'hFF; colors_g[21] = 8'hD7; colors_b[21] = 8'h00; // Gold
        colors_r[22] = 8'h40; colors_g[22] = 8'hE0; colors_b[22] = 8'hD0; // Turquoise
        colors_r[23] = 8'hFA; colors_g[23] = 8'h80; colors_b[23] = 8'h72; // Salmon
        colors_r[24] = 8'h4B; colors_g[24] = 8'h00; colors_b[24] = 8'h82; // Indigo
        colors_r[25] = 8'h80; colors_g[25] = 8'h00; colors_b[25] = 8'h00; // Maroon
        colors_r[26] = 8'h80; colors_g[26] = 8'h80; colors_b[26] = 8'h00; // Olive Green
        colors_r[27] = 8'hE6; colors_g[27] = 8'hE6; colors_b[27] = 8'hFA; // Lavender
        colors_r[28] = 8'h00; colors_g[28] = 8'h80; colors_b[28] = 8'h80; // Teal Blue
        colors_r[29] = 8'h98; colors_g[29] = 8'hFF; colors_b[29] = 8'h98; // Mint
        colors_r[30] = 8'h70; colors_g[30] = 8'h80; colors_b[30] = 8'h90; // Slate Gray
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            index <= 0;
            ctrl_prev <= 0;
        end else begin
            if (ctrl && !ctrl_prev) begin
                index <= (index == 30) ? 0 : index + 1; // Updated to wrap at 30
            end
            ctrl_prev <= ctrl;
        end
    end

    always @(*) begin
        R = colors_r[index];
        G = colors_g[index];
        B = colors_b[index];
    end
endmodule