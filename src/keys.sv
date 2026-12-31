/* keys.sv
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
module get_keys(
    input [7:0]  rows,
    input [17:0] columns,
    output logic [143:0] kbd_state
);
    integer i;
    integer j;
    always_comb begin
        kbd_state = '0;
        for(i = 0; i < 8; i++) begin
            if (rows[i]) begin
		$display("Got row %0d", i);
                for(j = 0; j < 18; j++) begin
                    if (rows[i] && columns[j]) begin
                        kbd_state[i * 18 + j] = 1'b1;
			$display("Got column %0d", j);
		    end
                end
	    end
        end
    end
endmodule
