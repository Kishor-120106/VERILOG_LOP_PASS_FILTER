`timescale 1ns / 1ps

module tb_fir_40tap;

    
    parameter TAPS = 40;
    parameter DATA_WIDTH = 16;
    parameter COEF_WIDTH = 16;
    parameter OUT_WIDTH  = 32;

    // 2. Signals
    reg clk;
    reg rst_n;
    reg signed [DATA_WIDTH-1:0] x_in;
    reg [(TAPS*COEF_WIDTH)-1:0] coef_in; 
    wire signed [OUT_WIDTH-1:0] y_out;

    
    reg signed [COEF_WIDTH-1:0] h_array [0:TAPS-1];
    integer i;

    // 3. Instantiate the Device Under Test (DUT)
    pipelined_fir_40tap #(
        .TAPS(TAPS),
        .DATA_WIDTH(DATA_WIDTH),
        .COEF_WIDTH(COEF_WIDTH),
        .OUT_WIDTH(OUT_WIDTH)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .x_in(x_in),
        .coef_in(coef_in),
        .y_out(y_out)
    );

    
    always #5 clk = ~clk;

    initial begin
        // Setup VCD dumping for GTKWave
        $dumpfile("dump_40tap.vcd");
        $dumpvars(0, tb_fir_40tap);

       
        h_array[0]  =  16'd135;
        h_array[1]  =  16'd337;
        h_array[2]  =  16'd278;
        h_array[3]  = -16'd166;
        h_array[4]  = -16'd469;
        h_array[5]  = -16'd165;
        h_array[6]  =  16'd223;
        h_array[7]  = -16'd73;
        h_array[8]  = -16'd570;
        h_array[9]  = -16'd207;
        h_array[10] =  16'd528;
        h_array[11] =  16'd146;
        h_array[12] = -16'd894;
        h_array[13] = -16'd465;
        h_array[14] =  16'd1111;
        h_array[15] =  16'd666;
        h_array[16] = -16'd1964;
        h_array[17] = -16'd1495;
        h_array[18] =  16'd5385;
        h_array[19] =  16'd13101;
        
        // Symmetrical Second Half
        h_array[20] =  16'd13101;
        h_array[21] =  16'd5385;
        h_array[22] = -16'd1495;
        h_array[23] = -16'd1964;
        h_array[24] =  16'd666;
        h_array[25] =  16'd1111;
        h_array[26] = -16'd465;
        h_array[27] = -16'd894;
        h_array[28] =  16'd146;
        h_array[29] =  16'd528;
        h_array[30] = -16'd207;
        h_array[31] = -16'd570;
        h_array[32] = -16'd73;
        h_array[33] =  16'd223;
        h_array[34] = -16'd165;
        h_array[35] = -16'd469;
        h_array[36] = -16'd166;
        h_array[37] =  16'd278;
        h_array[38] =  16'd337;
        h_array[39] =  16'd135;

        
        for (i = 0; i < TAPS; i = i + 1) begin
            coef_in[(i * COEF_WIDTH) +: COEF_WIDTH] = h_array[i];
        end

        
        for (i = 0; i < TAPS; i = i + 1) begin
            coef_in[(i * COEF_WIDTH) +: COEF_WIDTH] = h_array[i];
        end

        
        clk = 0;
        x_in = 0;
        rst_n = 0;

        #20;
        rst_n = 1; // Release reset

        // ---------------------------------------------------------
        // C. Apply an Impulse Stimulus
        // ---------------------------------------------------------
        // We wait for the next clock edge, then send a single value of 10
        @(posedge clk);
        x_in = 16'd10; 
        
        // On the very next clock cycle, return the input to 0
        @(posedge clk);
        x_in = 16'd0; 

        // ---------------------------------------------------------
        // D. Wait for Pipeline Flush (Crucial for 40-taps!)
        // ---------------------------------------------------------
        // Because we used a systolic adder chain, there are 40 pipeline 
        // stages. The first result won't even appear at y_out until 
        // 40 clock cycles have passed. 
        // We will wait 80 clock cycles to watch the whole wave pass through.
        repeat (80) @(posedge clk);

        // End simulation
        $finish;
    end

endmodule