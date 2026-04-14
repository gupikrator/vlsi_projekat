module top #(parameter DIVISOR = 50000000,
             parameter FILE_NAME = "mem_init.mif",
             parameter ADDR_WIDTH = 6,
             parameter DATA_WIDTH = 16)
            (input clk,
             input rst_n,
             input [2:0] btn,
             input [8:0] sw,
             output [9:0] led,
             output [27:0] hex);
    //usporeni signal takta
    wire clk_slowed;
    clk_div #(DIVISOR) clk_div_inst(.clk(clk), .rst_n(rst_n), .out(clk_slowed));
    
    // asinhroni reset na sw[9]
    //wire rst_n;
    //assign rst_n = sw[9];
    
    // memorija
    wire we;
    wire [ADDR_WIDTH - 1:0] addr;
    wire [DATA_WIDTH -1: 0] data;
    wire [DATA_WIDTH - 1:0] mem_out;
    memory memory_inst(.clk(clk_slowed), .we(we), .addr(addr), .data(data), .out(mem_out));
    
    wire [ADDR_WIDTH - 1:0] pc, sp;
    wire [3:0] sp_ones, sp_tens;
    wire [3:0] pc_ones, pc_tens;
    
    bcd bcd_sp(.in(sp), .ones(sp_ones), .tens(sp_tens));
    bcd bcd_pc(.in(pc), .ones(pc_ones), .tens(pc_tens));
    
    //ps i sp na displej hex[27:0]
    ssd ssd_sp_tens(.in(sp_tens), .out(hex[27:21]));
    ssd ssd_sp_ones(.in(sp_ones), .out(hex[20:14]));
    ssd ssd_pc_tens(.in(pc_tens), .out(hex[13:7]));
    ssd ssd_pc_ones(.in(pc_ones), .out(hex[6:0]));
    
    //izlaz led[4:0]
    wire [DATA_WIDTH - 1:0] proc_out;
    assign led[4:0] = proc_out[4:0];
    
    //procesor
    cpu #(ADDR_WIDTH, DATA_WIDTH) cpu_inst(
    .clk(clk_slowed),
    .rst_n(rst_n),
    .mem(mem_out),
    .in({{(DATA_WIDTH-4){1'b0}}, {sw[3:0]}}),
    .we(we),
    .addr(addr),
    .data(data),
    .out(proc_out),
    .pc(pc),
    .sp(sp)
    );
    
endmodule
