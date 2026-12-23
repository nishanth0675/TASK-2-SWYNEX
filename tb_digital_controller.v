`timescale 1ns/1ps

// Reads a CSV (+CSV=path), validates each row, drives the module and compares.
// A row with a missing or non-binary value is REJECTED, never replaced.
module tb_digital_controller;
    reg  reset, enable, input_a, input_b;
    wire output_y;

    digital_controller dut (
        .reset(reset), .enable(enable),
        .input_a(input_a), .input_b(input_b),
        .output_y(output_y)
    );

    reg [8*256-1:0] path;
    reg [8*16-1:0]  field [0:5];   // the six CSV fields as text
    integer fd, c, col, chars, i;
    integer passed, failed, rejected, total;
    reg bad;

    // Read one line into field[]; col = number of commas, chars = text length
    task read_row;
        begin
            for (i = 0; i < 6; i = i + 1) field[i] = 0;
            col = 0;
            chars = 0;
            c = $fgetc(fd);
            while (c != -1 && c != "\n") begin
                if (c == ",") col = col + 1;
                else if (c != 8'h0D && col < 6) field[col] = {field[col], c[7:0]};
                if (c != 8'h0D) chars = chars + 1;
                c = $fgetc(fd);
            end
        end
    endtask

    task check_row;
        begin
            total = total + 1;
            bad = (col != 5) || (field[0] == 0);
            for (i = 1; i < 6; i = i + 1)
                if (field[i] != "0" && field[i] != "1") bad = 1;

            if (bad) begin
                rejected = rejected + 1;
                $display("REJECT %0s: missing or non-binary value (reset='%0s' enable='%0s' a='%0s' b='%0s' expected='%0s')",
                         field[0], field[1], field[2], field[3], field[4], field[5]);
            end else begin
                reset   = (field[1] == "1");
                enable  = (field[2] == "1");
                input_a = (field[3] == "1");
                input_b = (field[4] == "1");
                #10;
                if (output_y === (field[5] == "1")) begin
                    passed = passed + 1;
                    $display("PASS %0s: reset=%b enable=%b a=%b b=%b expected=%0s observed=%b",
                             field[0], reset, enable, input_a, input_b, field[5], output_y);
                end else begin
                    failed = failed + 1;
                    $display("FAIL %0s: expected=%0s observed=%b", field[0], field[5], output_y);
                end
            end
        end
    endtask

    initial begin
        passed = 0; failed = 0; rejected = 0; total = 0;
        if (!$value$plusargs("CSV=%s", path)) path = "inputs/original/practice-data.csv";
        fd = $fopen(path, "r");
        if (fd == 0) begin
            $display("ERROR: cannot open %0s", path);
            $finish;
        end
        $dumpfile("results/waveform.vcd");
        $dumpvars(0, tb_digital_controller);

        read_row;   // skip header
        while (c != -1) begin
            read_row;
            if (chars > 0) check_row;
        end
        $fclose(fd);

        $display("SUMMARY: rows=%0d pass=%0d fail=%0d rejected=%0d", total, passed, failed, rejected);
        if (total == 0) $display("RESULT: NO DATA");
        else if (failed == 0 && rejected == 0) $display("RESULT: ALL PASS");
        else $display("RESULT: NOT PASSED");
        $finish;
    end
endmodule
