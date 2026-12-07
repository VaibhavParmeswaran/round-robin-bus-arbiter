`timescale 1ns / 1ps

// Parameterizable mask-based round-robin arbiter.
// Default configuration: four bus masters.
module rr_arbiter #(
    parameter N = 4
)(
    input  wire         clk,
    input  wire         rst_n,
    input  wire [N-1:0] req,
    output reg  [N-1:0] grant
);

    reg  [N-1:0] mask;
    wire [N-1:0] masked_req;
    wire [N-1:0] masked_grant;
    wire [N-1:0] unmasked_grant;
    wire [N-1:0] next_mask;

    // Apply the current priority mask.
    assign masked_req = req & mask;

    // Isolate the lowest active request bit.
    assign masked_grant   = masked_req & (~(masked_req - 1'b1));
    assign unmasked_grant = req        & (~(req        - 1'b1));

    // Use masked priority when possible; otherwise wrap around.
    always @(*) begin
        if (masked_req != {N{1'b0}})
            grant = masked_grant;
        else
            grant = unmasked_grant;
    end

    // After a grant, give priority to requesters above the winner.
    assign next_mask = ~(grant | (grant - 1'b1));

    // Update the priority mask after each active request cycle.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            mask <= {N{1'b1}};
        else if (|req)
            mask <= next_mask;
    end

endmodule
