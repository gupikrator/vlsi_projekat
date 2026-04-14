module color_codes (input [5:0] num,
                    output reg [23:0] code);

wire [3:0] tens, ones;
reg [11:0] color_tens, color_ones;

bcd bcd_inst(.in(num), .ones(ones), .tens(tens));

always @(*) begin
    color_tens = 12'h000;
    color_ones = 12'h000;
    
    case (tens)
        4'h0: color_tens = 12'h000; //crna
        4'h1: color_tens = 12'hF00; //crvena
        4'h2: color_tens = 12'hF80; //narandzasta
        4'h3: color_tens = 12'hFF0; //zuta
        4'h4: color_tens = 12'h0F0; //zelena
        4'h5: color_tens = 12'h0FF; //cijan
        4'h6: color_tens = 12'h08F; //svetloplava
        4'h7: color_tens = 12'h00F; //plava
        4'h8: color_tens = 12'hF0F; //magenta
        4'h9: color_tens = 12'hFFF; //bela
    endcase
    
    case (ones)
        4'h0: color_ones = 12'h000; //crna
        4'h1: color_ones = 12'hF00; //crvena
        4'h2: color_ones = 12'hF80; //narandzasta
        4'h3: color_ones = 12'hFF0; //zuta
        4'h4: color_ones = 12'h0F0; //zelena
        4'h5: color_ones = 12'h0FF; //cijan
        4'h6: color_ones = 12'h08F; //svetloplava
        4'h7: color_ones = 12'h00F; //plava
        4'h8: color_ones = 12'hF0F; //magenta
        4'h9: color_ones = 12'hFFF; //bela
    endcase
    
    code = {color_tens, color_ones};
end

endmodule
