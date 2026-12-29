//`include "debug.sv"
`include "keys.sv"
`include "scancodes.sv"
`include "signal.sv"
module main();
    reg clk;
    reg [7:0]  rows;
    reg [17:0] columns;
    reg [143:0] previous_kbd;
    reg [143:0] new_kbd;
    logic [79:0] queue;
    integer size;
    logic [143:0] released_keys;
    logic [79:0] nqueue;
    integer nsize;
    bit tosend;

//    key_input_debug a(
//        .rows(rows),
//        .columns(columns)
//    );
    get_keys b(
        .rows(rows),
        .columns(columns),
        .kbd_state(new_kbd)
    );
    // keep a packed vector queue representing the scancodes to be sent
    // also keep the number of elements currently in it
    get_scancodes c(
        .queue(queue),
        .size(size),
        .pressed_keys(new_kbd),
        .released_keys(released_keys),
        .nqueue(nqueue),
        .nsize(nsize)
    );
    // send out bits
    push_signal d(
        .tosend(tosend)
    );
    always @(negedge clk) begin
        //released_keys = previous_kbd & !new_kbd;
        // get a 144 bit array of the released keys
        released_keys = previous_kbd & ~new_kbd;
        previous_kbd = new_kbd;
        queue = nqueue;
        size = nsize;
        // if there are bytes to send
        // for every clk cycle, get the ith msb from 0 to 7
        // then clear the byte
        if (size > 0) begin 
            tosend = 1'b1 & (queue >> 8*10 + 8 - clk % 7);
            if (clk % 8 == 0) begin
                queue = queue << 8;
                size -= 1;
            end
        end
    end

    initial begin
        clk = '0;
        rows = 8'h1;
        columns = 18'h1;
        size = '0;
        previous_kbd = '0;
        tosend = '0;
    end
    
endmodule
