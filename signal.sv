/*
* The PS/2 protocol specifies that the data packet must contain 11 bits
* The first bit is a 0
* Then the byte is sent in lsb order
* Then a parity bit is sent
* Finally a stop bit 1
* The signal sits idle at 1
*/
module push_signal(
    input byte tosend,
    input integer sent_bits,
    output integer nsent_bits
);
    
    bit b;
    always @* begin
	if (tosend == 0)
	    b = 0;
	else if (tosend == 9) begin
	    b = tosend % 2 == 0;
	end else if (tosend == 10)
	    b = 1;
	else 
	    b = tosend[sent_bits - 1];
        $display("sending %0b", b);
        nsent_bits = sent_bits + 1;
    end

endmodule
