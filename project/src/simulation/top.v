module top; reg [2:0] dut_oc; reg [3:0] dut_a; reg [3:0] dut_b; wire [3:0] dut_f; reg dut_clk, dut_rst_n; reg [3:0] dut_in; reg dut_cl, dut_ld, dut_inc, dut_dec, dut_sr, dut_ir, dut_sl, dut_il; wire [3:0] dut_out; alu dut_alu(.oc(dut_oc), .a(dut_a), .b(dut_b), .f(dut_f));
register dut_reg(.clk(dut_clk), .rst_n(dut_rst_n), .cl(dut_cl), .ld(dut_ld), .in(dut_in), .inc(dut_inc), .dec(dut_dec), .sr(dut_sr), .ir(dut_ir), .sl(dut_sl), .il(dut_il), .out(dut_out));

//trebace za for petlju
integer i;

initial begin
    //simuliraj za sve moguce vrednosti
    for (i = 0; i < 2**11; i = i + 1) begin
        {dut_oc, dut_a, dut_b} = i;
        #5;
    end
    //ne treba da se prekine simulacija, vec zaustavi
    $stop;
end

initial begin
    dut_rst_n = 1'b0;
    dut_clk   = 1'b0;
    forever begin
        #5 dut_clk = ~dut_clk;
    end
end

initial begin
    #10300;
    dut_in                                                             = 4'h0;
    {dut_cl, dut_ld, dut_inc, dut_dec, dut_sr, dut_ir, dut_sl, dut_il} = 8'h00;
    #7 dut_rst_n                                                       = 1'b1;
    
    //generisnje 1000 slucajnih vrednosti
    repeat (1000) begin
        #10;
        dut_in                                                             = $urandom % 16;
        {dut_cl, dut_ld, dut_inc, dut_dec, dut_sr, dut_ir, dut_sl, dut_il} = $urandom % 256;
    end
    $finish;
end

//na promenu bilo kog od portova iz alu treba ispis //moze i monitor ovde
always @(*) begin
    $display("time = %4d, oc = %d, a = %d, b = %d, f = %d" , $time, dut_oc, dut_a, dut_b, dut_f);
end
//na promenu samo izlaznog podatka
always @(dut_out) begin
    $display("time = %4d, cl = %d, ld = %d, inc = %d, dec = %d, sr = %d, ir = %d, sl = %d, il = %d, in = %d, out = %d", $time, dut_cl, dut_ld, dut_inc, dut_dec, dut_sr, dut_ir, dut_sl, dut_il, dut_in, dut_out);
end

endmodule
