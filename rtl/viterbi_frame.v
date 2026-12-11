// 16 payload bits followed by two zero tail bits, rate 1/2 (7,5).
module viterbi_frame (
    input wire clk,
    input wire rst,
    input wire start,
    input wire pair_valid,
    input wire [1:0] rx_pair,
    output wire pair_ready,
    output reg done,
    output reg [15:0] payload
);
    localparam IDLE = 2'd0, FORWARD = 2'd1, TRACE = 2'd2;
    // A reachable metric is at most 36. Leave room to add to infinity.
    localparam [5:0] INFINITY = 6'd60;

    reg [1:0] phase;
    reg [4:0] step;
    reg [1:0] trace_state;
    reg [5:0] metric [0:3];
    reg [3:0] history [0:17];
    wire [5:0] next_metric [0:3];
    wire [3:0] survivor;
    assign pair_ready = phase == FORWARD;

    genvar s;
    generate
        for (s = 0; s < 4; s = s + 1) begin : acs
            localparam INPUT_BIT = (s >= 2);
            localparam RECENT = (s % 2 == 1);
            localparam [1:0] EXPECTED_LOW = {INPUT_BIT ^ RECENT, INPUT_BIT};
            localparam LOW = 2*(s % 2);
            wire [1:0] mismatch = rx_pair ^ EXPECTED_LOW;
            wire [5:0] low_cost = metric[LOW] + {5'b0,mismatch[1]} + {5'b0,mismatch[0]};
            wire [5:0] high_cost = metric[LOW+1] + {5'b0,~mismatch[1]} + {5'b0,~mismatch[0]};
            assign survivor[s] = high_cost < low_cost;
            assign next_metric[s] = survivor[s] ? high_cost : low_cost;
        end
    endgenerate

    integer state;
    always @(posedge clk) begin
        if (rst) begin
            phase <= IDLE;
            done <= 1'b0;
            payload <= 16'b0;
        end else begin
            done <= 1'b0;
            case (phase)
                IDLE: if (start) begin
                    metric[0] <= 0;
                    for (state = 1; state < 4; state = state + 1)
                        metric[state] <= INFINITY;
                    step <= 0;
                    phase <= FORWARD;
                end
                FORWARD: if (pair_valid) begin
                    for (state = 0; state < 4; state = state + 1)
                        metric[state] <= next_metric[state];
                    history[step] <= survivor;
                    if (step == 17) begin
                        trace_state <= 0;
                        phase <= TRACE;
                    end else begin
                        step <= step + 1'b1;
                    end
                end
                TRACE: begin
                    if (step < 16)
                        payload[step[3:0]] <= trace_state[1];
                    trace_state <= {trace_state[0], history[step][trace_state]};
                    if (step == 0) begin
                        done <= 1'b1;
                        phase <= IDLE;
                    end else begin
                        step <= step - 1'b1;
                    end
                end
                default: phase <= IDLE;
            endcase
        end
    end
endmodule
