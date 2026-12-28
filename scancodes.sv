// packed vector of 10 elements
module get_scancodes(
    input logic [79:0] queue,
    input integer size,
    input [143:0] up_keys,
    input [143:0] down_keys,
    output logic [79:0] nqueue,
    output integer nsize
);
    integer i;
    integer j;
    byte sd;
    byte inspected;
    bit contains;
    always @* begin
        nqueue = queue;
        nsize = size;
        for (i = 0; i < 144; i++) begin
            // released keys are prepended by 0xF0
            if (down_keys[i] && size < 9) begin
                nqueue = nqueue | (8'hF0 << 8 * (10 - nsize));
                nsize += 1;
            end
            // if there is a key to send get the scancode
            if ((down_keys[i] || up_keys[i]) && nsize < 10) begin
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
                inspected = nqueue & (8'hFF << j*8) >> j*8;
                if (inspected == sd)
                    contains = '1; 
            end
            // push valid scancode to the queue
            if (~contains && sd != 'h0) begin
                nqueue = nqueue || (sd << 8 * (9 - nsize));
                nsize += 1;
            end
        end
    end

endmodule
