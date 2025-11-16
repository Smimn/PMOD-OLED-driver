module oled_new (
    input  wire clk,                        // Vhodni signal ure
    input  wire reset,                      // Vhodni signal za ponastavitev
    input  wire [7:0] R,                    // Vhod za rdečo barvo iz Color_control
    input  wire [7:0] G,                    // Vhod za zeleno barvo iz Color_control
    input  wire [7:0] B,                    // Vhod za modro barvo iz Color_control
    input  wire next_color,                 // Signal za izbiro nove barve
    output wire dled_dc,                    // Izhod za način podatkov/komand
    output reg  dled_res,                   // Izhod za ponastavitev zaslona
    output reg  dled_vccen,                 // Izhod za omogočanje napajanja
    output reg  dled_pmoden,                // Izhod za omogočanje PMOD
    output reg  dled_cs,                    // Izhod za izbiro čipa
    input  wire spi_busy,                   // Vhod, ki označuje zasedenost SPI
    output reg [7:0] data_out,              // Izhod za podatke
    output reg start_out,                   // Izhod za začetek prenosa
    output wire state0,                     // Izhod za stanje 0
    output wire state1,                     // Izhod za stanje 1
    output wire state2,                     // Izhod za stanje 2
    output wire state9,                     // Izhod za stanje 9
    output wire state4,                     // Izhod za stanje 4
    output wire state5,                     // Izhod za stanje 5
    output wire state6,                     // Izhod za stanje 6
    output wire state7,                     // Izhod za stanje 7
    output wire state8                      // Izhod za stanje 8
);

// Deklaracija registrov za upravljanje stanj in znakov
reg [4:0] char_code;                        // Koda znaka za prikaz
reg [4:0] state;                            // Register za trenutno stanje
reg [25:0] delay_cnt;                       // Števec za zakasnitve
reg sending;                                // Zastava za pošiljanje podatkov
reg dc_mode;                                // Način podatkov/komand
reg [15:0] last_sent;                       // Zadnji poslani podatek
reg [17:0] timeout_cnt;                     // Števec za časovno omejitev pošiljanja

// Registrov za izris besedila
reg [4:0] char_idx;                         // Indeks znaka (0-4 za "SIMON")
reg [3:0] row_idx;                          // Indeks vrstice pisave (0-7 za 8x8 pisavo)
reg [3:0] col_idx;                          // Indeks stolpca pisave (0-7 za 8x8 pisavo)
reg [7:0] font_data;                        // Podatki trenutne vrstice pisave (8 bitov za 8x8 pisavo)
reg [7:0] pixel_x;                          // Trenutna koordinata X pikslov
reg [7:0] pixel_y;                          // Trenutna koordinata Y pikslov
reg [7:0] text_r, text_g, text_b;           // Barva pikslov (bela za besedilo)

// ROM za pisavo (8x8 pikslov, za 0-9, R, G, B, :, presledek, S, I, M, O, N)
reg [7:0] font_rom [0:27][0:7];             // 20 znakov (0-9: 10, R,G,B,dvopičje,presledek: 5, S,I,M,O,N: 5)
reg [7:0] image_byte;                       // Byte za sliko

// Inicializacija pisave
initial begin
    // 0
    font_rom[0][0]  = 8'b01111110;
    font_rom[0][1]  = 8'b11000111;
    font_rom[0][2]  = 8'b11000111;
    font_rom[0][3]  = 8'b11000111;
    font_rom[0][4]  = 8'b11000111;
    font_rom[0][5]  = 8'b11000111;
    font_rom[0][6]  = 8'b11000111;
    font_rom[0][7]  = 8'b01111110;
    // 1
    font_rom[1][0]  = 8'b00011000;
    font_rom[1][1]  = 8'b00111000;
    font_rom[1][2]  = 8'b00011000;
    font_rom[1][3]  = 8'b00011000;
    font_rom[1][4]  = 8'b00011000;
    font_rom[1][5]  = 8'b00011000;
    font_rom[1][6]  = 8'b00011000;
    font_rom[1][7]  = 8'b01111110;
    // 2
    font_rom[2][0]  = 8'b01111110;
    font_rom[2][1]  = 8'b11000111;
    font_rom[2][2]  = 8'b00000111;
    font_rom[2][3]  = 8'b01111110;
    font_rom[2][4]  = 8'b11000000;
    font_rom[2][5]  = 8'b11000000;
    font_rom[2][6]  = 8'b11000000;
    font_rom[2][7]  = 8'b11111111;
    // 3
    font_rom[3][0]  = 8'b01111110;
    font_rom[3][1]  = 8'b11000111;
    font_rom[3][2]  = 8'b00000111;
    font_rom[3][3]  = 8'b00111110;
    font_rom[3][4]  = 8'b00000111;
    font_rom[3][5]  = 8'b00000111;
    font_rom[3][6]  = 8'b11000111;
    font_rom[3][7]  = 8'b01111110;
    // 4
    font_rom[4][0]  = 8'b11000111;
    font_rom[4][1]  = 8'b11000111;
    font_rom[4][2]  = 8'b11000111;
    font_rom[4][3]  = 8'b01111111;
    font_rom[4][4]  = 8'b00000111;
    font_rom[4][5]  = 8'b00000111;
    font_rom[4][6]  = 8'b00000111;
    font_rom[4][7]  = 8'b00000111;
    // 5
    font_rom[5][0]  = 8'b11111111;
    font_rom[5][1]  = 8'b11000000;
    font_rom[5][2]  = 8'b11000000;
    font_rom[5][3]  = 8'b01111110;
    font_rom[5][4]  = 8'b00000111;
    font_rom[5][5]  = 8'b00000111;
    font_rom[5][6]  = 8'b11000111;
    font_rom[5][7]  = 8'b01111110;
    // 6
    font_rom[6][0]  = 8'b01111110;
    font_rom[6][1]  = 8'b11000111;
    font_rom[6][2]  = 8'b11000000;
    font_rom[6][3]  = 8'b11111110;
    font_rom[6][4]  = 8'b11000111;
    font_rom[6][5]  = 8'b11000111;
    font_rom[6][6]  = 8'b11000111;
    font_rom[6][7]  = 8'b01111110;
    // 7
    font_rom[7][0]  = 8'b11111111;
    font_rom[7][1]  = 8'b00000111;
    font_rom[7][2]  = 8'b00000111;
    font_rom[7][3]  = 8'b00001110;
    font_rom[7][4]  = 8'b00011100;
    font_rom[7][5]  = 8'b00111000;
    font_rom[7][6]  = 8'b01110000;
    font_rom[7][7]  = 8'b11100000;
    // 8
    font_rom[8][0]  = 8'b01111110;
    font_rom[8][1]  = 8'b11000111;
    font_rom[8][2]  = 8'b11000111;
    font_rom[8][3]  = 8'b01111110;
    font_rom[8][4]  = 8'b11000111;
    font_rom[8][5]  = 8'b11000111;
    font_rom[8][6]  = 8'b11000111;
    font_rom[8][7]  = 8'b01111110;
    // 9
    font_rom[9][0]  = 8'b01111110;
    font_rom[9][1]  = 8'b11000111;
    font_rom[9][2]  = 8'b11000111;
    font_rom[9][3]  = 8'b01111111;
    font_rom[9][4]  = 8'b00000111;
    font_rom[9][5]  = 8'b00000111;
    font_rom[9][6]  = 8'b11000111;
    font_rom[9][7]  = 8'b01111110;
    // R
    font_rom[10][0] = 8'b11111110;
    font_rom[10][1] = 8'b11000111;
    font_rom[10][2] = 8'b11000111;
    font_rom[10][3] = 8'b11111110;
    font_rom[10][4] = 8'b11001100;
    font_rom[10][5] = 8'b11001100;
    font_rom[10][6] = 8'b11001100;
    font_rom[10][7] = 8'b11001100;
    // G
    font_rom[11][0] = 8'b01111110;
    font_rom[11][1] = 8'b11000111;
    font_rom[11][2] = 8'b11000000;
    font_rom[11][3] = 8'b11011111;
    font_rom[11][4] = 8'b11000111;
    font_rom[11][5] = 8'b11000111;
    font_rom[11][6] = 8'b11000111;
    font_rom[11][7] = 8'b01111110;
    // B
    font_rom[12][0] = 8'b11111110;
    font_rom[12][1] = 8'b11000111;
    font_rom[12][2] = 8'b11000111;
    font_rom[12][3] = 8'b11111110;
    font_rom[12][4] = 8'b11000111;
    font_rom[12][5] = 8'b11000111;
    font_rom[12][6] = 8'b11000111;
    font_rom[12][7] = 8'b11111110;
    // :
    font_rom[13][0] = 8'b00000000;
    font_rom[13][1] = 8'b00000000;
    font_rom[13][2] = 8'b00011000;
    font_rom[13][3] = 8'b00011000;
    font_rom[13][4] = 8'b00000000;
    font_rom[13][5] = 8'b00011000;
    font_rom[13][6] = 8'b00011000;
    font_rom[13][7] = 8'b00000000;
    // Presledek
    font_rom[14][0] = 8'b00000000;
    font_rom[14][1] = 8'b00000000;
    font_rom[14][2] = 8'b00000000;
    font_rom[14][3] = 8'b00000000;
    font_rom[14][4] = 8'b00000000;
    font_rom[14][5] = 8'b00000000;
    font_rom[14][6] = 8'b00000000;
    font_rom[14][7] = 8'b00000000;
    // S
    font_rom[15][0] = 8'b01111110;
    font_rom[15][1] = 8'b11000000;
    font_rom[15][2] = 8'b11000000;
    font_rom[15][3] = 8'b01111110;
    font_rom[15][4] = 8'b00000111;
    font_rom[15][5] = 8'b00000111;
    font_rom[15][6] = 8'b11000111;
    font_rom[15][7] = 8'b01111110;
    // I
    font_rom[16][0] = 8'b01111110;
    font_rom[16][1] = 8'b00011000;
    font_rom[16][2] = 8'b00011000;
    font_rom[16][3] = 8'b00011000;
    font_rom[16][4] = 8'b00011000;
    font_rom[16][5] = 8'b00011000;
    font_rom[16][6] = 8'b00011000;
    font_rom[16][7] = 8'b01111110;
    // M
    font_rom[17][0] = 8'b11000111;
    font_rom[17][1] = 8'b11101111;
    font_rom[17][2] = 8'b11010111;
    font_rom[17][3] = 8'b11000111;
    font_rom[17][4] = 8'b11000111;
    font_rom[17][5] = 8'b11000111;
    font_rom[17][6] = 8'b11000111;
    font_rom[17][7] = 8'b11000111;
    // O
    font_rom[18][0] = 8'b01111110;
    font_rom[18][1] = 8'b11000111;
    font_rom[18][2] = 8'b11000111;
    font_rom[18][3] = 8'b11000111;
    font_rom[18][4] = 8'b11000111;
    font_rom[18][5] = 8'b11000111;
    font_rom[18][6] = 8'b11000111;
    font_rom[18][7] = 8'b01111110;
    // N
    font_rom[19][0] = 8'b11000110;
    font_rom[19][1] = 8'b11100110;
    font_rom[19][2] = 8'b11110110;
    font_rom[19][3] = 8'b11011110;
    font_rom[19][4] = 8'b11001110;
    font_rom[19][5] = 8'b11000110;
    font_rom[19][6] = 8'b11000110;
    font_rom[19][7] = 8'b11000110;
    // P
    font_rom[20][0] = 8'b11111110;
    font_rom[20][1] = 8'b11000111;
    font_rom[20][2] = 8'b11000111;
    font_rom[20][3] = 8'b11111110;
    font_rom[20][4] = 8'b11000000;
    font_rom[20][5] = 8'b11000000;
    font_rom[20][6] = 8'b11000000;
    font_rom[20][7] = 8'b11000000;
    // E
    font_rom[21][0] = 8'b11111111;
    font_rom[21][1] = 8'b11000000;
    font_rom[21][2] = 8'b11000000;
    font_rom[21][3] = 8'b11111100;
    font_rom[21][4] = 8'b11000000;
    font_rom[21][5] = 8'b11000000;
    font_rom[21][6] = 8'b11000000;
    font_rom[21][7] = 8'b11111111;
    // V
    font_rom[22][0] = 8'b11000011;
    font_rom[22][1] = 8'b11000011;
    font_rom[22][2] = 8'b11000011;
    font_rom[22][3] = 8'b11000011;
    font_rom[22][4] = 8'b01100110;
    font_rom[22][5] = 8'b01100110;
    font_rom[22][6] = 8'b00111100;
    font_rom[22][7] = 8'b00011000;
    // T
    font_rom[23][0] = 8'b11111111;
    font_rom[23][1] = 8'b00110000;
    font_rom[23][2] = 8'b00110000;
    font_rom[23][3] = 8'b00110000;
    font_rom[23][4] = 8'b00110000;
    font_rom[23][5] = 8'b00110000;
    font_rom[23][6] = 8'b00110000;
    font_rom[23][7] = 8'b00110000;
    // J
    font_rom[24][0] = 8'b00011111;
    font_rom[24][1] = 8'b00000110;
    font_rom[24][2] = 8'b00000110;
    font_rom[24][3] = 8'b00000110;
    font_rom[24][4] = 8'b00000110;
    font_rom[24][5] = 8'b11000110;
    font_rom[24][6] = 8'b11000110;
    font_rom[24][7] = 8'b01111100;
    // K
    font_rom[25][0] = 8'b11000110;
    font_rom[25][1] = 8'b11001100;
    font_rom[25][2] = 8'b11011000;
    font_rom[25][3] = 8'b11110000;
    font_rom[25][4] = 8'b11110000;
    font_rom[25][5] = 8'b11011000;
    font_rom[25][6] = 8'b11001100;
    font_rom[25][7] = 8'b11000110;
end

// ROM za slike Homerja in Šreka
reg [7:0] image_rom [0:12287];              // ROM za sliko Homerja
initial $readmemh("test2.mem", image_rom);  // Nalaganje slike Homerja

reg [7:0] image_rom2 [0:12287];             // ROM za sliko Šreka
initial $readmemh("shrek.mem", image_rom2); // Nalaganje slike Šreka

reg [14:0] image_index;                     // Indeks slike (0 do 18431)

// Besedilni nizi za vrednosti RGB
reg [3:0] text [0:16];                      // Za "R:XXX G:XXX B:XXX"
initial begin
    text[0]  = 4'd10;                       // R
    text[1]  = 4'd13;                       // :
    text[2]  = 4'd0;                        // X (stotine)
    text[3]  = 4'd0;                        // X (desetice)
    text[4]  = 4'd0;                        // X (enice)
    text[5]  = 4'd14;                       // Presledek
    text[6]  = 4'd11;                       // G
    text[7]  = 4'd13;                       // :
    text[8]  = 4'd0;                        // X (stotine)
    text[9]  = 4'd0;                        // X (desetice)
    text[10] = 4'd0;                        // X (enice)
    text[11] = 4'd14;                       // Presledek
    text[12] = 4'd12;                       // B
    text[13] = 4'd13;                       // :
    text[14] = 4'd0;                        // X (stotine)
    text[15] = 4'd0;                        // X (desetice)
    text[16] = 4'd0;                        // X (enice)
end

reg is_lsb;                                 // Sledenje MSB/LSB preklopu za vsak piksel

// Pretvorba RGB v decimalne števke
reg [7:0] r_hundreds, r_tens, r_units;     // Števke za rdečo barvo
reg [7:0] g_hundreds, g_tens, g_units;     // Števke za zeleno barvo
reg [7:0] b_hundreds, b_tens, b_units;     // Števke za modro barvo
always @(*) begin
    r_hundreds = R / 100;
    r_tens = (R % 100) / 10;
    r_units = R % 10;
    g_hundreds = G / 100;
    g_tens = (G % 100) / 10;
    g_units = G % 10;
    b_hundreds = B / 100;
    b_tens = (B % 100) / 10;
    b_units = B % 10;
    text[2] = r_hundreds[3:0];
    text[3] = r_tens[3:0];
    text[4] = r_units[3:0];
    text[8] = g_hundreds[3:0];
    text[9] = g_tens[3:0];
    text[10] = g_units[3:0];
    text[14] = b_hundreds[3:0];
    text[15] = b_tens[3:0];
    text[16] = b_units[3:0];
end

// Dodelitev izhodov za stanja in način
assign dled_dc = dc_mode;                   // Dodelitev načina podatkov/komand
assign state0 = (state == 0);               // Stanje 0
assign state1 = (state == 1);               // Stanje 1
assign state2 = (state == 2);               // Stanje 2
assign state9 = (state == 9);               // Stanje 9
assign state4 = (state == 4);               // Stanje 4
assign state5 = (state == 5);               // Stanje 5
assign state6 = (state == 6);               // Stanje 6
assign state7 = (state == 7);               // Stanje 7
assign state8 = (state == 8);               // Stanje 8

// Definicija imen stanj za izris besedila kot parametri
localparam TEXT_INIT      = 16'hA000;       // Inicializacija besedila
localparam SET_RECT       = 16'hA001;       // Nastavitev pravokotnika
localparam SET_X1         = 16'hA002;       // Nastavitev X1
localparam SET_Y1         = 16'hA003;       // Nastavitev Y1
localparam SET_X2         = 16'hA004;       // Nastavitev X2
localparam SET_Y2         = 16'hA005;       // Nastavitev Y2
localparam SET_COLOR_R    = 16'hA006;       // Nastavitev barve R
localparam SET_COLOR_G    = 16'hA007;       // Nastavitev barve G
localparam SET_COLOR_B    = 16'hA008;       // Nastavitev barve B
localparam SET_FILL_R     = 16'hA009;       // Nastavitev polnila R
localparam SET_FILL_G     = 16'hA00A;       // Nastavitev polnila G
localparam SET_FILL_B     = 16'hA00B;       // Nastavitev polnila B
localparam ADVANCE_PIXEL  = 16'hA00C;       // Napredovanje pikslov

// Glavni sekvenčni blok za upravljanje stanj
always @(posedge clk or posedge reset) begin
    if (reset) begin                        // Ob ponastavitvi
        state <= 0;
        delay_cnt <= 0;
        dled_pmoden <= 0;
        dled_vccen <= 0;
        dled_res <= 1;
        dled_cs <= 1;
        sending <= 0;
        start_out <= 0;
        dc_mode <= 0;
        data_out <= 8'h00;
        last_sent <= 16'h00;
        timeout_cnt <= 0;
        char_idx <= 0;
        row_idx <= 0;
        col_idx <= 0;
        font_data <= 0;
        pixel_x <= 0;
        pixel_y <= 0;
        text_r <= 8'hFF;                    // Bela barva besedila
        text_g <= 8'hFF;
        text_b <= 8'hFF;
    end else begin                          // Normalno delovanje
        case (state)
            0: begin                        // Stanje 0: Inicializacija PMOD
                dled_pmoden <= 1;
                delay_cnt <= 100000;        // ~8.33ms @ 12MHz
                state <= 1;
            end
            1: begin                        // Stanje 1: Onemogočanje napajanja
                if (delay_cnt == 0) begin
                    dled_vccen <= 0;
                    delay_cnt <= 1200000;   // ~100ms @ 12MHz
                    state <= 2;
                end else begin
                    delay_cnt <= delay_cnt - 1;
                end
            end
            2: begin                        // Stanje 2: Ponastavitev zaslona
                if (delay_cnt == 0) begin
                    dled_res <= 0;
                    delay_cnt <= 12000;     // ~1ms @ 12MHz
                    state <= 3;
                end else begin
                    delay_cnt <= delay_cnt - 1;
                end
            end
            3: begin                        // Stanje 3: Deaktivacija ponastavitve
                if (delay_cnt == 0) begin
                    dled_res <= 1;
                    delay_cnt <= 12000;     // ~1ms @ 12MHz
                    state <= 4;
                end else begin
                    delay_cnt <= delay_cnt - 1;
                end
            end
            4: begin                        // Stanje 4: Aktivacija čipa
                if (delay_cnt == 0) begin
                    dled_cs <= 0;
                    delay_cnt <= 100000;    // ~8.33ms @ 12MHz
                    state <= 5;
                end else begin
                    delay_cnt <= delay_cnt - 1;
                end
            end
            5: begin                        // Stanje 5: Inicializacija zaslona
                if (delay_cnt != 0) begin
                    delay_cnt <= delay_cnt - 1;
                end else if (!spi_busy && !sending) begin
                    case (last_sent)
                        16'h00: begin data_out <= 8'hFD; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h01; end
                        16'h01: begin data_out <= 8'h12; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h02; end
                        16'h02: begin data_out <= 8'hAE; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h05; end
                        16'h05: begin data_out <= 8'hA1; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h06; end // Nastavitev začetne vrstice zaslona
                        16'h06: begin data_out <= 8'h00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h07; end // Začetek na vrstici 0
                        16'h07: begin data_out <= 8'hA2; dc_mode <= 0; start_out <= 0; sending <= 1; last_sent <= 16'h08; end // Nastavitev odmika zaslona
                        16'h08: begin data_out <= 8'h00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h09; end // Odmik 0
                        16'h09: begin data_out <= 8'hA4; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h0A; end
                        16'h0A: begin data_out <= 8'hA8; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h0B; end
                        16'h0B: begin data_out <= 8'h3F; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h0C; end
                        16'h0C: begin data_out <= 8'hAD; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h0D; end
                        16'h0D: begin data_out <= 8'h8E; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h0E; end
                        16'h0E: begin data_out <= 8'hB0; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h0F; end
                        16'h0F: begin data_out <= 8'h0B; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h11; end
                        16'h11: begin data_out <= 8'h31; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h12; end
                        16'h12: begin data_out <= 8'hB3; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h13; end
                        16'h13: begin data_out <= 8'hF0; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h1C; end
                        16'h1C: begin data_out <= 8'hBE; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h1D; end
                        16'h1D: begin data_out <= 8'h3E; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h1E; end
                        16'h1E: begin data_out <= 8'h87; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h1F; end
                        16'h1F: begin data_out <= 8'h06; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h20; end
                        16'h20: begin data_out <= 8'h81; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h21; end
                        16'h21: begin data_out <= 8'h91; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h22; end
                        16'h22: begin data_out <= 8'h82; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h23; end
                        16'h23: begin data_out <= 8'h50; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h24; end
                        16'h24: begin data_out <= 8'h83; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h25; end
                        16'h25: begin data_out <= 8'h7D; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h2C; end
                        16'h2C: begin data_out <= 8'h81; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h2D; end
                        16'h2D: begin data_out <= 8'hB0; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h2E; end
                        16'h2E: begin data_out <= 8'h82; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h2F; end
                        16'h2F: begin data_out <= 8'hB0; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h30; end
                        16'h30: begin data_out <= 8'h83; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h31; end
                        16'h31: begin data_out <= 8'hB0; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h3A; end
                        16'h3A: begin data_out <= 8'hA0; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h3B; end
                        16'h3B: begin data_out <= 8'h72; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h3C; end // RGB565 inveriranje
                        16'h3C: begin data_out <= 8'h25; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h26; end
                        16'h26: begin data_out <= 8'h00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h27; end
                        16'h27: begin data_out <= 8'h00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h28; end
                        16'h28: begin data_out <= 8'd95; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h29; end
                        16'h29: begin data_out <= 8'd63; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h2A; end
                        16'h2A: begin
                            dled_vccen <= 1;
                            delay_cnt <= 300000;
                            last_sent <= 16'h2B;
                        end
                        16'h2B: begin
                            if (delay_cnt == 0) begin
                                data_out <= 8'hAF;
                                dc_mode <= 0;
                                start_out <= 1;
                                sending <= 1;
                                last_sent <= 16'hF0;
                            end else begin
                                delay_cnt <= delay_cnt - 1;
                            end
                        end
                        16'hF0: begin
                            data_out <= 8'h26;
                            dc_mode <= 0;
                            start_out <= 1;
                            sending <= 1;
                            last_sent <= 16'hF01;
                        end
                        16'hF01: begin data_out <= 8'h01; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF11; end
                        16'hF11: begin data_out <= 8'h22; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF1; end
                        16'hF1: begin data_out <= 8'd00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF2; end
                        16'hF2: begin data_out <= 8'd00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF3; end
                        16'hF3: begin data_out <= 8'd95; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF4; end
                        16'hF4: begin data_out <= 8'd63; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF5; end
                        16'hF5: begin data_out <= 255; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF6; end
                        16'hF6: begin data_out <= 255; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF7; end
                        16'hF7: begin data_out <= 255; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF8; end
                        16'hF8: begin data_out <= 255; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF9; end
                        16'hF9: begin data_out <= 255; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hFA; end
                        16'hFA: begin data_out <= 255; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hFF; end
                        16'hFF: begin
                            start_out <= 0;
                            sending <= 0;
                            state <= 9;
                            last_sent <= 16'hFB;
                            delay_cnt <= 100;
                            image_index <= 0;
                        end
                    endcase
                end else if (start_out) begin
                    start_out <= 0;
                end else if (sending && !spi_busy) begin
                    sending <= 0;
                    delay_cnt <= 6000;
                    timeout_cnt <= 0;
                end else if (sending) begin
                    timeout_cnt <= timeout_cnt + 1;
                    if (timeout_cnt >= 24000) begin
                        sending <= 0;
                        delay_cnt <= 6000;
                        timeout_cnt <= 0;
                    end
                end
            end
            6: begin                        // Stanje 6: Risanje zapolnjenega pravokotnika
                if (delay_cnt == 0 && !spi_busy && !sending) begin
                    case (last_sent)
                        // Omogočanje polnjenja in pravokotnik
                        16'hF0: begin
                            data_out <= 8'h26;  // Omogočanje polnjenja
                            dc_mode <= 0;
                            start_out <= 1;
                            sending <= 1;
                            last_sent <= 16'hF01;
                        end
                        16'hF01: begin data_out <= 8'h01; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF11; end // Omogoči polnjenje
                        16'hF11: begin data_out <= 8'h22; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF1; end // Risanje pravokotnika
                        16'hF1: begin data_out <= 8'd00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF2; end // x1
                        16'hF2: begin data_out <= 8'd00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF3; end // y1
                        16'hF3: begin data_out <= 8'd95; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF4; end // x2
                        16'hF4: begin data_out <= 8'd63; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF5; end // y2
                        16'hF5: begin data_out <= R; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF6; end // Obrisi R
                        16'hF6: begin data_out <= G; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF7; end // Obrisi G
                        16'hF7: begin data_out <= B; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF8; end // Obrisi B
                        16'hF8: begin data_out <= R; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hF9; end // Polnilo R
                        16'hF9: begin data_out <= G; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hFA; end // Polnilo G
                        16'hFA: begin data_out <= B; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'hFF; end // Polnilo B
                        16'hFF: begin
                            delay_cnt <= 6000;  // ~0.5ms @ 12MHz
                            last_sent <= 16'hD0;
                        end
                        16'hD0: begin
                            if (delay_cnt == 0) begin
                                last_sent <= 16'hD9;
                            end else begin
                                delay_cnt <= delay_cnt - 1;
                            end
                        end
                        16'hD9: begin
                            state <= 8;         // Nadaljuj z izrisom besedila
                            last_sent <= TEXT_INIT;
                            delay_cnt <= 100;   // ~0.833ms @ 12MHz
                            char_idx <= 0;
                            row_idx <= 0;
                            col_idx <= 0;
                        end
                    endcase
                end else if (start_out) begin
                    start_out <= 0;
                end else if (sending && !spi_busy) begin
                    sending <= 0;
                    delay_cnt <= 100;       // ~0.833ms @ 12MHz
                    timeout_cnt <= 0;
                end else if (sending) begin
                    timeout_cnt <= timeout_cnt + 1;
                    if (timeout_cnt >= 2400) begin // ~20ms časovna omejitev
                        sending <= 0;
                        delay_cnt <= 100;
                        timeout_cnt <= 0;
                    end
                end else if (delay_cnt != 0) begin
                    delay_cnt <= delay_cnt - 1;
                end
            end
            7: begin                        // Stanje 7: Čakanje na novo barvo
                if (next_color && !spi_busy && !sending) begin
                    state <= 6;
                    last_sent <= 16'hF0;
                    delay_cnt <= 100;
                    dled_cs <= 0;
                    char_idx <= 0;
                    row_idx <= 0;
                    col_idx <= 0;
                end
            end
            8: begin                        // Stanje 8: Izris besedila (RGB vrednosti)
                if (delay_cnt == 0 && !spi_busy && !sending) begin
                    case (last_sent)
                        TEXT_INIT: begin
                            font_data <= font_rom[text[char_idx]][row_idx];
                            pixel_x <= (char_idx < 5)  ? (8 + char_idx * 10 + col_idx) :
                                       (char_idx < 11) ? (8 + (char_idx - 6) * 10 + col_idx) :
                                                         (8 + (char_idx - 12) * 10 + col_idx);
                            pixel_y <= (char_idx < 5) ? (4 + row_idx) :
                                       (char_idx < 11) ? (14 + row_idx) :
                                                         (24 + row_idx);
                            if (font_data[7 - col_idx]) begin
                                data_out <= 8'h22;
                                dc_mode <= 0;
                                start_out <= 1;
                                sending <= 1;
                                last_sent <= SET_RECT;
                            end else begin
                                last_sent <= ADVANCE_PIXEL;
                                delay_cnt <= 100;
                            end
                        end
                        SET_RECT: begin data_out <= pixel_x; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_X1; end
                        SET_X1: begin data_out <= pixel_y; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_Y1; end
                        SET_Y1: begin data_out <= pixel_x; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_X2; end
                        SET_X2: begin data_out <= pixel_y; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_Y2; end
                        SET_Y2: begin data_out <= 8'h00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_COLOR_R; end
                        SET_COLOR_R: begin data_out <= 8'h00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_COLOR_G; end
                        SET_COLOR_G: begin data_out <= 8'h00; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_COLOR_B; end
                        SET_COLOR_B: begin data_out <= text_r; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_FILL_R; end
                        SET_FILL_R: begin data_out <= text_g; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_FILL_G; end
                        SET_FILL_G: begin data_out <= text_b; dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_FILL_B; end
                        SET_FILL_B: begin last_sent <= ADVANCE_PIXEL; delay_cnt <= 100; end
                        ADVANCE_PIXEL: begin
                            col_idx <= col_idx + 1;
                            if (col_idx == 7) begin
                                col_idx <= 0;
                                row_idx <= row_idx + 1;
                                if (row_idx == 7) begin
                                    row_idx <= 0;
                                    char_idx <= char_idx + 1;
                                    if (char_idx == 16) begin
                                        char_idx <= 0;
                                        state <= 7;
                                        last_sent <= 16'hD9;
                                        dled_cs <= 1;
                                    end else begin
                                        last_sent <= TEXT_INIT;
                                    end
                                end else begin
                                    last_sent <= TEXT_INIT;
                                end
                            end else begin
                                last_sent <= TEXT_INIT;
                            end
                            delay_cnt <= 100;
                        end
                    endcase
                end else if (start_out) begin
                    start_out <= 0;
                end else if (sending && !spi_busy) begin
                    sending <= 0;
                    delay_cnt <= 100;
                    timeout_cnt <= 0;
                end else if (sending) begin
                    timeout_cnt <= timeout_cnt + 1;
                    if (timeout_cnt >= 2400) begin
                        sending <= 0;
                        delay_cnt <= 100;
                        timeout_cnt <= 0;
                    end
                end else if (delay_cnt != 0) begin
                    delay_cnt <= delay_cnt - 1;
                end
            end
            9: begin                        // Stanje 9: Prikaz slik in besedila
                if (delay_cnt == 0 && !spi_busy && !sending) begin
                    case (last_sent)
                        16'hFB: begin
                            data_out <= 8'h15;  // Nastavitev naslova stolpca
                            dc_mode <= 0;
                            start_out <= 1;
                            sending <= 1;
                            last_sent <= 16'h9000;
                        end
                        16'h9000: begin data_out <= 8'd0;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9001; end
                        16'h9001: begin data_out <= 8'd95;  dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9002; end
                        16'h9002: begin data_out <= 8'h75;  dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9003; end
                        16'h9003: begin data_out <= 8'd0;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9004; end
                        16'h9004: begin data_out <= 8'd63;  dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9006; end
                        16'h9006: begin
                            data_out <= 8'h5C;  // Ukaz za pisanje v RAM
                            dc_mode <= 0;
                            start_out <= 1;
                            sending <= 1;
                            last_sent <= 16'h9005;
                            image_index <= 0;
                            is_lsb <= 0;        // Začetek z MSB
                        end
                        16'h9005: begin
                            if (image_index < 12288) begin
                                if (!is_lsb) begin
                                    data_out <= image_rom2[image_index]; // MSB za Šreka
                                end else begin
                                    data_out <= image_rom2[image_index + 1]; // LSB za Šreka
                                    image_index <= image_index + 2;
                                end
                                dc_mode <= 1;
                                start_out <= 1;
                                sending <= 1;
                                is_lsb <= ~is_lsb;
                                delay_cnt <= 100;
                            end else begin
                                image_index <= 0;
                                last_sent <= 16'h9012;
                                delay_cnt <= 48000000; // 4s zakasnitev po Šreku
                            end
                        end
                        16'h9012: begin
                            data_out <= 8'h15;  // Nastavitev naslova stolpca za Homerja
                            dc_mode <= 0;
                            start_out <= 1;
                            sending <= 1;
                            last_sent <= 16'h9013;
                        end
                        16'h9013: begin data_out <= 8'd0;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9014; end
                        16'h9014: begin data_out <= 8'd95;  dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9015; end
                        16'h9015: begin data_out <= 8'h75;  dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9016; end
                        16'h9016: begin data_out <= 8'd0;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9017; end
                        16'h9017: begin data_out <= 8'd63;  dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= 16'h9018; end
                        16'h9018: begin
                            data_out <= 8'h5C;  // Ukaz za pisanje v RAM za Homerja
                            dc_mode <= 0;
                            start_out <= 1;
                            sending <= 1;
                            last_sent <= 16'h9019;
                            image_index <= 0;
                            is_lsb <= 0;
                        end
                        16'h9019: begin
                            if (image_index < 12288) begin
                                if (!is_lsb) begin
                                    data_out <= image_rom[image_index]; // MSB za Homerja
                                end else begin
                                    data_out <= image_rom[image_index + 1]; // LSB za Homerja
                                    image_index <= image_index + 2;
                                end
                                dc_mode <= 1;
                                start_out <= 1;
                                sending <= 1;
                                is_lsb <= ~is_lsb;
                                delay_cnt <= 100;
                            end else begin
                                image_index <= 0;
                                last_sent <= 16'h9010;
                                delay_cnt <= 48000000; // 4s zakasnitev po Homerju
                            end
                        end
                        16'h9010: begin last_sent <= 16'h9011; end
                        16'h9011: begin
                            if (delay_cnt == 0) begin
                                last_sent <= 16'hF01;
                            end else begin
                                delay_cnt <= delay_cnt - 1;
                            end
                        end
                        // === IZRIS BESEDILA "SIMON TIM PROJEKT PRI PEV" ===
                        16'hF01: begin
                            data_out <= 8'h01;  // Počisti okno
                            dc_mode <= 0;
                            start_out <= 1;
                            sending <= 1;
                            last_sent <= TEXT_INIT;
                        end
                        TEXT_INIT: begin
                            case (char_idx)
                                0: char_code = 15;  1: char_code = 16;  2: char_code = 17;
                                3: char_code = 18;  4: char_code = 19;  5: char_code = 14;
                                6: char_code = 23;  7: char_code = 16;  8: char_code = 17;
                                9: char_code = 14; 10: char_code = 20; 11: char_code = 10;
                               12: char_code = 18; 13: char_code = 24; 14: char_code = 21;
                               15: char_code = 25; 16: char_code = 23; 17: char_code = 14;
                               18: char_code = 20; 19: char_code = 10; 20: char_code = 16;
                               21: char_code = 14; 22: char_code = 20; 23: char_code = 21;
                               24: char_code = 22; default: char_code = 14;
                            endcase
                            font_data <= font_rom[char_code][row_idx];
                            if (char_idx < 9) begin
                                pixel_x <= 4 + char_idx * 9 + col_idx;
                                pixel_y <= 2 + row_idx;
                            end else if (char_idx < 17) begin
                                pixel_x <= 4 + (char_idx - 9) * 9 + col_idx;
                                pixel_y <= 12 + row_idx;
                            end else begin
                                pixel_x <= 4 + (char_idx - 17) * 9 + col_idx;
                                pixel_y <= 22 + row_idx;
                            end
                            if (font_data[7 - col_idx]) begin
                                data_out <= 8'h22;
                                dc_mode <= 0;
                                start_out <= 1;
                                sending <= 1;
                                last_sent <= SET_RECT;
                            end else begin
                                last_sent <= ADVANCE_PIXEL;
                                delay_cnt <= 100;
                            end
                        end
                        SET_RECT:       begin data_out <= pixel_x;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_X1; end
                        SET_X1:         begin data_out <= pixel_y;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_Y1; end
                        SET_Y1:         begin data_out <= pixel_x;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_X2; end
                        SET_X2:         begin data_out <= pixel_y;   dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_Y2; end
                        SET_Y2:         begin data_out <= 8'h00;     dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_COLOR_R; end
                        SET_COLOR_R:    begin data_out <= 8'h00;     dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_COLOR_G; end
                        SET_COLOR_G:    begin data_out <= 8'h00;     dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_COLOR_B; end
                        SET_COLOR_B:    begin data_out <= text_r;    dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_FILL_R; end
                        SET_FILL_R:     begin data_out <= text_g;    dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_FILL_G; end
                        SET_FILL_G:     begin data_out <= text_b;    dc_mode <= 0; start_out <= 1; sending <= 1; last_sent <= SET_FILL_B; end
                        SET_FILL_B:     begin last_sent <= ADVANCE_PIXEL; delay_cnt <= 100; end
                        ADVANCE_PIXEL: begin
                            col_idx <= col_idx + 1;
                            if (col_idx == 7) begin
                                col_idx <= 0;
                                row_idx <= row_idx + 1;
                                if (row_idx == 7) begin
                                    row_idx <= 0;
                                    char_idx <= char_idx + 1;
                                    if (char_idx == 25) begin
                                        char_idx <= 0;
                                        last_sent <= 16'h9500;
                                    end else begin
                                        last_sent <= TEXT_INIT;
                                    end
                                end else begin
                                    last_sent <= TEXT_INIT;
                                end
                            end else begin
                                last_sent <= TEXT_INIT;
                            end
                            delay_cnt <= 100;
                        end
                        16'h9500: begin
                            delay_cnt <= 48000000; // 4s zakasnitev
                            last_sent <= 16'h9501;
                        end
                        16'h9501: begin
                            if (delay_cnt == 0) begin
                                state <= 6;     // Vrnitev v mirovanje/polnjenje
                                last_sent <= 16'hF0;
                                delay_cnt <= 100;
                            end else begin
                                delay_cnt <= delay_cnt - 1;
                            end
                        end
                    endcase
                end else if (start_out) begin
                    start_out <= 0;
                end else if (sending && !spi_busy) begin
                    sending <= 0;
                    delay_cnt <= 100;
                    timeout_cnt <= 0;
                end else if (sending) begin
                    timeout_cnt <= timeout_cnt + 1;
                    if (timeout_cnt >= 2400) begin
                        sending <= 0;
                        delay_cnt <= 100;
                        timeout_cnt <= 0;
                    end
                end else if (delay_cnt != 0) begin
                    delay_cnt <= delay_cnt - 1;
                end
            end
        endcase
    end
end

endmodule