`timescale 1ns/1ps
module tb_viterbi_frame;
    reg clk = 0;
    reg rst = 1, start = 0, pair_valid = 0;
    reg [1:0] rx_pair = 0;
    wire pair_ready, done;
    wire [15:0] payload;

    viterbi_frame dut(clk, rst, start, pair_valid, rx_pair, pair_ready, done, payload);
    always #5 clk = ~clk;

    task check_frame;
        input [15:0] data;
        input integer error_index;
        integer k;
        reg [17:0] bits;
        reg recent, older;
        begin
            bits = {2'b00, data};
            recent = 0;
            older = 0;
            @(negedge clk); start = 1;
            @(negedge clk); start = 0;
            for (k = 0; k < 18; k = k + 1) begin
                if (!pair_ready) $fatal(1, "Decoder stopped accepting symbols");
                if (k % 3 == 1) begin
                    pair_valid = 0;
                    @(negedge clk);
                end
                rx_pair = {bits[k] ^ recent ^ older, bits[k] ^ older};
                if (error_index == 2*k) rx_pair[1] = ~rx_pair[1];
                if (error_index == 2*k+1) rx_pair[0] = ~rx_pair[0];
                pair_valid = 1;
                older = recent;
                recent = bits[k];
                @(negedge clk);
            end
            pair_valid = 0;
            repeat (18) @(negedge clk);
            if (!done || payload !== data)
                $fatal(1, "Expected %h, got %h, done=%b", data, payload, done);
            @(negedge clk);
            if (done) $fatal(1, "Expected a one-cycle done pulse");
        end
    endtask

    integer bit_index;
    initial begin
        @(negedge clk); rst = 0;
        check_frame(16'h0000, -1);
        check_frame(16'hffff, -1);
        for (bit_index = 0; bit_index < 36; bit_index = bit_index + 1)
            check_frame(16'h965a, bit_index);
        $display("RTL passed 38 frames, including all single-bit error locations.");
        $finish;
    end
endmodule
