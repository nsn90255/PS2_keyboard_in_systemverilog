`include "debug.sv"
`include "keys.sv"
`include "scancodes.sv"
module main();
    reg clk;
    reg [7:0]  rows;
    reg [17:0] columns;
    reg [143:0] previous_kbd;
    reg [143:0] new_kbd;
    //logic [7:0] queue [$];
    logic [79:0] queue;
    integer size;
    logic [143:0] down_keys;

    key_input_debug a(
        .rows(rows),
        .columns(columns)
    );
    always @(posedge clk) begin
        //down_keys = previous_kbd & !new_kbd;
        // get a 144 bit array of the released keys
        down_keys = previous_kbd & ~new_kbd;
        previous_kbd = new_kbd;
    end
    get_keys b(
        .rows(rows),
        .columns(columns),
        .kbd_state(new_kbd)
    );
    // keep a packed vector queue representing the scancodes to be sent
    // also keep the number of elements currently in it
    get_scancodes c(
        .up_keys(new_kbd),
        .down_keys(down_keys),
        .size(size),
        .queue(queue)
    );
    initial begin
        clk = '0;
        rows = 8'h2;
        columns = 18'hA;
        size = '0;
        previous_kbd = '0;
    end
    
endmodule
