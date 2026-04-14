module ps2 (input clk,
            input rst_n,
            input ps2_clk,
            input ps2_data,
            output reg [15:0] code);
    wire ps2_fall; //1 na opadajucu ivicu ps2_clk
    reg [15:0] code_next;
    reg [3:0] cnt_reg, cnt_next; //brojac bitova
    reg [3:0] shift_reg, shift_next;
    reg [7:0] last_reg, last_next; //poslednji primljeni bajt
    reg [7:0] prev_reg, prev_next; //prethodni primljeni bajt
    
    red ps2_red(.clk(clk), .rst_n(rst_n), .in(~ps2_clk), .out(ps2_fall)); //invertovan ps2_clk na in!
    
    //sekvencijalna logika
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            cnt_reg   <= 4'h0;
            shift_reg <= 8'h00;
            last_reg  <= 8'h00;
            prev_reg  <= 8'h00;
            code      <= 16'h0000;
        end
        else begin
            cnt_reg   <= cnt_next;
            shift_reg <= shift_next;
            last_reg  <= last_next;
            prev_reg  <= prev_next;
            code      <= code_next;
        end
    end
    
    //kombinaciona logika
    always @(*) begin
        cnt_next   = cnt_reg;
        shift_next = shift_reg;
        last_next  = last_reg;
        prev_next  = prev_reg;
        code_next  = code;
        
        if (ps2_fall) begin
            case (cnt_reg)
                0: cnt_next = cnt_reg + 1'b1;
                1,2,3,4,5,6,7,8: begin
                    //siftovanje LSB first
                    shift_next = {ps2_data, shift_reg[7:1]};
                    cnt_next   = cnt_reg + 1'b1;
                end
                9: cnt_next = cnt_reg + 1'b1;
                10: begin
                    prev_next = last_reg;
                    last_next = shift_reg;
                    code_next = {prev_next, last_next};
                    cnt_next  = 4'h0;
                end
            endcase
        end
    end
    
endmodule
