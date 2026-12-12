module tb;
    initial if ($test$plusargs("wave")) begin
        $dumpfile(`WAVEFILE);
        $dumpvars(0,tb);
    end
    bit clk, rst=1, push, pop;
    logic [7:0] din, dout;
    wire full, empty;
    sync_fifo dut(.*);
    always #5 clk = !clk;
    byte unsigned q[$];
    byte unsigned expected;
    initial begin
        @(negedge clk);
        rst=0;
        for (int i=0; i<5000; i++) begin
            push = i<20 || (i>=40 && $urandom_range(1));
            pop = i>=20 && (i<40 || $urandom_range(1));
            din = $urandom;
            @(posedge clk);
            if (full !== (q.size()==16) || empty !== (q.size()==0))
                $fatal(1,"flags at %d",i);
            if (pop && !empty) begin
                expected=q.pop_front();
                if (dout !== expected) $fatal(1,"data at %d",i);
            end
            if (push && !full) q.push_back(din);
            @(negedge clk);
        end
        $display("PASS sync FIFO 5000 cycles");
        $finish;
    end
endmodule
