/*
* The PS/2 protocol specifies that the data packet must contain 11 bits
* START -> SCANCODE BYTE -> PARITY -> STOP
* The signal sits idle at 1
* The first bit is a 0
* Then the byte is sent in lsb order
* The parity bit is sent after the byte
* The final stop bit is 1
* 
* When sending the scancode, this is done in LSB order as per the PS/2 spec
*/
module push_signal(
    input [79:0] nqueue,
    input integer sent_bits,
    output [79:0] pqueue,
    output integer nsent_bits,
    output bit b
);
    
    // select the most significant byte of the nqueue
    byte tosend;
    always_comb begin
        pqueue = nqueue;
	tosend = nqueue[79:72];
	nsent_bits = sent_bits;
	if (tosend == 0) begin
            $display("idle");
	    b = 1;
            pqueue = nqueue << 8;
	end else begin
	    $display("not idle");
	    if (sent_bits == 0) begin
		b = 0;
                $display("sending start bit");
	    end else if (sent_bits == 9) begin
		b = ~^tosend;
                $display("sending parity bit %d", b);
	    end else if (sent_bits == 10) begin
		b = 1;
                $display("sending stop bit");
	    end else  begin
		b = tosend[8 - sent_bits];
                $display("accessing %d", 8 - sent_bits);
	    end
	    nsent_bits += 1;
            if (nsent_bits == 11)
                pqueue = nqueue << 8;
	end
        $display("sending %0b", b);
    end

endmodule
