`timescale 1ns / 1ps
module axi4_lite_inter_reg_file
                                #( parameter ADDR_WIDTH=5, //
                                   parameter DATA_WIDTH=32 //4 bytes
                                )
                                (
                                        input clk,
                                        input rst,
                                        //Address Write Channel
                                            input [ADDR_WIDTH-1:0]awaddr,
                                            input awvalid,
                                            output reg awready,
                                        //Write Data Channel
                                            input [DATA_WIDTH-1:0]wdata,
                                            input wvalid,
                                            output reg wready,
                                        //Write Response Channel (B Channel)
                                            input bready,
                                            output reg bvalid,
                                        //Address Read Channel
                                            input [ADDR_WIDTH-1:0]araddr,
                                            input arvalid,
                                            output reg arready,
                                        //Read Data Channel (R channel)
                                            input rready,
                                            output reg [DATA_WIDTH-1:0]rdata,
                                            output reg rvalid,
                                        //FIFO Control Interface
                                            //CPU outputs
                                            output reg [DATA_WIDTH-1:0] fifo_data_in, //data sending into fifo from reg file, here fifo_data_in reg store only 32 bit data so it means that it stores only one entry of fifo after writing that data into fifo form reg file, the data will pe present in reg file untill you write new 32 bit data when you write new 32 bit data into reg file previous data will be overwritten.
                                                                                      //this is 32 bit reg if you give 1 bit data then also it automatically consider it as 32 bit
                                                                                      //1'b1=00000001;
                                                                                      //32'hAA=32'h000000AA;
                                            output reg sleep_req,
                                            output reg w_req,
                                            output reg r_req,
                                            output reg clear_overflow,   // write-1-pulse to clear sticky overflow
                                            output reg clear_underflow,  // write-1-pulse to clear sticky underflow
                                            output reg [3:0]threshold_high,
                                            output reg [3:0]threshold_low,
                                            //CPU inputs
                                            input [DATA_WIDTH-1:0] fifo_data_out, //data receiving from fifo to reg file
                                            input full,
                                            input empty,
                                            input [3:0]level,
                                            input overflow_flag,
                                            input underflow_flag
                               );
                              //register file (Internal Registers)
                              reg [DATA_WIDTH-1:0] control_reg;
                              reg [DATA_WIDTH-1:0] status_reg;
                              reg [DATA_WIDTH-1:0] level_reg;
                              reg [DATA_WIDTH-1:0] th_high_reg;
                              reg [DATA_WIDTH-1:0] th_low_reg;

                         //CPU->Register file through AXI4 LITE Protocol
                              //Write logic
                              always @(posedge clk or posedge rst)
                              begin
                                if(rst)
                                    begin
                                        awready<=0;
                                        wready<=0;
                                        bvalid<=0;

                                        control_reg<=0;
                                        th_high_reg<=0;
                                        th_low_reg<=0;
                                        fifo_data_in<=0;
                                    end
                                else
                                    begin
                                        awready<=0;
                                        wready<=0;
                                        bvalid<=0;

                                        if(awvalid&&wvalid)
                                            begin
                                                awready<=1;
                                                wready<=1;
                                                bvalid<=1;
                                                case(awaddr)
                                                    5'h00:control_reg<=wdata;
                                                    5'h0C:th_high_reg<=wdata;
                                                    5'h10:th_low_reg<=wdata;
                                                    5'h14:begin
                                                            fifo_data_in<=wdata;
                                                          end
                                                endcase
                                            end
                                    end
                              end

                              //Read Logic
                              always @(posedge clk or posedge rst)
                                begin
                                    if(rst)
                                        begin
                                            arready<=0;
                                            rdata<=0;
                                            rvalid<=0;
                                        end
                                    else
                                        begin
                                            arready<=0;
                                            if(arvalid)
                                                begin
                                                    arready<=1;
                                                    rvalid<=1;
                                                    case(araddr)
                                                        5'h00 : rdata<=control_reg;
                                                        5'h04 : rdata<=status_reg;
                                                        5'h08 : rdata<=level_reg;
                                                        5'h0C : rdata<=th_high_reg;
                                                        5'h10 : rdata<=th_low_reg;
                                                        5'h14 : rdata<=fifo_data_out;
                                                        default : rdata<=0;
                                                    endcase
                                                end
                                           else if(rvalid && rready)
                                                rvalid<=0;
                                        end
                                end

                                //status update logic
                                always @(posedge clk or posedge rst)
                                    begin
                                        if(rst)
                                            begin
                                                status_reg<=0;
                                                level_reg<=0;
                                            end
                                        else
                                            begin
                                                status_reg[0]<=full;
                                                status_reg[1]<=empty;
                                                status_reg[2]<=overflow_flag;
                                                status_reg[3]<=underflow_flag;

                                                level_reg<=level;
                                            end
                                    end

                                //register_file -> Control status Engine
                                //FIFO control signal extraction
                                //  bit0 = w_req (pulse)
                                //  bit1 = r_req (pulse)
                                //  bit2 = sleep_req
                                //  bit3 = clear_overflow (write-1 pulse)
                                //  bit4 = clear_underflow (write-1 pulse)
                                always @(posedge clk or posedge rst)
                                    begin
                                        if(rst)
                                             begin
                                                  w_req            <= 0;
                                                  r_req            <= 0;
                                                  sleep_req        <= 0;
                                                  clear_overflow   <= 0;
                                                  clear_underflow  <= 0;
                                                  threshold_high   <= 0;
                                                  threshold_low    <= 0;
                                             end
                                        else
                                            begin
                                                // default = 0 (IMPORTANT for pulse)
                                                w_req           <= 0;
                                                r_req           <= 0;
                                                clear_overflow  <= 0;
                                                clear_underflow <= 0;

                                                     if(awvalid && wvalid)
                                                         begin
                                                              if(awaddr == 5'h00)
                                                                  begin
                                                                        w_req           <= wdata[0];  // pulse
                                                                        r_req           <= wdata[1];  // pulse
                                                                        sleep_req       <= wdata[2];
                                                                        clear_overflow  <= wdata[3];  // pulse
                                                                        clear_underflow <= wdata[4];  // pulse
                                                                  end
                                                           end

                                                threshold_high <= th_high_reg[3:0];
                                                threshold_low  <= th_low_reg[3:0];
                                           end
                                    end

endmodule

