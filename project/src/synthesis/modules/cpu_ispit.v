module cpu #(parameter ADDR_WIDTH = 6,
             parameter DATA_WIDTH = 16)
            (input clk,
             input rst_n,
             input [DATA_WIDTH - 1:0] mem,
             input [DATA_WIDTH - 1:0] in,
             input control,
             output reg status,
             output reg we,
             output [ADDR_WIDTH - 1:0] addr,
             output reg [DATA_WIDTH - 1:0] data,
             output [DATA_WIDTH - 1:0] out,
             output [ADDR_WIDTH - 1:0] pc,
             output [ADDR_WIDTH - 1:0] sp);
    
    //registri
    
    //Progtam counter
    reg pc_ld, pc_inc;
    reg [ADDR_WIDTH - 1:0] pc_in;
    
    register #(.DATA_WIDTH(6)) program_counter(
    .rst_n(rst_n),
    .clk(clk),
    .cl(1'b0),
    .ld(pc_ld),
    .in(pc_in),
    .inc(pc_inc),
    .dec(1'b0),
    .sr(1'b0),
    .ir(1'b0),
    .sl(1'b0),
    .il(1'b0),
    .out(pc)
    );
    
    //Stack pointer
    reg sp_ld, sp_inc, sp_dec;
    reg [ADDR_WIDTH - 1:0] sp_in;
    
    register #(.DATA_WIDTH(6)) stack_pointer(
    .rst_n(rst_n),
    .clk(clk),
    .cl(1'b0),
    .ld(sp_ld),
    .in(sp_in),
    .inc(sp_inc),
    .dec(sp_dec),
    .sr(1'b0),
    .ir(1'b0),
    .sl(1'b0),
    .il(1'b0),
    .out(sp)
    );
    
    //Memory adress registar
    reg mar_ld;
    reg [ADDR_WIDTH - 1:0] mar_in;
    wire [ADDR_WIDTH-1:0] mar_out;
    assign addr = mar_out;
    
    register #(.DATA_WIDTH(ADDR_WIDTH)) MAR_reg(
    .clk(clk),
    .rst_n(rst_n),
    .cl(1'b0),
    .ld(mar_ld),
    .in(mar_in),
    .inc(1'b0),
    .dec(1'b0),
    .sr(1'b0),
    .ir(1'b0),
    .sl(1'b0),
    .il(1'b0),
    .out(mar_out)
    );
    
    //Memory data registar
    reg mdr_ld;
    reg [DATA_WIDTH-1:0] mdr_in;
    wire [DATA_WIDTH-1:0] mdr_out;
    
    register #(.DATA_WIDTH(DATA_WIDTH)) MDR_reg(
    .clk(clk),
    .rst_n(rst_n),
    .cl(1'b0),
    .ld(mdr_ld),
    .in(mdr_in),
    .inc(1'b0),
    .dec(1'b0),
    .sr(1'b0),
    .ir(1'b0),
    .sl(1'b0),
    .il(1'b0),
    .out(mdr_out)
    );
    
    //Instruction registri
    
    //opcde, operandi x,y,z
    reg ir_high_ld, ir_high_inc;
    wire [DATA_WIDTH - 1:0] ir_high_in;
    wire [DATA_WIDTH - 1:0] ir_high; //ovde ide 1. bajt
    
    assign ir_high_in = mdr_out;
    
    register #(.DATA_WIDTH(16)) ir__high(
    .rst_n(rst_n),
    .clk(clk),
    .cl(1'b0),
    .ld(ir_high_ld),
    .in(ir_high_in),
    .inc(ir_high_inc),
    .dec(1'b0),
    .sr(1'b0),
    .ir(1'b0),
    .sl(1'b0),
    .il(1'b0),
    .out(ir_high)
    );
    
    //drugi bajt instrukcije po potrebi
    reg ir_low_ld, ir_low_inc;
    wire [DATA_WIDTH - 1:0] ir_low_in;
    wire [DATA_WIDTH - 1:0] ir_low; //ovde ide 2. bajt ako zatreba
    
    assign ir_low_in = mdr_out;
    
    register #(.DATA_WIDTH(16)) ir__low(
    .rst_n(rst_n),
    .clk(clk),
    .cl(1'b0),
    .ld(ir_low_ld),
    .in(ir_low_in),
    .inc(ir_low_inc),
    .dec(1'b0),
    .sr(1'b0),
    .ir(1'b0),
    .sl(1'b0),
    .il(1'b0),
    .out(ir_low)
    );
    
    //Akomulator
    reg alu_ld;
    reg [DATA_WIDTH-1:0] alu_in;
    wire [DATA_WIDTH-1:0] alu_out;
    
    register #(.DATA_WIDTH(DATA_WIDTH)) akomulator(
    .clk(clk),
    .rst_n(rst_n),
    .cl(1'b0),
    .ld(alu_ld),
    .in(alu_in),
    .inc(1'b0),
    .dec(1'b0),
    .sr(1'b0),
    .ir(1'b0),
    .sl(1'b0),
    .il(1'b0),
    .out(alu_out)
    );
    
    //Alu jedinica
    reg [DATA_WIDTH - 1:0] alu_a;
    reg [DATA_WIDTH - 1:0] alu_b;
    wire [DATA_WIDTH - 1:0] alu_f;
    reg [2:0] alu_oc;
    
    alu #(.DATA_WIDTH(16)) alu_unit(
    .oc(alu_oc),
    .a(alu_a),
    .b(alu_b),
    .f(alu_f)
    );
    
    //Kodiranje instrukcija
    localparam MOV  = 4'b0000;
    localparam ADD  = 4'b0001;
    localparam SUB  = 4'b0010;
    localparam MUL  = 4'b0011;
    localparam DIV  = 4'b0100;
    localparam IN   = 4'b0111;
    localparam OUT  = 4'b1000;
    localparam STOP = 4'b1111;
    
    //Kodiranje stanja
    localparam SETUP  = 3'b000;
    localparam FETCH  = 3'b001;
    localparam DECODE = 3'b010;
    localparam EXE1   = 3'b100;
    localparam EXE2   = 3'b101;
    localparam FINISH = 3'b111;
    
    //pomocni registri
    reg status_next;
    reg [2:0] state_reg, state_next;
    reg [DATA_WIDTH - 1:0] out_reg, out_next; //sekvencijalna logika
    assign out = out_reg;
    
    integer cnt_reg, cnt_next; //brojac takta
    
    wire [3:0] opcode = ir_high[15:12]; //kod instrukcije
    
    wire [3:0] X = ir_high[11:8]; //operand X
    wire [3:0] Y = ir_high[7:4];
    wire [3:0] Z = ir_high[3:0];
    
    //uslov za instrukciju od 2 reci (neki izraz kasnije)
    reg opcode2 = 1'b0; //za sad uvek 0, moguca modifikacija
    
    //sekvencijalna logika
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            state_reg <= SETUP;
            cnt_reg   <= 1'b0;
            out_reg   <= 16'h0000;
            status    <= 1'b0;
        end
        else begin
            cnt_reg   <= cnt_next;
            state_reg <= state_next;
            out_reg   <= out_next;
            status    <= status_next;
        end
        
    end
    
    //kombinaciona logika
    always @(*) begin
        
        //ulazni signali
        we     = 1'b0;
        //addr = {(ADDR_WIDTH){1'b0}};
        data   = {(DATA_WIDTH){1'b0}};
        //rregistri
        {pc_ld, pc_inc}                                  = 2'b00;
        pc_in                                            = {(ADDR_WIDTH){1'b0}};
        {sp_ld, sp_inc}                                  = 2'b00;
        sp_in                                            = {(ADDR_WIDTH){1'b0}};
        {ir_high_ld, ir_high_inc, ir_low_ld, ir_low_inc} = 4'h0;
        {mar_ld, mdr_ld}                                 = 2'b00;
        mar_in                                           = {(ADDR_WIDTH){1'b0}};
        mdr_in                                           = {(DATA_WIDTH){1'b0}};
        {alu_ld, alu_oc}                                 = 4'h0;
        alu_a                                            = {(DATA_WIDTH){1'b0}};
        alu_b                                            = {(DATA_WIDTH){1'b0}};
        alu_in                                           = {(DATA_WIDTH){1'b0}};
        //pomocni registri
        cnt_next    = cnt_reg;
        state_next  = state_reg;
        out_next    = out_reg;
        status_next = status;
        
        case (state_reg)
            SETUP : begin
                pc_in      = {{(ADDR_WIDTH -4){1'b0}}, 4'b1000}; // na pocetku PC      = 8
                pc_ld      = 1'b1;
                sp_in      = {(ADDR_WIDTH){1'b1}}; //na pocetku SP      = 63
                sp_ld      = 1'b1;
                state_next = FETCH;
                cnt_next   = 0;
            end
            
            FETCH: begin
                we                                                       = 1'b0; //citamo iz memorije
                //{mar_ld, mdr_ld, pc_ld, pc_inc, ir_high_ld, ir_low_ld} = 6'b000000;
                
                case (cnt_reg)
                    0: begin
                        //prvi takt - stavi pc na magistralu, pripremi za citanje
                        mar_in     = pc;
                        mar_ld     = 1'b1;
                        pc_inc     = 1'b1;
                        cnt_next   = 1'b1;
                        state_next = FETCH;
                    end
                    1: begin
                        mdr_in     = mem;
                        mdr_ld     = 1'b1;
                        cnt_next   = 2;
                        state_next = FETCH;
                    end
                    2: begin
                        //drugi takt - ucitaj 1. rec instrukcije sa mdr u ir_high
                        ir_high_ld = 1'b1;
                        //da li treba da se ucita i 2. rec ili mozemo na decode
                        if (opcode2) begin
                            cnt_next   = 3;
                            state_next = FETCH;
                        end
                        else begin
                            cnt_next   = 0;
                            state_next = DECODE;
                        end
                    end
                    3: begin
                        //treci takt - stavi pc na magistralu, pripremi za citanje 2. reci
                        mar_in     = pc;
                        mar_ld     = 1'b1;
                        pc_inc     = 1'b1;
                        cnt_next   = 4;
                        state_next = FETCH;
                    end
                    4: begin
                        mdr_in     = mem;
                        mdr_ld     = 1'b1;
                        cnt_next   = 5;
                        state_next = FETCH;
                    end
                    5: begin
                        //peti takt - ucitaj 2. rec u ir_low
                        ir_low_ld  = 1'b1;
                        cnt_next   = 0;
                        state_next = DECODE;
                    end
                    default: begin
                        cnt_next   = 1'b0;
                        state_next = SETUP;
                    end
                endcase
            end
            DECODE: begin
                case (ir_high[15:12])
                    MOV: begin
                        if (Z == 4'b0000) begin
                            //direktno adresiranje
                            if (ir_high[7] == 1'b0) begin
                                case (cnt_reg)
                                    0: begin // MAR <- Y
                                        mar_in     = {{(ADDR_WIDTH -3){1'b0}},ir_high[6:4]};
                                        mar_ld     = 1'b1;
                                        we         = 1'b0;
                                        cnt_next   = 1;
                                        state_next = DECODE;
                                    end
                                    1: begin //MDR <- MEM[Y]
                                        mdr_in     = mem;
                                        mdr_ld     = 1'b1;
                                        cnt_next   = 2;
                                        state_next = DECODE;
                                    end
                                    2: begin
                                        alu_in     = mdr_out;
                                        alu_ld     = 1'b1;
                                        cnt_next   = 0;
                                        state_next = EXE1;
                                    end
                                endcase
                            end
                            //indirektno adresiranje
                            else if (ir_high[7] == 1'b1) begin
                                case (cnt_reg)
                                    0: begin // MAR <- Y (pokazivac)
                                        mar_in     = {{(ADDR_WIDTH -3){1'b0}},ir_high[6:4]};
                                        mar_ld     = 1'b1;
                                        we         = 1'b0;
                                        cnt_next   = 1'b1;
                                        state_next = DECODE;
                                    end
                                    1: begin // MDR <- adresa operanda MEM[Y]
                                        mdr_in     = mem;
                                        mdr_ld     = 1'b1;
                                        cnt_next   = 2;
                                        state_next = DECODE;
                                    end
                                    2: begin //MAR <- MDR
                                        mar_in     = mdr_out[ADDR_WIDTH - 1:0];
                                        mar_ld     = 1'b1;
                                        we         = 1'b0;
                                        cnt_next   = 3;
                                        state_next = DECODE;
                                    end
                                    3: begin //MDR <- MEM[MAR]
                                        mdr_in     = mem;
                                        mdr_ld     = 1'b1;
                                        cnt_next   = 4;
                                        state_next = DECODE;
                                    end
                                    4: begin //alu <- mdr
                                        alu_in     = mdr_out;
                                        alu_ld     = 1'b1;
                                        cnt_next   = 0;
                                        state_next = EXE1;
                                    end
                                endcase
                            end
                        end
                    end
                    ADD, SUB, MUL, DIV: begin // y  u mdr_out
                        case (cnt_reg)
                            0: begin
                                mar_in     = {{(ADDR_WIDTH -3){1'b0}},ir_high[6:4]};
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 1;
                                state_next = DECODE;
                            end
                            1: begin
                                mdr_in = mem;
                                mdr_ld = 1'b1;
                                if (ir_high[7] == 1'b0) begin
                                    //direktno adresiranje, mdr = operand
                                    cnt_next   = 0;
                                    state_next = EXE1;
                                end
                                else begin
                                    //indirektno, mdr = pointer
                                    cnt_next   = 2;
                                    state_next = DECODE;
                                end
                            end
                            2: begin //indirektno, mar <- mdr
                                mar_in     = mdr_out[ADDR_WIDTH - 1:0];
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 3;
                                state_next = DECODE;
                            end
                            3: begin//konacmo mdr <- operand (mem[mar])
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 0;
                                state_next = EXE1;
                            end
                        endcase
                    end
                    IN: begin
                        case (cnt_reg)
                            0: begin
                                mar_in = {{(ADDR_WIDTH -3){1'b0}},ir_high[10:8]};
                                mar_ld = 1'b1;
                                
                                status_next = 1'b1; //cekam na ulaz
                                if (control) begin   //cekaj da stigne podatak
                                    if (ir_high[11] == 0) begin
                                        //odmah upisi in na adresu X
                                        data = in;
                                        we   = 1'b1;
                                        //postavi status da je zavresno
                                        status_next = 1'b0;
                                        cnt_next    = 0;
                                        state_next  = FETCH;
                                        end else begin
                                            //indirektno
                                            we         = 1'b0;
                                            cnt_next   = 1;
                                            state_next = DECODE;
                                        end
                                        end else begin //i dalje nije stigao control
                                            we         = 1'b0;
                                            cnt_next   = 0;
                                            state_next = DECODE;
                                        end
                                    end
                                    1: begin //ovde ulazimo samo ako je control stavljen na 1
                                        //indirektno adresiranje, mdm sadrzi adresu
                                        mdr_in     = mem;
                                        mdr_ld     = 1'b1;
                                        cnt_next   = 2;
                                        state_next = DECODE;
                                    end
                                    2: begin //mar <- mdr
                                        mar_in     = mdr_out[ADDR_WIDTH -1:0];
                                        mar_ld     = 1'b1;
                                        we         = 1'b0;
                                        cnt_next   = 3;
                                        state_next = DECODE;
                                    end
                                    3: begin //upisi in gde treba, ako je control, ako ne vrti se
                                        status_next = 1'b1;
                                        if (control) begin
                                            data        = in;
                                            we          = 1'b1;
                                            status_next = 1'b0;
                                            cnt_next    = 0;
                                            state_next  = FETCH;
                                            end else begin
                                                we         = 1'b0;
                                                cnt_next   = 3;
                                                state_next = DECODE;
                                            end
                                        end
                                        
                        endcase
                    end
                    OUT: begin
                        case (cnt_reg)
                            0: begin //mar <- x
                                mar_in     = {{(ADDR_WIDTH -3){1'b0}},ir_high[10:8]};
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 1;
                                state_next = DECODE;
                            end
                            1: begin // mdr <- mem[mar]
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 2;
                                state_next = DECODE;
                            end
                            2: begin
                                if (ir_high[11] == 1'b0) begin
                                    //direktno
                                    out_next   = mdr_out;
                                    cnt_next   = 0;
                                    state_next = FETCH;
                                end
                                else begin //mar<-ponter
                                    mar_in     = mdr_out[ADDR_WIDTH -1:0];
                                    mar_ld     = 1'b1;
                                    we         = 1'b0;
                                    cnt_next   = 3;
                                    state_next = DECODE;
                                end
                            end
                            3: begin //indirektno mdr <- mem[mar]
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 4;
                                state_next = DECODE;
                            end
                            4: begin //indirektno, postavi out
                                out_next   = mdr_out;
                                cnt_next   = 0;
                                state_next = FETCH;
                            end
                        endcase
                    end
                    STOP: begin
                        case (cnt_reg)
                            0: begin
                                if (ir_high[11:8] == 4'b0000) begin
                                    //x je nula, nema ispisa
                                    cnt_next   = 0;
                                    state_next = EXE1;
                                end
                                else begin
                                    mar_in = {{(ADDR_WIDTH -3){1'b0}},ir_high[10:8]};
                                    mar_ld = 1'b1;
                                    we     = 1'b0;
                                    
                                    if (ir_high[11] == 1'b0) begin
                                        //direktno
                                        cnt_next   = 1;
                                        state_next = DECODE;
                                    end
                                    else begin
                                        cnt_next   = 2;
                                        state_next = DECODE;
                                    end
                                end
                                
                            end
                            1: begin //cuvaj vrednost sa adrese x
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 3;
                                state_next = DECODE;
                            end
                            2: begin //indirektno, iz mem vadimo adresu
                                mar_in     = mdr_out[ADDR_WIDTH -1:0];
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 1;
                                state_next = DECODE;
                            end
                            3: begin //ispis operand
                                out_next   = mdr_out;
                                cnt_next   = 0;
                                state_next = EXE1;
                            end
                        endcase
                    end
                    
                endcase //za decode
            end //za decode
            
            EXE1: begin
                case (ir_high[15:12])
                    MOV: begin
                        case (cnt_reg)
                            0: begin //MAR <- x
                                mar_in = {{(ADDR_WIDTH -3){1'b0}},ir_high[10:8]};
                                mar_ld = 1'b1;
                                we     = 1'b0;
                                //direktno ili indirektno
                                if (ir_high[11] == 1'b0) begin
                                    cnt_next = 1; //odmah upis
                                end
                                else begin
                                    cnt_next = 2;
                                end
                                state_next = EXE1;
                            end
                            1: begin //upisi podatak
                                data       = alu_out;
                                we         = 1'b1;
                                cnt_next   = 0;
                                state_next = FETCH;
                            end
                            2: begin //mdr <- mem[x]
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 3;
                                state_next = EXE1;
                            end
                            3: begin //mar <- mdr
                                mar_in     = mdr_out[ADDR_WIDTH - 1:0];
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 1;
                                state_next = EXE1;
                            end
                        endcase
                    end
                    ADD, SUB, MUL, DIV: begin
                        case (cnt_reg)
                            0: begin //mar <- z
                                mar_in     = {{(ADDR_WIDTH -3){1'b0}},ir_high[2:0]};
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                alu_a      = mdr_out;
                                cnt_next   = 1;
                                state_next = EXE1;
                            end
                            1: begin //mdr <- mem[z]
                                mdr_in = mem;
                                mdr_ld = 1'b1;
                                if (ir_high[3] == 1'b0) begin
                                    //direktno, z je spreman u mdr
                                    cnt_next   = 0;
                                    state_next = EXE2;
                                end
                                else begin
                                    //indirekto..
                                    cnt_next   = 2;
                                    state_next = EXE1;
                                end
                            end
                            2:  begin
                                mar_in     = mdr_out[ADDR_WIDTH - 1:0];
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 3;
                                state_next = EXE1;
                            end
                            3: begin
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 0;
                                state_next = EXE2;
                            end
                            
                        endcase
                    end
                    STOP: begin
                        case (cnt_reg)
                            0: begin
                                if (ir_high[7:4] == 4'b0000) begin
                                    //y je nula, nema ispisa
                                    cnt_next   = 0;
                                    state_next = EXE2;
                                end
                                else begin
                                    mar_in = {{(ADDR_WIDTH -3){1'b0}},ir_high[6:4]};
                                    mar_ld = 1'b1;
                                    we     = 1'b0;
                                    
                                    if (ir_high[7] == 1'b0) begin
                                        //direktno
                                        cnt_next   = 1;
                                        state_next = EXE1;
                                    end
                                    else begin
                                        cnt_next   = 2;
                                        state_next = EXE1;
                                    end
                                end
                                
                            end
                            1: begin //cuvaj vrednost sa adrese y
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 3;
                                state_next = EXE1;
                            end
                            2: begin //indirektno, iz mem vadimo adresu
                                mar_in     = mdr_out[ADDR_WIDTH -1:0];
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 1;
                                state_next = EXE1;
                            end
                            3: begin //ispis operand
                                out_next   = mdr_out;
                                cnt_next   = 0;
                                state_next = EXE2;
                            end
                        endcase
                    end
                endcase
            end //za exe1
            EXE2: begin
                case (ir_high[15:12])
                    ADD, SUB, MUL, DIV: begin
                        case (cnt_reg)
                            0: begin
                                alu_b = mdr_out;
                                case (ir_high[15:12])
                                    4'b0001: alu_oc = 3'b000; //add
                                    4'b0010: alu_oc = 3'b001; //sub
                                    4'b0011: alu_oc = 3'b010; //mul
                                    default: alu_oc = 3'b000;
                                endcase
                                if (ir_high[15:12] == 4'b0100) begin //div
                                    cnt_next   = 0;
                                    state_next = FETCH;
                                end
                                else begin
                                    mar_in     = {{(ADDR_WIDTH -3){1'b0}},ir_high[10:8]};//na x upsujemo
                                    mar_ld     = 1'b1;
                                    we         = 1'b0;
                                    cnt_next   = 1;
                                    state_next = EXE2;
                                end
                            end
                            1: begin
                                data       = alu_f;
                                we         = 1'b1;
                                cnt_next   = 0;
                                state_next = FETCH;
                            end
                        endcase
                    end
                    STOP: begin
                        case (cnt_reg)
                            0: begin
                                if (ir_high[3:0] == 4'b0000) begin
                                    //z je nula, nema ispisa
                                    cnt_next   = 0;
                                    state_next = FINISH;
                                end
                                else begin
                                    mar_in = {{(ADDR_WIDTH -3){1'b0}},ir_high[2:0]};
                                    mar_ld = 1'b1;
                                    we     = 1'b0;
                                    
                                    if (ir_high[3] == 1'b0) begin
                                        //direktno
                                        cnt_next   = 1;
                                        state_next = EXE2;
                                    end
                                    else begin
                                        cnt_next   = 2;
                                        state_next = EXE2;
                                    end
                                end
                                
                            end
                            1: begin //cuvaj vrednost sa adrese y
                                mdr_in     = mem;
                                mdr_ld     = 1'b1;
                                cnt_next   = 3;
                                state_next = EXE2;
                            end
                            2: begin //indirektno, iz mem vadimo adresu
                                mar_in     = mdr_out[ADDR_WIDTH -1:0];
                                mar_ld     = 1'b1;
                                we         = 1'b0;
                                cnt_next   = 1;
                                state_next = EXE2;
                            end
                            3: begin //ispis operand
                                out_next   = mdr_out;
                                cnt_next   = 0;
                                state_next = FINISH;
                            end
                        endcase
                    end//za stop
                endcase
            end //za exe2
            
            FINISH: begin
                $finish;
            end
            
        endcase //za stanja
    end //za kombinacionu logiku
    
endmodule
