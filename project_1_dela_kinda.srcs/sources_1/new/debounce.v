`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/10/2025 01:30:24 PM
// Design Name: 
// Module Name: Debounce
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module debounce(
    input wire iw_clk, 
    input wire iw_button, 
    output wire ow_pressed 
    );
    
    localparam TIME_10ms = 120_000; 
    
    reg r_pressed; 
    reg [22:0] r23_counter; 
    
    assign ow_pressed = r_pressed; 
    
    initial begin 
        r_pressed <= 0; 
        r23_counter <= 0; 
    end 
    
    always @ ( posedge iw_clk ) begin 
        if ( r_pressed == 0 ) begin 
            if ( iw_button == 1 ) begin 
                r23_counter <= r23_counter+1;
                
                if ( r23_counter >= TIME_10ms ) begin 
                    r_pressed  <= 1; 
                    r23_counter <= 0; 
                end 
             end
             
             else 
                r23_counter <= 0; 
       end  
       else if ( r_pressed == 1) begin 
                if ( iw_button == 0) begin 
                    r23_counter <= r23_counter+1;
                    
                    if  ( r23_counter >= TIME_10ms ) begin
                    
                        r_pressed <= 0; 
                        r23_counter <= 0; 
                    end 
                 end
                 
                 else 
                    r23_counter <= 0; 
            end
    end          
                 
endmodule
