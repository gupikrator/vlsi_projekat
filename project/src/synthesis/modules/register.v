module register #(parameter DATA_WIDTH = 16)
                 (clk,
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
    input [DATA_WIDTH - 1:0] in;
    input inc, dec, sr, ir, sl, il;
    output [DATA_WIDTH - 1:0] out;
    
    //pomocni registri za out
    reg [DATA_WIDTH - 1:0] out_reg, out_next;
    
    //kontinualna dodela
    assign out = out_reg;
    
    //sekvencijalna logika
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n)
            out_reg <= {DATA_WIDTH{1'b0}};
        else
            out_reg <= out_next;
    end
    
    //kombinaciona logika
    always @(*) begin
        out_next = out_reg;
        //operacije su sledeceg prioriteta: cl,ld,inc,dec,sr,sl
        if (cl)
            out_next = {DATA_WIDTH{1'b0}};
        else if (ld)
            out_next = in;
        else if (inc)
            out_next = out_reg + 1;
        else if (dec)
            out_next = out_reg - 1;
        else if (sr)
            out_next = {ir, out_reg[DATA_WIDTH - 1:1]};
        else if (sl)
            out_next = {out_reg[DATA_WIDTH - 2:0], il};
            end
        
        endmodule
