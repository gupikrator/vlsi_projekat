module scan_codes (input clk,
                   input rst_n,
                   input [15:0] code,     //2 bajta sa tastature
                   input status,          //zapravo control
                   output reg control,    //1 kada dodje novi broj
                   output reg [3:0] num);
    
    //pomocni registri
    reg [3:0] num_next;
    reg control_next;
    reg digit_found;
    
    //sekvencijalna logika
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            num     <= 4'h0;
            control <= 1'b0;
        end
        else begin
            num     <= num_next;
            control <= control_next;
        end
    end
    
    //kombinaciona logika
    always @(*) begin
        num_next     = num;
        control_next = control;
        digit_found  = 1'b0;
        
        if (status) begin
            // da li je uneto F0 xx
            if (code[15:8] == 8'hF0) begin
                digit_found = 1'b1;
                case(code[7:0])
                    8'h45: num_next = 4'd0;
                    8'h16: num_next = 4'd1;
                    8'h1E: num_next = 4'd2;
                    8'h26: num_next = 4'd3;
                    8'h25: num_next = 4'd4;
                    8'h2E: num_next = 4'd5;
                    8'h36: num_next = 4'd6;
                    8'h3D: num_next = 4'd7;
                    8'h3E: num_next = 4'd8;
                    8'h46: num_next = 4'd9;
                    default: begin
                        num_next    = num; //u slucaju da je nesto levo
                        digit_found = 1'b0;
                    end
                endcase
                //kad prepozna cifru, signaliziraj novi broj
                if (digit_found) begin
                    control_next = 1'b1;
                end
                
            end
        end
        else begin //ako status = 0 i control = 0
            control_next = 1'b0;
        end
    end
endmodule
