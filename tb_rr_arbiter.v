`timescale 1ns / 1ps

module tb_rr_arbiter;

    parameter N = 4;

    reg clk;
    reg rst_n;
    reg  [N-1:0] req;
    wire [N-1:0] grant;

    // Unit Under Test
    rr_arbiter #(.N(N)) uut (
        .clk   (clk),
        .rst_n (rst_n),
        .req   (req),
        .grant (grant)
    );

    // 10 ns clock period.
    always #5 clk = ~clk;

    initial begin
        clk   = 1'b0;
        rst_n = 1'b0;
        req   = {N{1'b0}};

        // Release reset.
        #10 rst_n = 1'b1;

        // Test 1: Masters 0, 1 and 2 continuously request.
        #10 req = 4'b0111;
        #40;

        // Test 2: Master 3 joins the request set.
        req = 4'b1111;
        #40;

        // Test 3: No master requests the bus.
        req = 4'b0000;
        #20;

        // Test 4: Only master 3 requests.
        req = 4'b1000;
        #10;

        $finish;
    end

    // Display the input and output values during simulation.
    initial begin
        $monitor(
            "Time=%0t | rst_n=%b | req=%b | grant=%b",
            $time, rst_n, req, grant
        );
    end

endmodule
