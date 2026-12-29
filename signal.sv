module push_signal(
    input bit tosend
);
    always @* begin
        $display("test");
        $display("sending out %0", tosend);
    end

endmodule
