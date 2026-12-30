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
    byte tosend;
    integer sent_bits;
    integer nsent_bits;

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
        .tosend(tosend),
	.sent_bits(sent_bits),
	.nsent_bits(nsent_bits)
    );
    always @(negedge clk) begin
        //released_keys = previous_kbd & !new_kbd;
        // get a 144 bit array of the released keys
        released_keys = previous_kbd & ~new_kbd;
        previous_kbd = new_kbd;
        queue = nqueue;
        size = nsize;
	/*
	I want to send bytes down the lane, this is done
	in a module called push signal,
	the bytes to be sent are the most significant bytes
	in nqueue.
	Additionally when the signal with the bytes is fully pushed,
	the byte should be cleared from queue.
	*/
	tosend = queue[79:72];
	sent_bits = nsent_bits;
	if (sent_bits == 11) begin
	    sent_bits = 0;	
	    queue = queue << 8;
	end
    end

    initial begin
        clk = '0;
        rows = 8'h1;
        columns = 18'h1;
        size = '0;
        previous_kbd = '0;
	queue = '0;
        tosend = '0;
	sent_bits = '0;
    end
    
endmodule
