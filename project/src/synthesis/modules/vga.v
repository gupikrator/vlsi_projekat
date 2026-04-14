module vga (input clk,
            input rst_n,
            input [23:0] code,
            output reg hsync,
            output reg vsync,
            output reg [3:0] red,
            output reg [3:0] green,
            output reg [3:0] blue);
    
    //pomocni registri
    reg [9:0] h_count, h_count_next;
    reg [9:0] v_count, v_count_next;
    
    reg hsync_next, vsync_next;
    reg [3:0] red_next, green_next, blue_next;
    
    //sekvencijalna logika
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            h_count <= 10'd0;
            v_count <= 10'd0;
            hsync   <= 1'b1;
            vsync   <= 1'b1;
            red     <= 4'h0;
            green   <= 4'h0;
            blue    <= 4'h0;
        end
        else begin
            h_count <= h_count_next;
            v_count <= v_count_next;
            hsync   <= hsync_next;
            vsync   <= vsync_next;
            red     <= red_next;
            green   <= green_next;
            blue    <= blue_next;
        end
    end
    
    //kombinaciona logika
    always @(*) begin
        if (h_count == 639) begin //horizontalno do kraja
            h_count_next = 10'd0;
            //kreni novi red ako nisi na poslednjem
            if (v_count == 479) begin
                v_count_next = 10'd0;
            end
            else begin
                v_count_next = v_count + 1;
            end
            end else begin
            h_count_next = h_count + 1;
            v_count_next = v_count;
        end
        //sync signali
        hsync_next = ~h_count[9];
        vsync_next = ~v_count[8];
        //gledaj da li smo levo ili desno za boju
        if (h_count < 320) begin //leva polovina - boja sa visih bitova
            red_next   = code[23:20];
            green_next = code[19:16];
            blue_next  = code[15:12];
            end else begin
            red_next   = code[11:8];
            green_next = code[7:4];
            blue_next  = code[3:0];
        end
    end
endmodule
