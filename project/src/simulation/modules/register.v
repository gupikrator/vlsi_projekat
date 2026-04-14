module register (clk,
                 rst_n,
                 cl,
                 ld,
                 in,
                 inc,
                 dec,
                 sr,
                 ir,
                 sl,
                 il,
                 out);
    
    input clk, rst_n, cl, ld;
    input [3:0] in;
    input inc, dec, sr, ir, sl, il;
    output [3:0] out;
    
    //pomocni registri za out
    reg [3:0] out_reg, out_next;
    
    //kontinualna dodela
    assign out = out_reg;
    
    //sekvencijalna logika
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n)
            out_reg <= 4'h0;
        else
            out_reg <= out_next;
    end
    
    //kombinaciona logika
    always @(*) begin
        out_next = out_reg;
        //operacije su sledeceg prioriteta: cl,ld,inc,dec,sr,sl
        if (cl)
            out_next = 4'h0;
        else if (ld)
            out_next = in;
        else if (inc)
            out_next = out_reg + 1;
        else if (dec)
            out_next = out_reg - 1;
        else if (sr)
            out_next = {ir, out_reg[3:1]};
        else if (sl)
            out_next = {out_reg[2:0], il};
            end
        
        endmodule
