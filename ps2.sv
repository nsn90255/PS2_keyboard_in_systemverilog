`include "keys.sv"
`include "scancodes.sv"
`include "signal.sv"
module main(
    output bit output_to_pc
);
    reg clk;
    reg [7:0] rows;
    reg [17:0] columns;
    reg [143:0] previous_kbd;
    reg [143:0] new_kbd;
    logic [79:0] queue = '0;
    integer size = '0;
    logic [79:0] nqueue;
    integer nsize;
    logic [143:0] released_keys = '0;
    logic [143:0] pressed_keys = '0;
    integer sent_bits = '0;
    integer nsent_bits;
    // get rows and columns representing a fake keyboard matrix were a
    // key is only pressed at the intersection of two rows/columns
    // update the keyboard state into new_kbd
    get_keys b(
        .rows(rows),
        .columns(columns),
        .kbd_state(new_kbd)
    );
    // get a container queue (with fullness counter) for the scancodes to be 
    // sent to the pc by push_signal
    // get pressed an released keys to generate scancodes
    // update the queue and it's number of elements accordingly
    get_scancodes c(
        .queue(queue),
        .size(size),
        .pressed_keys(pressed_keys),
        .released_keys(released_keys),
        .nqueue(nqueue),
        .nsize(nsize)
    );
    // send the most significant bit of the nqueue
    // return sent_bits+1 number of bits
    // as well as the bit that was sent
    push_signal d(
        .nqueue(nqueue),
	.sent_bits(sent_bits),
	.nsent_bits(nsent_bits),
	.b(output_to_pc)
    );
    // update variables
    always_ff @(negedge clk) begin
        released_keys <= previous_kbd & ~new_kbd;
        pressed_keys <= ~previous_kbd & new_kbd;
	previous_kbd <= new_kbd;
	queue <= nqueue;
	size <= nsize;
	sent_bits <= nsent_bits;
	// remove one scancode at the most significant byte
	// after push_signal has successfully sent out a full 
	// ps/2 data packet
	if (sent_bits == 11) begin
	    queue <= queue << 8;
	    sent_bits <= 0;
	end
    end

    always #5 clk = ~clk;

    initial begin
	#1;
	$display("queue = %h, nqueue = %h, size = %d, nsize = %d",
             queue, nqueue, size, nsize);
        clk = '0;
	// initially test just a single press on the F9 key
        rows = 8'h1;
        columns = 18'h1;
	repeat (30) @(negedge clk);	
	$finish;
    end
    
endmodule
