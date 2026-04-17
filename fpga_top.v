// =============================================================================
//  fpga_top.v  —  FPGA Demo Wrapper
//  PMDC Motor Fault Detection — SVM Inference Core
//
//  Board: Basys3 or Nexys A7 (100 MHz onboard clock)
//
//  4 feature vectors hardcoded directly from tb_vectors.txt (exact match):
//    Line 1 → class 0  Healthy
//    Line 7 → class 1  Fault 1 (Ra increase)
//    Line 2 → class 2  Fault 2 (Friction)
//    Line 3 → class 3  Fault 3 (Load torque)
//
//  Controls:
//    SW0   — reset (active high)
//    btnR  — next sample (0→1→2→3→0)
//    btnL  — prev sample
//    btnC  — trigger inference
//
//  LED output:
//    LED[1:0]  predicted class  (00=H  01=F1  10=F2  11=F3)
//    LED[3:2]  expected class   (same encoding — compare visually)
//    LED[4]    result ready
//    LED[5]    mismatch flag    (1 = wrong prediction)
//    LED[9:8]  sample selector  (binary 00–11)
//    LED[12]   Healthy won vote
//    LED[13]   Fault1  won vote
//    LED[14]   Fault2  won vote
//    LED[15]   Fault3  won vote
//
//  7-segment (rightmost digit):
//    Before inference : shows selected sample number 0/1/2/3
//    After correct    : shows predicted class  0/1/2/3
//    After mismatch   : shows E
// =============================================================================

`timescale 1ns/1ps

module fpga_top (
    input  wire        clk,
    input  wire        btnC,
    input  wire        btnR,
    input  wire        btnL,
    input  wire        sw0,

    output wire [15:0] led,
    output wire [6:0]  seg,
    output wire [3:0]  an
);

    wire rst_n = ~sw0;

    // -------------------------------------------------------------------------
    // Hardcoded samples — values taken exactly from tb_vectors.txt
    // -------------------------------------------------------------------------

    // Line 1 — class 0 (Healthy)
    localparam signed [31:0] S0_F0  =  32'sd542110;
    localparam signed [31:0] S0_F1  = -32'sd541765;
    localparam signed [31:0] S0_F2  =  32'sd541766;
    localparam signed [31:0] S0_F3  =  32'sd574076;
    localparam signed [31:0] S0_F4  = -32'sd541765;
    localparam signed [31:0] S0_F5  = -32'sd1827978;
    localparam signed [31:0] S0_F6  = -32'sd3949404;
    localparam signed [31:0] S0_F7  = -32'sd6569152;
    localparam signed [31:0] S0_F8  =  32'sd5419851;
    localparam signed [31:0] S0_F9  = -32'sd9517836;
    localparam signed [31:0] S0_F10 = -32'sd8209230;
    localparam signed [31:0] S0_F11 = -32'sd1871887;
    localparam signed [31:0] S0_F12 = -32'sd492033;
    localparam signed [31:0] S0_F13 = -32'sd293183;
    localparam signed [31:0] S0_F14 = -32'sd230663;
    localparam        [1:0]  S0_EXP =  2'd0;

    // Line 7 — class 1 (Fault 1: Ra increase)
    localparam signed [31:0] S1_F0  =  32'sd541014;
    localparam signed [31:0] S1_F1  = -32'sd541765;
    localparam signed [31:0] S1_F2  =  32'sd541766;
    localparam signed [31:0] S1_F3  = -32'sd15202031;
    localparam signed [31:0] S1_F4  = -32'sd541765;
    localparam signed [31:0] S1_F5  = -32'sd4300073;
    localparam signed [31:0] S1_F6  = -32'sd828352;
    localparam signed [31:0] S1_F7  = -32'sd6570108;
    localparam signed [31:0] S1_F8  =  32'sd2960541;
    localparam signed [31:0] S1_F9  = -32'sd7657446;
    localparam signed [31:0] S1_F10 = -32'sd8864478;
    localparam signed [31:0] S1_F11 = -32'sd2513746;
    localparam signed [31:0] S1_F12 = -32'sd1130583;
    localparam signed [31:0] S1_F13 = -32'sd908529;
    localparam signed [31:0] S1_F14 = -32'sd817156;
    localparam        [1:0]  S1_EXP =  2'd1;

    // Line 2 — class 2 (Fault 2: Friction increase)
    localparam signed [31:0] S2_F0  =  32'sd541570;
    localparam signed [31:0] S2_F1  = -32'sd541765;
    localparam signed [31:0] S2_F2  =  32'sd541766;
    localparam signed [31:0] S2_F3  = -32'sd5136719;
    localparam signed [31:0] S2_F4  = -32'sd541765;
    localparam signed [31:0] S2_F5  = -32'sd1732921;
    localparam signed [31:0] S2_F6  =  32'sd918156;
    localparam signed [31:0] S2_F7  = -32'sd4337152;
    localparam signed [31:0] S2_F8  = -32'sd9567891;
    localparam signed [31:0] S2_F9  =  32'sd5312055;
    localparam signed [31:0] S2_F10 = -32'sd10250062;
    localparam signed [31:0] S2_F11 = -32'sd2858428;
    localparam signed [31:0] S2_F12 = -32'sd1476031;
    localparam signed [31:0] S2_F13 = -32'sd1244971;
    localparam signed [31:0] S2_F14 = -32'sd1141614;
    localparam        [1:0]  S2_EXP =  2'd2;

    // Line 3 — class 3 (Fault 3: Load torque)
    localparam signed [31:0] S3_F0  =  32'sd541541;
    localparam signed [31:0] S3_F1  = -32'sd541765;
    localparam signed [31:0] S3_F2  =  32'sd541766;
    localparam signed [31:0] S3_F3  = -32'sd7610793;
    localparam signed [31:0] S3_F4  = -32'sd541765;
    localparam signed [31:0] S3_F5  =  32'sd7479160;
    localparam signed [31:0] S3_F6  = -32'sd18299897;
    localparam signed [31:0] S3_F7  = -32'sd6662205;
    localparam signed [31:0] S3_F8  =  32'sd21689874;
    localparam signed [31:0] S3_F9  = -32'sd15567391;
    localparam signed [31:0] S3_F10 =  32'sd26957022;
    localparam signed [31:0] S3_F11 =  32'sd3032263;
    localparam signed [31:0] S3_F12 =  32'sd271697;
    localparam signed [31:0] S3_F13 = -32'sd427797;
    localparam signed [31:0] S3_F14 = -32'sd640990;
    localparam        [1:0]  S3_EXP =  2'd3;

    // -------------------------------------------------------------------------
    // Button debounce — 20 ms @ 100 MHz = 2,000,000 cycles
    // Two-FF synchroniser + stable-for-20ms counter, rising-edge pulse output
    // -------------------------------------------------------------------------
    localparam DEBOUNCE_MAX = 20'd2_000_000;

    reg [19:0] db_cntC, db_cntR, db_cntL;
    reg btnC_sync0, btnC_sync1, btnC_db, btnC_prev;
    reg btnR_sync0, btnR_sync1, btnR_db, btnR_prev;
    reg btnL_sync0, btnL_sync1, btnL_db, btnL_prev;

    always @(posedge clk) begin
        btnC_sync0 <= btnC; btnC_sync1 <= btnC_sync0;
        btnR_sync0 <= btnR; btnR_sync1 <= btnR_sync0;
        btnL_sync0 <= btnL; btnL_sync1 <= btnL_sync0;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            db_cntC <= 0; btnC_db <= 0;
            db_cntR <= 0; btnR_db <= 0;
            db_cntL <= 0; btnL_db <= 0;
        end else begin
            if (btnC_sync1 != btnC_db) begin
                if (db_cntC == DEBOUNCE_MAX-1) begin btnC_db <= btnC_sync1; db_cntC <= 0; end
                else db_cntC <= db_cntC + 1;
            end else db_cntC <= 0;

            if (btnR_sync1 != btnR_db) begin
                if (db_cntR == DEBOUNCE_MAX-1) begin btnR_db <= btnR_sync1; db_cntR <= 0; end
                else db_cntR <= db_cntR + 1;
            end else db_cntR <= 0;

            if (btnL_sync1 != btnL_db) begin
                if (db_cntL == DEBOUNCE_MAX-1) begin btnL_db <= btnL_sync1; db_cntL <= 0; end
                else db_cntL <= db_cntL + 1;
            end else db_cntL <= 0;
        end
    end

    always @(posedge clk) begin
        btnC_prev <= btnC_db;
        btnR_prev <= btnR_db;
        btnL_prev <= btnL_db;
    end

    wire btnC_pulse = btnC_db & ~btnC_prev;
    wire btnR_pulse = btnR_db & ~btnR_prev;
    wire btnL_pulse = btnL_db & ~btnL_prev;

    // -------------------------------------------------------------------------
    // Sample selector
    // -------------------------------------------------------------------------
    reg [1:0] sample_sel;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)          sample_sel <= 2'd0;
        else if (btnR_pulse) sample_sel <= sample_sel + 2'd1;
        else if (btnL_pulse) sample_sel <= sample_sel - 2'd1;
    end

    // -------------------------------------------------------------------------
    // Feature MUX
    // -------------------------------------------------------------------------
    reg signed [31:0] feat_data_0, feat_data_1, feat_data_2, feat_data_3, feat_data_4;
    reg signed [31:0] feat_data_5, feat_data_6, feat_data_7, feat_data_8, feat_data_9;
    reg signed [31:0] feat_data_10, feat_data_11, feat_data_12, feat_data_13, feat_data_14;
    reg [1:0] expected_class;

    always @(*) begin
        case (sample_sel)
            2'd0: begin
                feat_data_0=S0_F0; feat_data_1=S0_F1; feat_data_2=S0_F2;
                feat_data_3=S0_F3; feat_data_4=S0_F4; feat_data_5=S0_F5;
                feat_data_6=S0_F6; feat_data_7=S0_F7; feat_data_8=S0_F8;
                feat_data_9=S0_F9; feat_data_10=S0_F10; feat_data_11=S0_F11;
                feat_data_12=S0_F12; feat_data_13=S0_F13; feat_data_14=S0_F14;
                expected_class = S0_EXP;
            end
            2'd1: begin
                feat_data_0=S1_F0; feat_data_1=S1_F1; feat_data_2=S1_F2;
                feat_data_3=S1_F3; feat_data_4=S1_F4; feat_data_5=S1_F5;
                feat_data_6=S1_F6; feat_data_7=S1_F7; feat_data_8=S1_F8;
                feat_data_9=S1_F9; feat_data_10=S1_F10; feat_data_11=S1_F11;
                feat_data_12=S1_F12; feat_data_13=S1_F13; feat_data_14=S1_F14;
                expected_class = S1_EXP;
            end
            2'd2: begin
                feat_data_0=S2_F0; feat_data_1=S2_F1; feat_data_2=S2_F2;
                feat_data_3=S2_F3; feat_data_4=S2_F4; feat_data_5=S2_F5;
                feat_data_6=S2_F6; feat_data_7=S2_F7; feat_data_8=S2_F8;
                feat_data_9=S2_F9; feat_data_10=S2_F10; feat_data_11=S2_F11;
                feat_data_12=S2_F12; feat_data_13=S2_F13; feat_data_14=S2_F14;
                expected_class = S2_EXP;
            end
            default: begin
                feat_data_0=S3_F0; feat_data_1=S3_F1; feat_data_2=S3_F2;
                feat_data_3=S3_F3; feat_data_4=S3_F4; feat_data_5=S3_F5;
                feat_data_6=S3_F6; feat_data_7=S3_F7; feat_data_8=S3_F8;
                feat_data_9=S3_F9; feat_data_10=S3_F10; feat_data_11=S3_F11;
                feat_data_12=S3_F12; feat_data_13=S3_F13; feat_data_14=S3_F14;
                expected_class = S3_EXP;
            end
        endcase
    end

    // -------------------------------------------------------------------------
    // feat_valid — one clock pulse when btnC pressed
    // -------------------------------------------------------------------------
    reg feat_valid;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) feat_valid <= 1'b0;
        else        feat_valid <= btnC_pulse;
    end

    // -------------------------------------------------------------------------
    // SVM inference core
    // -------------------------------------------------------------------------
    wire        result_valid;
    wire [1:0]  result_class;
    wire [11:0] result_votes_dbg;

    svm_fault_top u_svm (
        .clk              (clk),
        .rst_n            (rst_n),
        .feat_valid       (feat_valid),
        .feat_data_0      (feat_data_0),
        .feat_data_1      (feat_data_1),
        .feat_data_2      (feat_data_2),
        .feat_data_3      (feat_data_3),
        .feat_data_4      (feat_data_4),
        .feat_data_5      (feat_data_5),
        .feat_data_6      (feat_data_6),
        .feat_data_7      (feat_data_7),
        .feat_data_8      (feat_data_8),
        .feat_data_9      (feat_data_9),
        .feat_data_10     (feat_data_10),
        .feat_data_11     (feat_data_11),
        .feat_data_12     (feat_data_12),
        .feat_data_13     (feat_data_13),
        .feat_data_14     (feat_data_14),
        .result_valid     (result_valid),
        .result_class     (result_class),
        .result_votes_dbg (result_votes_dbg)
    );

    // -------------------------------------------------------------------------
    // Result latch — holds output on LEDs until next inference or sample change
    // -------------------------------------------------------------------------
    reg [1:0]  last_class;
    reg [11:0] last_votes;
    reg [1:0]  last_expected;
    reg        result_latched;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            last_class     <= 2'd0;
            last_votes     <= 12'd0;
            last_expected  <= 2'd0;
            result_latched <= 1'b0;
        end else if (result_valid) begin
            last_class     <= result_class;
            last_votes     <= result_votes_dbg;
            last_expected  <= expected_class;
            result_latched <= 1'b1;
        end else if (btnR_pulse || btnL_pulse) begin
            result_latched <= 1'b0;
        end
    end

    // -------------------------------------------------------------------------
    // LED assignments
    // -------------------------------------------------------------------------
    wire mismatch = result_latched & (last_class != last_expected);

    assign led[1:0]  = result_latched ? last_class : 2'b00;
    assign led[3:2]  = expected_class;
    assign led[4]    = result_latched; //ready
    assign led[5]    = mismatch;
    assign led[6]    = feat_valid;
    assign led[7]    = 1'b0;
    assign led[9:8]  = sample_sel;
    assign led[11:10]= 2'b00;
    assign led[12]   = result_latched & (last_class == 2'd0);
    assign led[13]   = result_latched & (last_class == 2'd1);
    assign led[14]   = result_latched & (last_class == 2'd2);
    assign led[15]   = result_latched & (last_class == 2'd3);

    // -------------------------------------------------------------------------
    // 7-segment — rightmost digit only
    // -------------------------------------------------------------------------
    assign an = 4'b1110;

    reg [6:0] seg_reg;
    always @(*) begin
        if (!result_latched)
            case (sample_sel)
                2'd0: seg_reg = 7'b1000000; // 0
                2'd1: seg_reg = 7'b1111001; // 1
                2'd2: seg_reg = 7'b0100100; // 2
                2'd3: seg_reg = 7'b0110000; // 3
            endcase
        else if (mismatch)
            seg_reg = 7'b0000110;           // E
        else
            case (last_class)
                2'd0: seg_reg = 7'b1000000; // 0 Healthy
                2'd1: seg_reg = 7'b1111001; // 1 Fault1
                2'd2: seg_reg = 7'b0100100; // 2 Fault2
                2'd3: seg_reg = 7'b0110000; // 3 Fault3
                default: seg_reg = 7'b1111111;
            endcase
    end
    assign seg = seg_reg;

endmodule
