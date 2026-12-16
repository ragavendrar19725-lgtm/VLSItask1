`timescale 1ns/1ns
module tb_controller;
    reg clk = 0;
    reg reset = 1, enable = 0, input_a = 0, input_b = 0;
    wire out;
    reg [8*100:1] line;
    reg during_pulse;
    integer fd, n, id, r, e, a, b, y, total, passed;

    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .out(out));

    always #5 clk = ~clk;   // 10 ns period

    // Drive inputs on the falling edge, sample 1 ns after the rising edge
    task apply(input ir, input ie, input ia, input ib);
        begin
            @(negedge clk);
            reset = ir; enable = ie; input_a = ia; input_b = ib;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_controller);
        total = 0; passed = 0;

        fd = $fopen("practice-data.csv", "r");
        if (fd == 0) begin $display("ERROR: practice-data.csv not found"); $finish; end
        n = $fgets(line, fd);   // header row
        while ($fgets(line, fd) != 0) begin
            n = $sscanf(line, "T%d,%d,%d,%d,%d,%d", id, r, e, a, b, y);
            if (n == 6) begin
                apply(r, e, a, b);
                total = total + 1;
                if (out === y[0]) passed = passed + 1;
                $display("T%02d reset=%0d enable=%0d a=%0d b=%0d expected=%0d observed=%b %0s",
                         id, r, e, a, b, y, out, (out === y[0]) ? "PASS" : "FAIL");
            end else
                $display("SKIPPED incomplete row: %0s", line);
        end
        $fclose(fd);
        $display("Practice data: %0d/%0d passed", passed, total);

        $display("--- Validation cases (synthetic) ---");
        apply(0, 1, 1, 1);
        $display("V-T01 normal input: expected=1 observed=%b %0s",
                 out, (out === 1'b1) ? "PASS" : "FAIL");

        apply(0, 1, 1'bx, 1);
        $display("V-T02 missing input_a: expected=x observed=%b %0s",
                 out, (out === 1'bx) ? "PASS" : "FAIL");

        apply(0, 1, 1, 1);          // set out = 1
        reset = 1; #2;              // reset pulse that misses the clock edge
        during_pulse = out;
        reset = 0;
        @(posedge clk); #1;
        $display("V-T03 short reset pulse: expected=1,1 observed=%b,%b %0s",
                 during_pulse, out,
                 (during_pulse === 1'b1 && out === 1'b1) ? "PASS" : "FAIL");
        $finish;
    end
endmodule
