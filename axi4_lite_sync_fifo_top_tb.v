`timescale 1ns / 1ps
module axi4_lite_sync_fifo_top_tb();

    // =========================================================
    // PARAMETERS
    // =========================================================
    parameter FIFO_DEPTH = 8;
    parameter DATA_WIDTH = 32;
    parameter ADDR_WIDTH = 5;

    // =========================================================
    // CLOCK / RESET
    // =========================================================
    reg clk;
    reg rst;

    // =========================================================
    // AXI WRITE ADDRESS CHANNEL
    // =========================================================
    reg  [ADDR_WIDTH-1:0] awaddr;
    reg                   awvalid;
    wire                  awready;

    // =========================================================
    // AXI WRITE DATA CHANNEL
    // =========================================================
    reg  [31:0] wdata;
    reg         wvalid;
    wire        wready;

    // =========================================================
    // AXI WRITE RESPONSE
    // =========================================================
    reg         bready;
    wire        bvalid;

    // =========================================================
    // AXI READ ADDRESS CHANNEL
    // =========================================================
    reg  [ADDR_WIDTH-1:0] araddr;
    reg                   arvalid;
    wire                  arready;

    // =========================================================
    // AXI READ DATA CHANNEL
    // =========================================================
    reg         rready;
    wire [31:0] rdata;
    wire        rvalid;

    // =========================================================
    // DUT
    // =========================================================
    axi4_lite_sync_fifo_top #(
        .FIFO_DEPTH(FIFO_DEPTH),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    )
    dut (
        .clk(clk),
        .rst(rst),

        .awaddr(awaddr),
        .awvalid(awvalid),
        .awready(awready),

        .wdata(wdata),
        .wvalid(wvalid),
        .wready(wready),

        .bready(bready),
        .bvalid(bvalid),

        .araddr(araddr),
        .arvalid(arvalid),
        .arready(arready),

        .rready(rready),
        .rdata(rdata),
        .rvalid(rvalid)
    );

    // =========================================================
    // CLK_EN MONITOR
    // =========================================================
    // clock_gating is combinational: clk_en = wr_en | rd_en | interrupt.
    // It can pulse high for as little as one cycle during a request, so
    // a $display sampled after a task completes can miss it. This latch
    // catches "clk_en went high at some point since I last cleared it".
    reg clk_en_seen_high;
    always @(posedge clk) begin
        if (dut.clk_en)
            clk_en_seen_high <= 1'b1;
    end

    // =========================================================
    // CLOCK
    // =========================================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // =========================================================
    // WRITE TASK
    // =========================================================
    task axi_write;
        input [ADDR_WIDTH-1:0] addr;
        input [31:0] data;

        begin
            @(posedge clk);

            awaddr  <= addr;
            awvalid <= 1'b1;

            wdata   <= data;
            wvalid  <= 1'b1;

            bready  <= 1'b1;

            wait(awready && wready);

            @(posedge clk);

            awvalid <= 1'b0;
            wvalid  <= 1'b0;

            wait(bvalid);

            @(posedge clk);

            bready <= 1'b0;

            #1;

            $display(
                "[WRITE] addr=0x%02h | data=0x%08h | level=%0d | full=%b | empty=%b | overflow=%b | underflow=%b | clk_en=%b | power_en=%b |",
                addr,
                data,
                dut.level,
                dut.reg_file.status_reg[0],
                dut.reg_file.status_reg[1],
                dut.reg_file.status_reg[2],
                dut.reg_file.status_reg[3],
        
                dut.fifo.clk_en,
                dut.fifo.power_en
            );
        end
    endtask

    // =========================================================
    // READ TASK
    // =========================================================
    task axi_read;
        input [ADDR_WIDTH-1:0] addr;

        begin
            @(posedge clk);

            araddr  <= addr;
            arvalid <= 1'b1;
            rready  <= 1'b1;

            wait(arready);

            @(posedge clk);

            arvalid <= 1'b0;

            wait(rvalid);

            @(posedge clk);

            rready <= 1'b0;

            #1;

            $display(
                "[READ ] addr=0x%02h | rdata=0x%08h | fifo_data=0x%08h | level=%0d | full=%b | empty=%b | overflow=%b | underflow=%b |",
                addr,
                rdata,
                dut.fifo.data_out,
                dut.level,
                dut.reg_file.status_reg[0],
                dut.reg_file.status_reg[1],
                dut.fifo.overflow,
                dut.reg_file.status_reg[3]
            );
        end
    endtask

    // =========================================================
    // CHECK TASK
    // =========================================================
    task check_equal;
        input [31:0] actual;
        input [31:0] expected;
        input [127:0] test_name;

        begin
            if (actual === expected)
                $display("%s PASSED", test_name);
            else
                $display("%s FAILED | Expected=0x%08h | Actual=0x%08h",
                         test_name, expected, actual);
        end
    endtask

    // =========================================================
    // MAIN TEST
    // =========================================================
    initial begin

        rst     = 1'b1;
        awaddr  = 0;
        awvalid = 0;
        wdata   = 0;
        wvalid  = 0;
        bready  = 0;
        araddr  = 0;
        arvalid = 0;
        rready  = 0;

        $display("");
        $display("==================================================");
        $display("RESET TEST");
        $display("==================================================");

        #30;
        rst = 1'b0;
        #20;

        if ((dut.level == 0) &&
            (dut.reg_file.status_reg[0] == 0) &&
            (dut.reg_file.status_reg[1] == 1))
            $display("RESET PASSED");
        else
            $display("RESET FAILED");

        // =====================================================
        // T1 : THRESHOLD HIGH
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T1: WRITE THRESHOLD HIGH = 5");
        $display("==================================================");
        axi_write(5'h0C, 32'd5);
        axi_read(5'h0C);
        check_equal(rdata, 32'd5, "T1");

        // =====================================================
        // T2 : THRESHOLD LOW
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T2: WRITE THRESHOLD LOW = 2");
        $display("==================================================");
        axi_write(5'h10, 32'd2);
        axi_read(5'h10);
        check_equal(rdata, 32'd2, "T2");

        // =====================================================
        // T3 : FIRST FIFO WRITE
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T3: FIRST FIFO WRITE");
        $display("==================================================");
        axi_write(5'h14, 32'hA1B2C3D4);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);
        #2;
        if (dut.level == 1)
            $display("T3 PASSED");
        else
            $display("T3 FAILED | Level=%0d", dut.level);

        // =====================================================
        // T4 : FIFO READ
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T4: FIRST FIFO READ");
        $display("==================================================");
        axi_write(5'h00,32'b10);
        axi_write(5'h00,32'b00);
        axi_read(5'h14);
        if (rdata == 32'hA1B2C3D4)
            $display("T4 PASSED");
        else
            $display("T4 FAILED | Expected=A1B2C3D4 | Actual=%08h", rdata);

        // =====================================================
        // T5 : UNDERFLOW (FIFO is empty here)
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T5: UNDERFLOW TEST");
        $display("==================================================");
        axi_write(5'h00,32'b10);
        axi_write(5'h00,32'b00);
        axi_read(5'h14);
        #2;
        if (dut.fifo.underflow == 1'b1)
            $display("T5 PASSED");
        else
            $display("T5 FAILED | underflow=%b", dut.fifo.underflow);

        // T5b : clear the underflow flag and confirm it drops
        axi_write(5'h00, 32'h00000010); // bit4 = clear_underflow
        axi_write(5'h00, 32'h00000000);
        #2;
        if (dut.fifo.underflow == 1'b0)
            $display("T5b PASSED - underflow cleared");
        else
            $display("T5b FAILED - underflow=%b", dut.fifo.underflow);

        // =====================================================
        // T6 : WRITE THREE VALUES
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T6: WRITE 3 FIFO VALUES");
        $display("==================================================");
        axi_write(5'h14, 32'h11111111);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h22222222);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h33333333);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);
        #2;
        if (dut.level == 3)
            $display("T6 PASSED");
        else
            $display("T6 FAILED | Level=%0d", dut.level);

        // =====================================================
        // T7 : FIFO ORDER
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T7: VERIFY FIFO ORDER");
        $display("==================================================");
        axi_write(5'h00,32'b10);
        axi_write(5'h00,32'b00);
        axi_read(5'h14);
        if (rdata == 32'h11111111)
            $display("T7A PASSED");
        else
            $display("T7A FAILED | Expected=11111111 | Actual=%08h", rdata);

        axi_write(5'h00,32'b10);
        axi_write(5'h00,32'b00);
        axi_read(5'h14);
        if (rdata == 32'h22222222)
            $display("T7B PASSED");
        else
            $display("T7B FAILED | Expected=22222222 | Actual=%08h", rdata);

        axi_write(5'h00,32'b10);
        axi_write(5'h00,32'b00);
        axi_read(5'h14);
        if (rdata == 32'h33333333)
            $display("T7C PASSED");
        else
            $display("T7C FAILED | Expected=33333333 | Actual=%08h", rdata);

        // =====================================================
        // T8 : FILL FIFO TO LEVEL 7
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T8: FILL FIFO TO LEVEL 7");
        $display("==================================================");
        axi_write(5'h14, 32'h00000001);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h00000002);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h00000003);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h00000004);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h00000005);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h00000006);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        axi_write(5'h14, 32'h00000007);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);
        #2;

        $display("FIFO LEVEL = %0d", dut.level);
        $display("FIFO FULL  = %b", dut.reg_file.status_reg[0]);

        if ((dut.level == 7) &&
            (dut.reg_file.status_reg[0] == 1'b1))
            $display("T8 PASSED");
        else
            $display("T8 FAILED");

        // =====================================================
        // T9 : OVERFLOW
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T9: OVERFLOW TEST");
        $display("==================================================");
        axi_write(5'h14, 32'hFFFFFFFF);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);
        #2;

        $display("FIFO LEVEL   = %0d", dut.level);
        $display("FIFO FULL    = %b", dut.reg_file.status_reg[0]);
        $display("FIFO OVERFLOW= %b", dut.fifo.overflow);

        if ((dut.level == 7) &&
            (dut.reg_file.status_reg[0] == 1'b1) &&
            (dut.fifo.overflow == 1'b1))
            $display("T9 PASSED");
        else
            $display("T9 FAILED");

        // T9b : clear the overflow flag and confirm it drops
        axi_write(5'h00, 32'h00000008); // bit3 = clear_overflow
        axi_write(5'h00, 32'h00000000);
        #2;
        if (dut.fifo.overflow == 1'b0)
            $display("T9b PASSED - overflow cleared");
        else
            $display("T9b FAILED - overflow=%b", dut.fifo.overflow);

        // =====================================================
        // T10 : ALMOST FULL
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T10: ALMOST FULL TEST");
        $display("==================================================");
        #2;
        if (dut.ctrl.almost_full == 1'b1)
            $display("T10 PASSED");
        else
            $display("T10 FAILED | almost_full=%b", dut.ctrl.almost_full);

        // =====================================================
        // T11 : READ FROM FULL FIFO
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T11: READ FROM FULL FIFO");
        $display("==================================================");
        axi_write(5'h00, 32'b10);
        axi_write(5'h00, 32'b00);
        axi_read(5'h14);
        if (rdata == 32'h00000001)
            $display("T11 PASSED");
        else
            $display("T11 FAILED | Expected=00000001 | Actual=%08h", rdata);

        // =====================================================
        // T12 : VERIFY LEVEL AFTER READ
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T12: VERIFY LEVEL AFTER READ");
        $display("==================================================");
        if (dut.level == 6)
            $display("T12 PASSED");
        else
            $display("T12 FAILED | Level=%0d", dut.level);

        // =====================================================
        // T13 : CLOCK GATING TEST (real logic, no force)
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T13: CLOCK GATING TEST");
        $display("==================================================");

        // clock_gating is combinational: clk_en = wr_en | rd_en | interrupt.
        // clk_en can therefore never be 0 while a real write/read request
        // is active -- that combination cannot occur through the real
        // interface, so instead of forcing an impossible state we verify
        // the gating logic itself: idle-low, pulse-high on a real
        // request, and held-high by interrupt when one is pending.

        $display("Level before T13 = %0d", dut.level);

        // Step 1: drain 2 entries to land strictly between threshold_low(2)
        // and threshold_high(5), where neither almost_full nor
        // almost_empty holds interrupt asserted -- a genuinely idle window.
        axi_write(5'h00, 32'b10);
        axi_write(5'h00, 32'b00);
        axi_read(5'h14);

        axi_write(5'h00, 32'b10);
        axi_write(5'h00, 32'b00);
        axi_read(5'h14);

        $display("Level after drain = %0d (expect 4)", dut.level);

        // T13a: genuinely idle (no request, no interrupt) -> clk_en=0
        #20;
        if (dut.clk_en == 1'b0)
            $display("T13a PASSED - clk_en=0 when idle");
        else
            $display("T13a FAILED - clk_en=%b", dut.clk_en);

        // T13b: a real FIFO write must pulse clk_en high at some point
        clk_en_seen_high = 1'b0;
        axi_write(5'h14, 32'h11111111);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);
        #2;
        if (clk_en_seen_high == 1'b1)
            $display("T13b PASSED - clk_en pulsed high during a real write");
        else
            $display("T13b FAILED - clk_en never asserted during write");

        $display("Level after write = %0d (expect 5, >= threshold_high)", dut.level);

        // T13c: level is now >= threshold_high(5), so almost_full keeps
        // interrupt asserted -- clk_en should stay high even while fully
        // idle, since interrupt keeps the clock alive for the CPU.
        #20;
        if (dut.clk_en == 1'b1)
            $display("T13c PASSED - clk_en held high by interrupt while idle");
        else
            $display("T13c FAILED - clk_en=%b", dut.clk_en);

        // Restore level back to 6 so downstream tests see what they expect.
        axi_write(5'h14, 32'h22222222);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        if (dut.level == 6)
            $display("T13 restore PASSED - level=6");
        else
            $display("T13 restore FAILED - level=%0d", dut.level);

        // =====================================================
        // T14 : POWER GATING TEST (real sleep_req, no force)
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T14: POWER GATING TEST");
        $display("==================================================");

        // power_gating is combinational: power_en = ~sleep_req. Drive
        // sleep_req for real through the AXI register instead of forcing
        // power_en directly -- this exercises reg_file -> power_gating
        // -> power_en -> fifo_sync_core end to end.

        // Assert sleep_req (control_reg bit2).
        axi_write(5'h00, 32'h00000004);

        if (dut.power_en == 1'b0)
            $display("T14a PASSED - power_en deasserted on sleep_req");
        else
            $display("T14a FAILED - power_en=%b", dut.power_en);

        // Attempt a write while asleep. As with T18, bit2 (sleep_req) must
        // be preserved in the same write as the w_req pulse, since
        // control_reg is a shared register and every write to 0x00
        // reloads ALL of its bits from wdata.
        axi_write(5'h14, 32'hBBBBBBBB);
        axi_write(5'h00, 32'h00000005); // w_req pulse, sleep_req held
        axi_write(5'h00, 32'h00000004); // clear w_req pulse, sleep_req still held

        if (dut.level == 6)
            $display("T14b PASSED - FIFO did not change while asleep");
        else
            $display("T14b FAILED - Level changed to %0d", dut.level);

        // Wake up: clear sleep_req.
        axi_write(5'h00, 32'h00000000);

        if (dut.power_en == 1'b1)
            $display("T14c PASSED - power_en reasserted on wake");
        else
            $display("T14c FAILED - power_en=%b", dut.power_en);

        // =====================================================
        // T15 : ALMOST EMPTY
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T15: ALMOST EMPTY TEST");
        $display("==================================================");
        while (dut.level > 2) begin
            axi_write(5'h00, 32'b10);
            axi_write(5'h00, 32'b00);
            axi_read(5'h14);
        end
        #2;
        $display("Current FIFO LEVEL = %0d", dut.level);
        if (dut.ctrl.almost_empty == 1'b1)
            $display("T15 PASSED");
        else
            $display("T15 FAILED | almost_empty=%b", dut.ctrl.almost_empty);

        // =====================================================
        // T16 : EMPTY FIFO
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T16: EMPTY FIFO");
        $display("==================================================");
        while (dut.level > 0) begin
            axi_write(5'h00, 32'h00000002);
            axi_write(5'h00, 32'b00);
            axi_read(5'h14);
        end
        #2;
        if ((dut.level == 0) &&
            (dut.reg_file.status_reg[1] == 1'b1))
            $display("T16 PASSED");
        else
            $display("T16 FAILED");

        // =====================================================
        // T17 : FINAL UNDERFLOW
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T17: FINAL UNDERFLOW");
        $display("==================================================");
        axi_write(5'h00, 32'h00000002);
        axi_write(5'h00, 32'b0);
        axi_read(5'h14);
        #2;

        if (dut.fifo.underflow == 1'b1)
            $display("T17 PASSED");
        else
            $display("T17 FAILED | underflow=%b", dut.fifo.underflow);

        // T17b : clear the underflow flag and confirm it drops
        axi_write(5'h00, 32'h00000010); // bit4 = clear_underflow
        axi_write(5'h00, 32'h00000000);
        #2;
        if (dut.fifo.underflow == 1'b0)
            $display("T17b PASSED - underflow cleared");
        else
            $display("T17b FAILED - underflow=%b", dut.fifo.underflow);

        // =====================================================
        // T18 : SLEEP REQ TEST (power gating via AXI, not force)
        // =====================================================
        $display("");
        $display("==================================================");
        $display("T18: SLEEP REQ TEST");
        $display("==================================================");

        // FIFO should be empty here (T16/T17 drained it).
        // Put the FIFO to sleep: control_reg bit2 = sleep_req.
        axi_write(5'h00, 32'h00000004); // sleep_req = 1

        #2;
        $display("sleep_req=%b | power_en(top)=%b | power_en(fifo)=%b",
                 dut.reg_file.sleep_req, dut.power_en, dut.fifo.power_en);

        if (dut.power_en == 1'b0)
            $display("T18a PASSED - power_en deasserted on sleep_req");
        else
            $display("T18a FAILED - power_en=%b", dut.power_en);

        // Attempt a write while asleep - level must not change.
        // IMPORTANT: control_reg is a single shared register - bit2 (sleep_req)
        // is reloaded from wdata[2] on EVERY write to 0x00, just like the
        // pulse bits. To pulse w_req while staying asleep we must keep
        // bit2=1 in the same write, then keep it asserted when clearing
        // the pulse too. A plain 0x00000001 write here would silently
        // clear sleep_req (bit2=0) and wake the FIFO mid-test.
        axi_write(5'h14, 32'hDEADBEEF);
        axi_write(5'h00, 32'h00000005); // bit0=w_req pulse, bit2=sleep_req held
        axi_write(5'h00, 32'h00000004); // clear w_req pulse, sleep_req still held

        #2;
        if (dut.level == 0)
            $display("T18b PASSED - FIFO did not change while asleep");
        else
            $display("T18b FAILED - Level changed to %0d", dut.level);

        // Wake up: clear sleep_req.
        axi_write(5'h00, 32'h00000000); // sleep_req = 0

        #2;
        $display("sleep_req=%b | power_en(top)=%b", dut.reg_file.sleep_req, dut.power_en);

        if (dut.power_en == 1'b1)
            $display("T18c PASSED - power_en reasserted on wake");
        else
            $display("T18c FAILED - power_en=%b", dut.power_en);

        // Confirm the FIFO works normally again after waking.
        axi_write(5'h14, 32'hCAFEF00D);
        axi_write(5'h00, 32'h00000001);
        axi_write(5'h00, 32'h00000000);

        #2;
        if (dut.level == 1)
            $display("T18d PASSED - FIFO write succeeded after wake");
        else
            $display("T18d FAILED - Level=%0d", dut.level);

        // Drain it back to empty for cleanliness.
        axi_write(5'h00, 32'b10);
        axi_write(5'h00, 32'b00);
        axi_read(5'h14);
     
     
     
     
     ////////////////////////////////////////////////////////////////////////////
     
     
     //===============================
        // COMPLETE
        // =====================================================
        $display("");
        $display("==================================================");
        $display("ALL INTEGRATION TESTS COMPLETED");
        $display("==================================================");

        #50;
        $finish;
    end

endmodule


























