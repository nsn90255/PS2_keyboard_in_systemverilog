/* scancodes.sv
   Copyright (C) 2026 H.V

   This program is free software: you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation, either version 3 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program.  If not, see <https://www.gnu.org/licenses/>.

   Written by H.V.
*/

// This module gets the old queue with scancodes and outputs a new
// nqueue with added scancodes if necessary and possible.
//
// There are 85 normal keys and 40 extended keys typically used by PS/2 
// keyboards. Normal keys follow the convention SCANCODE for a press
// and 0xFO -> SCANCODE for a release. Extended keys use 0xE0 -> SCANCODE 
// for a press and 0xEO -> 0xF0 -> SCANCODE for a release.
//
// Printscreen and pause have special scancodes.
// printscreen pressed :  0xE0 -> 0x7C -> 0xE0 -> 0x12
// printscreen released : 0xE0 -> 0xF0 -> 0x7C -> 0xE0 -> 0xF0 -> 0x12
// pause pressed :        0xE1 -> 0x12 -> 0x77 -> 0xE1 -> 0xF0 -> 0x14 -> 0xF0 -> 0x77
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
    logic [7:0] sd;
    always_comb begin
        nqueue = queue;
        nsize = size;
	// display input queue for debugging
	$write("the queue is : ");
	for (i = 79;i >= 0; i--) begin
	    if ((1 + i) % 8 == 0)
		$write(".");
	    $write("%b", queue[i]);
	end
	$display("");
	// capped at 122 to only process "normal keys"
        for (i = 0; i < 123; i++) begin
	    sd = 'h0;
            // for key presses/releases in the inclusive range 85 to 122
            // prepend with 0xE0
            if ((released_keys[i] || pressed_keys[i]) && i > 84 && size < 8) begin
		$display("adding scancode 0xE0 to the queue");
                //nqueue = nqueue | (8'hE0 << 8 * (10 - nsize));
                nqueue = nqueue << 8 | 8'hE0;
		nsize += 1;	
	    end
            // released keys are prepended by 0xF0
            if (released_keys[i] && nsize < 9) begin
		$display("adding scancode 0xF0 to the queue");
                //nqueue = nqueue | (8'hF0 << 8 * (10 - nsize));
                nqueue = nqueue << 8 | 8'hF0;
                nsize += 1;
            end
	    // get scancode for key index
            if ((released_keys[i] || pressed_keys[i])) begin
                case (i)
                    0 : sd = 'h1; // F9
                    1 : sd = 'h3; // F5
		    2 : sd = 'h4; // F3
		    3 : sd = 'h5; // F1
		    4 : sd = 'h6; // F2
		    5 : sd = 'h7; // F12
		    6 : sd = 'h9; // F10
		    7 : sd = 'hA; // F8
		    8 : sd = 'hB; // F6
		    9 : sd = 'hC; // F4
		    10 : sd = 'hD; // tab
		    11 : sd = 'hE; // `
		    12 : sd = 'h11; // left alt
		    13 : sd = 'h12; // left shift
		    14 : sd = 'h14; // left control
		    15 : sd = 'h15; // Q
		    16 : sd = 'h16; // 1
		    17 : sd = 'h1A; // Z
		    18 : sd = 'h1B; // S
		    19 : sd = 'h1C; // A
		    20 : sd = 'h1D; // W
		    21 : sd = 'h1E; // 2
		    22 : sd = 'h21; // C
		    23 : sd = 'h22; // X
		    24 : sd = 'h23; // D
		    25 : sd = 'h24; // E
		    26 : sd = 'h25; // 4
		    27 : sd = 'h26; // 3
		    28 : sd = 'h29; // Space
		    29 : sd = 'h2A; // V
		    30 : sd = 'h2B; // F
		    31 : sd = 'h2C; // T
		    32 : sd = 'h2D; // R
		    33 : sd = 'h2E; // 5
		    34 : sd = 'h31; // N
		    35 : sd = 'h32; // B
		    36 : sd = 'h33; // H
		    37 : sd = 'h34; // G
		    38 : sd = 'h35; // Y
		    39 : sd = 'h36; // 6
		    40 : sd = 'h3A; // M
		    41 : sd = 'h3B; // J
		    42 : sd = 'h3C; // U
		    43 : sd = 'h3D; // 7
		    44 : sd = 'h3E; // 8
		    45 : sd = 'h41; // ,
		    46 : sd = 'h42; // K
		    47 : sd = 'h43; // I
		    48 : sd = 'h44; // O
		    49 : sd = 'h45; // 0
		    50 : sd = 'h46; // 9
		    51 : sd = 'h49; // .
		    52 : sd = 'h4A; // /
		    53 : sd = 'h4B; // L
		    54 : sd = 'h4C; // ;
		    55 : sd = 'h4D; // P
		    56 : sd = 'h4E; // -
		    57 : sd = 'h52; // '
		    58 : sd = 'h54; // [
		    59 : sd = 'h55; // =
		    60 : sd = 'h58; // CapsLock
		    61 : sd = 'h59; // Right Shift
		    62 : sd = 'h5A; // Enter
		    63 : sd = 'h5B; // ]
		    64 : sd = 'h5D; // Backslash
		    65 : sd = 'h66; // Backspace
		    66 : sd = 'h69; // Keypad 1
		    67 : sd = 'h6B; // Keypad 4
		    68 : sd = 'h6C; // Keypad 7
		    69 : sd = 'h70; // Keypad 0
		    70 : sd = 'h71; // Keypad .
		    71 : sd = 'h72; // Keypad 2
		    72 : sd = 'h73; // Keypad 5
		    73 : sd = 'h74; // Keypad 6
		    74 : sd = 'h75; // Keypad 8
		    75 : sd = 'h76; // Escape
		    76 : sd = 'h77; // NumberLock
		    77 : sd = 'h78; // F11
		    78 : sd = 'h79; // Keypad +
		    79 : sd = 'h7A; // Keypad 3
		    80 : sd = 'h7B; // Keypad -
		    81 : sd = 'h7C; // Keypad *
		    82 : sd = 'h7D; // Keypad 9
		    83 : sd = 'h7E; // ScrollLock
		    84 : sd = 'h83; // F7
                    // Extended keys below
                    85  : sd = 'h10; // (Multimedia) WWW Search
		    86  : sd = 'h11; // Right Alt
		    87  : sd = 'h14; // Right Control
		    88  : sd = 'h15; // (Multimedia) Previous Track
		    89  : sd = 'h18; // (Multimedia) WWW Favourites
		    90  : sd = 'h1F; // Left GUI
		    91  : sd = 'h20; // (Multimedia) WWW Refresh
		    92  : sd = 'h21; // (Multimedia) Volume Down
		    93  : sd = 'h23; // (Multimedia) Mute
		    94  : sd = 'h27; // Right GUI
		    95  : sd = 'h28; // (Multimedia) WWW Stop
		    96  : sd = 'h2B; // (Multimedia) Calculator
		    97  : sd = 'h2F; // Apps
		    98  : sd = 'h30; // (Multimedia) WWW Forward
		    99  : sd = 'h32; // (Multimedia) Volume Up
		    100  : sd = 'h34; // (Multimedia) Play/Pause
		    101  : sd = 'h37; // (ACPI) Power
		    102  : sd = 'h38; // (Multimedia) WWW Back
		    103  : sd = 'h3A; // (Multimedia) WWW Home
		    104  : sd = 'h3B; // (Multimedia) Stop
		    105  : sd = 'h3F; // (ACPI) Sleep
		    106  : sd = 'h40; // (Multimedia) My Computer
		    107  : sd = 'h48; // (Multimedia) Email
		    108  : sd = 'h4A; // Keypad /
		    109  : sd = 'h4D; // (Multimedia) Next Track
		    110  : sd = 'h50; // (Multimedia) Media Select
		    111  : sd = 'h5A; // Keypad Enter
		    112  : sd = 'h5E; // (ACPI) Wake
		    113  : sd = 'h69; // End
		    114  : sd = 'h6B; // Cursor Left
		    115  : sd = 'h6C; // Home
		    116  : sd = 'h70; // Insert
		    117  : sd = 'h71; // Delete
		    118  : sd = 'h72; // Cursor Down
		    119  : sd = 'h74; // Cursor Right
		    120  : sd = 'h75; // Cursor Up
		    121  : sd = 'h7A; // Page Down
		    122  : sd = 'h7D; // Page Up
		    default : sd = 'h0;
                endcase
            end
            // push valid scancode to the queue
            if (sd != 'h0 && nsize < 10) begin
                //nqueue = nqueue | (sd << 72 - 8 * nsize);
                nqueue = nqueue << 8 | sd;
                nsize += 1;
		$display("adding scancode 0x%h to the queue @ new capacity %d", sd, nsize);
	    end
        end
	// printscreen pressed
	if (pressed_keys[123] && nsize < 7) begin
	    //nqueue = nqueue | ('hE07CE012 << 8 * (6 - size));
	    nqueue = nqueue << 8 | 'hE07CE012;
	end
	// printscreen released
	if (released_keys[123] && nsize < 5) begin
	    //nqueue = nqueue | ('hE0F07CE0F012 << 8 * (4 - size));
	    nqueue = nqueue << 8 | 'hE0F07CE0F012;
	end
	// pause pressed
	if (pressed_keys[124] && nsize < 3) begin
	    //nqueue = nqueue | ('hE11277E1F014F077 << 8 * (2 - size));
	    nqueue = nqueue << 8 | 'hE11277E1F014F077;
	end
	// display output queue for debugging
	$write("the nqueue is : ");
	for (i = 79; i >= 0; i--) begin
	    if ((1 + i) % 8 == 0)
		$write(".");
	    $write("%b", nqueue[i]);
	end
	$display("");
    end

endmodule
