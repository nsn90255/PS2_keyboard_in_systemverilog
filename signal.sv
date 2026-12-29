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
    
    initial begin
        $display("test");
        //$display("sending out %0b", tosend);
    end

endmodule
