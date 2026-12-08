`timescale 1ns / 1ps

module adaptive_control_fsm (
    input  wire       clk,
    input  wire       reset,
    input  wire       start,

    input  wire [7:0] A_latched,
    input  wire [7:0] B_latched,

    output wire       busy,
    output wire       done,

    output reg        multiplier_enable,
    output reg        accumulator_enable,
    output reg        bypass_multiplier,

    output reg [1:0]  operation_mode
);

    localparam IDLE    = 2'b00;
    localparam EXECUTE = 2'b01;
    localparam DONE    = 2'b10;

    reg [1:0] state;
    reg [1:0] next_state;

    wire special_zero;
    wire special_one;

    assign special_zero =
        (A_latched == 8'd0) || (B_latched == 8'd0);

    assign special_one =
        (A_latched == 8'd1) || (B_latched == 8'd1);

    assign busy = (state == EXECUTE);

    assign done = (state == DONE);

    always @(*) begin

        next_state = state;

        multiplier_enable  = 1'b0;
        accumulator_enable = 1'b0;
        bypass_multiplier  = 1'b0;
        operation_mode     = 2'b00;

        case (state)

            IDLE: begin

                if (start)
                    next_state = EXECUTE;

            end


            EXECUTE: begin

                accumulator_enable = 1'b1;

                if (special_zero) begin

                    operation_mode    = 2'b00;
                    bypass_multiplier = 1'b1;
                    multiplier_enable = 1'b0;

                end

                else if (special_one) begin

                    operation_mode    = 2'b01;
                    bypass_multiplier = 1'b1;
                    multiplier_enable = 1'b0;

                end

                else begin

                    operation_mode    = 2'b10;
                    bypass_multiplier = 1'b0;
                    multiplier_enable = 1'b1;

                end

                next_state = DONE;

            end


            DONE: begin

                if (special_zero) begin
                    operation_mode    = 2'b00;
                    bypass_multiplier = 1'b1;
                end

                else if (special_one) begin
                    operation_mode    = 2'b01;
                    bypass_multiplier = 1'b1;
                end

                else begin
                    operation_mode    = 2'b10;
                    multiplier_enable = 1'b1;
                end

                next_state = IDLE;

            end


            default: begin

                next_state = IDLE;

            end

        endcase
    end


    always @(posedge clk) begin

        if (reset)
            state <= IDLE;
        else
            state <= next_state;

    end

endmodule