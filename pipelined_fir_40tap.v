module pipelined_fir_40tap #(
    parameter TAPS = 40,
    parameter DATA_WIDTH = 16,
    parameter COEF_WIDTH = 16,
    parameter OUT_WIDTH  = 32
)(
    input clk,
    input rst_n,
    input signed [DATA_WIDTH-1:0] x_in,
    
    // Instead of 40 separate inputs, we pass one massive flattened bus containing all 40 coefficients.
    // (40 * 16 bits = 640 bits wide). We will unpack this inside the module.
    input [(TAPS*COEF_WIDTH)-1:0] coef_in,
    
    output reg signed [OUT_WIDTH-1:0] y_out
);

    // -------------------------------------------------------------------------
    // 0. Unpack the flat coefficient bus into an easily readable array
    // -------------------------------------------------------------------------
    wire signed [COEF_WIDTH-1:0] h [0:TAPS-1];
    genvar i;
    
    generate
        for (i = 0; i < TAPS; i = i + 1) begin : unpack_coef
            assign h[i] = coef_in[(i * COEF_WIDTH) +: COEF_WIDTH];
        end
    endgenerate


    // -------------------------------------------------------------------------
    // 1. Data Delay Line (Using an Array)
    // -------------------------------------------------------------------------
    reg signed [DATA_WIDTH-1:0] x_d [0:TAPS-1];
    integer j;
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (j = 0; j < TAPS; j = j + 1) begin
                x_d[j] <= 0;
            end
        end else begin
            // The newest sample goes into the first slot
            x_d[0] <= x_in; 
            // Shift all other samples down the line
            for (j = 1; j < TAPS; j = j + 1) begin
                x_d[j] <= x_d[j-1];
            end
        end
    end


    // -------------------------------------------------------------------------
    // 2. Radix-8 Multipliers (Instantiated using a Generate Loop)
    // -------------------------------------------------------------------------
    wire signed [OUT_WIDTH-1:0] m_out [0:TAPS-1];
    
    generate
        for (i = 0; i < TAPS; i = i + 1) begin : mult_gen
            radix8_multiplier mult_inst (
                .clk(clk),
                .a(x_d[i]),
                .b(h[i]),
                .p(m_out[i])
            );
        end
    endgenerate


    // -------------------------------------------------------------------------
    // 3. Pipelined Adder Chain (Systolic Architecture)
    // -------------------------------------------------------------------------
    // Instead of a massive tree that is hard to code for 40 inputs, we use a 
    // pipelined cascade. Tap 0 adds its math to Tap 1, Tap 1 adds to Tap 2, etc.
    reg signed [OUT_WIDTH-1:0] sum [0:TAPS-1];
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (j = 0; j < TAPS; j = j + 1) begin
                sum[j] <= 0;
            end
            y_out <= 0;
        end else begin
            // First tap just takes the multiplier output
            sum[0] <= m_out[0]; 
            
            // Every other tap adds the previous sum to its own multiplier output
            for (j = 1; j < TAPS; j = j + 1) begin
                sum[j] <= sum[j-1] + m_out[j];
            end
            
            // The final output is the very last accumulator in the chain
            y_out <= sum[TAPS-1];
        end
    end

endmodule