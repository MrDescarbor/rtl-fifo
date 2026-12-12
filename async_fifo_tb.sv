module trial #(parameter W=4,R=7)(output bit done);
    bit wclk,rclk,rst,push,pop;
    logic [7:0] din,dout;
    wire full,empty;
    async_fifo dut(.*);
    always #W wclk=!wclk;
    always #R rclk=!rclk;
    int sent,received,blocked;
    initial begin
        #1 rst=1;
        #30 rst=0;
    end
    always @(negedge wclk) begin
        push = !rst && sent<2000 && $urandom_range(1);
        din = sent;
    end
    always @(negedge rclk)
        pop = !rst && $time>1000 && $urandom_range(1);
    always @(posedge wclk) if (push) begin
        if (!full) begin
            if (sent-received>=16) $fatal(1,"overflow");
            sent++;
        end else blocked++;
    end
    always @(posedge rclk) if (pop && !empty) begin
        if (sent<=received || dout!==received[7:0]) $fatal(1,"ordering");
        received++;
    end
    initial begin
        wait(received==2000);
        repeat(5) @(negedge rclk);
        if (!empty || blocked==0) $fatal(1,"boundary");
        done=1;
    end
endmodule

module tb;
    initial if ($test$plusargs("wave")) begin
        $dumpfile(`WAVEFILE);
        $dumpvars(0,tb);
    end
    wire a,b,c;
    trial #(4,7) fast_write(a);
    trial #(9,4) fast_read(b);
    trial #(6,5) close_rates(c);
    initial begin
        wait(a && b && c);
        $display("PASS async FIFO 3 ratios x 2000 bytes");
        $finish;
    end
    initial #500000 $fatal(1,"timeout");
endmodule
