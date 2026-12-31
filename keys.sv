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
