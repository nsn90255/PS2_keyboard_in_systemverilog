module get_scancodes(
    input [143:0] up_keys,
    input [143:0] down_keys,
    //output logic [7:0] queue[$]
    // packed vector of 10 elements
    output integer size,
    output logic [79:0] queue
);
    integer i;
    integer j;
    byte sd;
    byte inspected;
    bit contains;
    always @* begin
        for (i = 0; i < 144; i++) begin
            // released keys are prepended by 0xF0
            if (down_keys[i] && size < 9) begin
                queue = queue | (8'hF0 << 8 * (10 - size));
                size += 1;
            end
            // if there is a key to send get the scancode
            if ((down_keys[i] || up_keys[i]) && size < 10) begin
                case (i)
                    1 : sd = 'h3B;
                    // ...
                    default : sd = 'h0;
                endcase
            end
            // check if the queue contains the scancode already
            contains = 0;
            for (j = 0; j < 10; j++) begin
                // jth byte starting from the right side
                inspected = queue & (8'hFF << j*8) >> j*8;
                if (inspected == sd)
                    contains = '1; 
            end
            // push valid scancode to the queue
            if (~contains && sd != 'h0) begin
                queue = queue || (sd << 8 * (9 - size));
                size += 1;
            end
        end
    end

endmodule
