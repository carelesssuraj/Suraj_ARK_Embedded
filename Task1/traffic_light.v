
module traffic_light (
    input wire clk,
    input wire reset,
    output reg [2:0] main,
    output reg [2:0] side
);

    // State encoding
    localparam S0 = 2'b00;
    localparam S1 = 2'b01;
    localparam S2 = 2'b10;
    localparam S3 = 2'b11;

    // Traffic light encoding
    localparam RED    = 3'b100;
    localparam YELLOW = 3'b010;
    localparam GREEN  = 3'b001;

    // Duration in clock cycles
    localparam GREEN_TIME  = 5;
    localparam YELLOW_TIME = 2;

    reg [1:0] state;
    reg [2:0] timer;

    // Sequential logic: state and timer
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S0;
            timer <= 0;
        end
        else begin
            case (state)

                S0: begin
                    if (timer == GREEN_TIME - 1) begin
                        state <= S1;
                        timer <= 0;
                    end
                    else
                        timer <= timer + 1;
                end

                S1: begin
                    if (timer == YELLOW_TIME - 1) begin
                        state <= S2;
                        timer <= 0;
                    end
                    else
                        timer <= timer + 1;
                end

                S2: begin
                    if (timer == GREEN_TIME - 1) begin
                        state <= S3;
                        timer <= 0;
                    end
                    else
                        timer <= timer + 1;
                end

                S3: begin
                    if (timer == YELLOW_TIME - 1) begin
                        state <= S0;
                        timer <= 0;
                    end
                    else
                        timer <= timer + 1;
                end

                default: begin
                    state <= S0;
                    timer <= 0;
                end

            endcase
        end
    end

    // Combinational logic: Moore FSM outputs
    always @(*) begin
        case (state)
            S0: begin
                main = GREEN;
                side = RED;
            end

            S1: begin
                main = YELLOW;
                side = RED;
            end

            S2: begin
                main = RED;
                side = GREEN;
            end

            S3: begin
                main = RED;
                side = YELLOW;
            end

            default: begin
                main = RED;
                side = RED;
            end
        endcase
    end

endmodule
