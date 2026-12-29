// there are 85 normal keys and 40 extended keys
// normal keys follow the convention SCANCODE for a press
// and 0xFO SCANCODE for a release
// extended keys use 0xE0 SCANCODE for a press
// and 0xEO 0xF0 SCANCODE for a release
// except for printscreen and pause
// these for some reason have weird ass codes
// pause doesn't have a seperate release code
// printscreen pressed : 0xE0, 0x7C, 0xE0, 0x12
// printscreen released : 0xE0, 0xF0, 0x7C, 0xE0, 0xF0, 0x12
// pause pressed : 0xE1, 0x12, 0x77, 0xE1, 0xF0, 0x14, 0xF0, 0x77
module get_scancodes(
    input logic [79:0] queue,
    input integer size,
    input [143:0] pressed_keys,
    input [143:0] released_keys,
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
	// capped at 122 to only process "normal keys"
        for (i = 0; i < 123; i++) begin
	    sd = 'h0;
            // for key presses/releases in the inclusive range 85 to 122
            // prepend with 0xE0
            if ((released_keys[i] || pressed_keys[i]) && i > 84 && size < 8) begin
		$display("adding scancode 0xE0 to the queue");
                nqueue = nqueue | (8'hE0 << 8 * (10 - nsize));
		nsize += 1;	
	    end
            // released keys are prepended by 0xF0
            if (released_keys[i] && nsize < 9) begin
		$display("adding scancode 0xF0 to the queue");
                nqueue = nqueue | (8'hF0 << 8 * (10 - nsize));
                nsize += 1;
            end
	    // get scancode for key index
            if ((released_keys[i] || pressed_keys[i])) begin
                case (i)
                    0 : sd = 'h1;
                    // ...
                    default : sd = 'h0;
                endcase
            end
            // check if the queue contains the scancode already
            // not important rn
            contains = 0;
            // push valid scancode to the queue
            if (sd != 'h0 && !contains) begin
		$display("adding scancode 0x%h to the queue", sd);
                nqueue = nqueue | (sd << 8 * (9 - nsize));
                nsize += 1;
            end
        end
	// printscreen pressed : 0xE0, 0x7C, 0xE0, 0x12
	if (pressed_keys[i] == 123 && nsize < 7) begin
	    nqueue = nqueue | ('hE07CE012 << 8 * (6 - size));
	end
	// printscreen released : 0xE0, 0xF0, 0x7C, 0xE0, 0xF0, 0x12
	if (released_keys[i] == 123 && nsize < 5) begin
	    nqueue = nqueue | ('hE0F07CE0F012 << 8 * (4 - size));
	end
	// pause pressed : 0xE1, 0x12, 0x77, 0xE1, 0xF0, 0x14, 0xF0, 0x77
	if (pressed_keys[i] == 124 && nsize < 3) begin
	    nqueue = nqueue | ('hE11277E1F014F077 << 8 * (2 - size));
	end
    end

endmodule
