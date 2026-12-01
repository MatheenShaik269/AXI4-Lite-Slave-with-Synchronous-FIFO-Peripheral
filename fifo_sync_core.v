`timescale 1ns / 1ps
module fifo_sync_core #(
    parameter fifo_depth = 8,
    parameter data_width = 32,
    parameter ADDR_WIDTH = $clog2(fifo_depth)
)(
    input clk,
    input rst,
    // Clock enable (from control engine) for reducing dynamic power
    input clk_en,
    // power enable for reducing static power
    input power_en,
    // Control signals
    input fifo_wr_en,
    input fifo_rd_en,
    // Clear (write-1-to-clear) for the sticky error flags
    input clear_overflow,
    input clear_underflow,
    // Data
    input  [data_width-1:0] data_in,
    output reg [data_width-1:0] data_out,
    // Status
    output full,
    output empty,
    output reg [ADDR_WIDTH:0] level,
    // Error signals (sticky - latched until explicitly cleared)
    output reg overflow,
    output reg underflow
);
    // ==========================
    // POINTERS
    // ==========================
    reg [ADDR_WIDTH-1:0] wr_ptr;
    reg [ADDR_WIDTH-1:0] rd_ptr;

    // ==========================
    // MEMORY
    // ==========================
    reg [data_width-1:0] mem [0:fifo_depth-1];
    wire do_write = fifo_wr_en && !full;
    wire do_read  = fifo_rd_en && !empty;

    // ==========================
    // WRITE LOGIC
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_ptr <= 0;
        end
        else if (clk_en && power_en) begin
            if (do_write) begin
                mem[wr_ptr[ADDR_WIDTH-1:0]] <= data_in;
                wr_ptr <= wr_ptr + 1;
            end
        end
    end

    // ==========================
    // READ LOGIC
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rd_ptr   <= 0;
            data_out <= 0;
        end
        else if (clk_en && power_en) begin
            if (do_read) begin
                data_out <= mem[rd_ptr[ADDR_WIDTH-1:0]];
                rd_ptr   <= rd_ptr + 1;
            end
        end
    end

    // ==========================
    // OVERFLOW FLAG (sticky, set-and-hold, cleared explicitly)
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst)
            overflow <= 0;
        else if (clk_en && power_en && fifo_wr_en && full)
            overflow <= 1;               // write attempted while full
        else if (clear_overflow)
            overflow <= 0;
    end

    // ==========================
    // UNDERFLOW FLAG (sticky, set-and-hold, cleared explicitly)
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst)
            underflow <= 0;
        else if (clk_en && power_en && fifo_rd_en && empty)
            underflow <= 1;              // read attempted while empty
        else if (clear_underflow)
            underflow <= 0;
    end

    // ==========================
    // LEVEL CALCULATION
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst)
            level <= 0;
        else if (clk_en && power_en) begin
            case ({do_write, do_read})
                2'b10:   level <= level + 1; // write only
                2'b01:   level <= level - 1; // read only
                2'b11:   level <= level;     // simultaneous -> no net change
                default: level <= level;
            endcase
        end
    end

    // ==========================
    // STATUS FLAGS
    // ==========================
    assign empty = (rd_ptr == wr_ptr);
    assign full  = (level >= (fifo_depth-1));

endmodule








 









