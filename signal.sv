/*
* The PS/2 protocol specifies that the data packet must contain 11 bits
* START -> SCANCODE BYTE -> PARITY -> STOP
* The signal sits idle at 1
* The first bit is a 0
* Then the byte is sent in lsb order
* The parity bit is sent after the byte
* The final stop bit is 1
*/
module push_signal(
    input byte tosend,
    input integer sent_bits,
    output integer nsent_bits,
    output bit b
);
    
    always @* begin
	if (tosend == 0) begin
	    b = 1;
	end else begin
	    if (sent_bits == 0)
		b = 0;
	    else if (sent_bits == 9)
		b = tosend % 2 == 0;
	    else if (sent_bits == 10)
		b = 1;
	    else  begin
		$display("running this block");
		b = tosend[sent_bits - 1];
	    end 
	    nsent_bits = sent_bits + 1;
	end
        $display("sending %0b", b);
    end

endmodule
