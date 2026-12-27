`include "debug.sv"
`include "keys.sv"
`include "scancodes.sv"
module main();
    reg clk;
    reg [7:0]  rows;
    reg [17:0] columns;
    reg [143:0] previous_kbd;
    reg [143:0] new_kbd;

    key_input_debug r(
        .rows(rows),
        .columns(columns)
    );
    always @(posedge clk) begin
        previous_kbd = new_kbd;
    end
    get_keys s(
        .rows(rows),
        .columns(columns),
        .kbd_state(new_kbd)
    );

    initial begin
        clk = '0;
        rows = 8'h2;
        columns = 17'hA;
        previous_kbd = '0;
    end
    
endmodule
