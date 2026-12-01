`timescale 1ns / 1ps
module ctrl_status_engine
                        #(
                            parameter DEPTH = 8,
                            parameter ADDR_WIDTH = $clog2(DEPTH)
                         )
                        (
                                //inputs
                                input clk,
                                input rst,
                                input wr_req,
                                input rd_req,
                                input [ADDR_WIDTH:0] level,
                                input [ADDR_WIDTH:0] threshold_high,
                                input [ADDR_WIDTH:0] threshold_low,
                                input full,
                                input empty,
                                input overflow_flag,
                                input underflow_flag,
                                //outputs
                                output reg fifo_wr_en,      //ctrl signal
                                output reg fifo_rd_en,      //ctrl signal
                                output reg interrupt,       //interrupt signal
                                output reg almost_full,     //intelligence
                                output reg almost_empty     //intelligence
                         );

 //To avoid level triggering creating pulse triggering
 reg wr_req_d,rd_req_d;
 wire wr_req_pulse,rd_req_pulse;

 always @(posedge clk or posedge rst)
    begin
        if(rst)
            begin
                wr_req_d<=0;
                rd_req_d<=0;
            end
        else
            begin
                wr_req_d<=wr_req;
                rd_req_d<=rd_req;
            end
    end

 assign wr_req_pulse = wr_req & ~wr_req_d;
 assign rd_req_pulse = rd_req & ~rd_req_d;

 always @(posedge clk or posedge rst)
    begin
        if(rst)
            begin
                fifo_wr_en<=0;
                fifo_rd_en<=0;
            end
        else
            begin
                fifo_wr_en <= wr_req_pulse;
                fifo_rd_en <= rd_req_pulse;
            end
    end

 //logic for almost_full and almost_empty
 always @(posedge clk or posedge rst)
    begin
        if(rst)
            begin
                almost_full<=0;
                almost_empty<=0;
            end
        else
            begin
                //default
                almost_full<=0;
                almost_empty<=0;
                if(level>=threshold_high)
                    almost_full<=1;
                else if(level<=threshold_low)
                    almost_empty<=1;
            end
    end

//logic for interrupt signal
always @(posedge clk or posedge rst)
    begin
        if(rst)
            interrupt<=0;
        else if(overflow_flag|underflow_flag|almost_full|almost_empty)
            interrupt<=1;
        else
            interrupt<=0;
    end

endmodule

















//Implementing adaptive threshold logic
//"Adaptive threshold logic is used to dynamically adjust FIFO watermark levels based on runtime traffic conditions, improving efficiency, reducing unnecessary interrupts, and preventing overflow or underflow during varying workloads and reduce power."
// Fewer interrupts -> lower activity -> low power




//`timescale 1ns / 1ps
//module ctrl_status_engine
//                        #(
//                            parameter DEPTH = 8,
//                            parameter ADDR_WIDTH = $clog2(DEPTH)
//                         )
//                        (
//                                //inputs
//                                input clk,
//                                input rst,
//                                input wr_req,
//                                input rd_req,
//                                input [ADDR_WIDTH:0] level,
//                                input [ADDR_WIDTH:0] threshold_high,
//                                input [ADDR_WIDTH:0] threshold_low,
//                                input full,
//                                input empty,
//                                input overflow_flag,
//                                input underflow_flag,
//                                //outputs
//                                output reg fifo_wr_en,      //ctrl signal
//                                output reg fifo_rd_en,      //ctrl signal
//                                output reg interrupt,       //interrupt signal
//                                output reg almost_full,     //intelligence
//                                output reg almost_empty     //intelligence
//                         );

// //To avoid level triggering creating pulse triggering
// reg wr_req_d,rd_req_d;
// wire wr_req_pulse,rd_req_pulse;

// always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                wr_req_d<=0;
//                rd_req_d<=0;
//            end
//        else
//            begin
//                wr_req_d<=wr_req;
//                rd_req_d<=rd_req;
//            end
//    end

// assign wr_req_pulse = wr_req & ~wr_req_d;
// assign rd_req_pulse = rd_req & ~rd_req_d;

// always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                fifo_wr_en<=0;
//                fifo_rd_en<=0;
//            end
//        else
//            begin
//                fifo_wr_en <= wr_req_pulse;
//                fifo_rd_en <= rd_req_pulse;
//            end
//    end
    
//reg [ADDR_WIDTH:0] write_count;
//reg [ADDR_WIDTH:0] read_count;
//reg [ADDR_WIDTH:0] dynamic_high;
//reg [ADDR_WIDTH:0] dynamic_low;

//always @(posedge clk or posedge rst)
//begin
//    if(rst)
//        begin
//            write_count<=0;
//            read_count<=0;
//        end
//    else
//        begin
//            if(wr_req_pulse)
//                write_count<=write_count+1;
//            if(rd_req_pulse)
//                read_count<=read_count+1; 
//        end
//end


//always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                dynamic_high<=5;
//                dynamic_low<=2;
//            end
//        else
//            begin
//                //High write traffic -> earlier warning //High write burst
//                if(write_count>read_count+2)
//                    begin
//                        dynamic_high<=4;
//                        dynamic_low<=1;
//                    end
//               // Low write traffic // High read burst
//               else if(read_count>write_count+2)
//                begin
//                       dynamic_high<=6;
//                       dynamic_low<=3;
//                end
//               //Normal traffic
//               else
//                    begin
//                        dynamic_high<=5;
//                        dynamic_low<=2;
//                    end
//            end
//    end

//wire [ADDR_WIDTH:0] final_high,final_low;
////final_high should be minimum (more strict OR safer boundary depending design intent) OR clean override logic
////final_low should be maximum (avoid too aggressive empty condition)
//assign final_high=(dynamic_high<threshold_high)?dynamic_high:threshold_high;
//assign final_low=(dynamic_low>threshold_low)?dynamic_low:threshold_low;


// //logic for almost_full and almost_empty
// always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                almost_full<=0;
//                almost_empty<=0;
//            end
//        else
//            begin
//                //default
//                almost_full<=0;
//                almost_empty<=0;
//                if(level>=final_high)
//                    almost_full<=1;
//                else if(level<=final_low)
//                    almost_empty<=1;
//            end
//    end

////logic for interrupt signal
//always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            interrupt<=0;
//        else if(overflow_flag|underflow_flag|almost_full|almost_empty)
//            interrupt<=1;
//        else
//            interrupt<=0;
//    end

//endmodule 





//`timescale 1ns / 1ps
//module ctrl_status_engine
//                        #(
//                            parameter DEPTH = 8,
//                            parameter ADDR_WIDTH = $clog2(DEPTH)
//                         )
//                        (
//                                //inputs
//                                input clk,
//                                input rst,
//                                input wr_req,
//                                input rd_req,
//                                input [ADDR_WIDTH:0] level,
//                                input [ADDR_WIDTH:0] threshold_high,
//                                input [ADDR_WIDTH:0] threshold_low,
//                                input full,
//                                input empty,
//                                input overflow_flag,
//                                input underflow_flag,
//                                //outputs
//                                output reg fifo_wr_en,      //ctrl signal
//                                output reg fifo_rd_en,      //ctrl signal
//                                output reg interrupt,       //interrupt signal
//                                output reg almost_full,     //intelligence
//                                output reg almost_empty     //intelligence
//                         );

// //To avoid level triggering creating pulse triggering
// reg wr_req_d,rd_req_d;
// wire wr_req_pulse,rd_req_pulse;

// always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                wr_req_d<=0;
//                rd_req_d<=0;
//            end
//        else
//            begin
//                wr_req_d<=wr_req;
//                rd_req_d<=rd_req;
//            end
//    end

// assign wr_req_pulse = wr_req & ~wr_req_d;
// assign rd_req_pulse = rd_req & ~rd_req_d;

// always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                fifo_wr_en<=0;
//                fifo_rd_en<=0;
//            end
//        else
//            begin
//                fifo_wr_en <= wr_req_pulse;
//                fifo_rd_en <= rd_req_pulse;
//            end
//    end
    
//reg [ADDR_WIDTH:0] write_count;
//reg [ADDR_WIDTH:0] read_count;
//reg [ADDR_WIDTH:0] dynamic_high;
//reg [ADDR_WIDTH:0] dynamic_low;

//// Saturating-counter fix:
//// write_count/read_count are only ADDR_WIDTH+1 bits wide. Under sustained
//// traffic they used to silently wrap back to 0 once they hit their max
//// value ({ADDR_WIDTH+1{1'b1}}), which could suddenly flip the
//// write_count>read_count+2 / read_count>write_count+2 comparisons below
//// and cause dynamic_high/dynamic_low to jump around during long-running
//// operation. Now each counter simply holds at its max value instead of
//// wrapping, so the traffic-direction comparisons stay stable once
//// saturated rather than resetting on overflow.
//localparam [ADDR_WIDTH:0] COUNT_MAX = {(ADDR_WIDTH+1){1'b1}};

//always @(posedge clk or posedge rst)
//begin
//    if(rst)
//        begin
//            write_count<=0;
//            read_count<=0;
//        end
//    else
//        begin
//            if(wr_req_pulse && (write_count != COUNT_MAX))
//                write_count<=write_count+1;
//            if(rd_req_pulse && (read_count != COUNT_MAX))
//                read_count<=read_count+1; 
//        end
//end


//always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                dynamic_high<=5;
//                dynamic_low<=2;
//            end
//        else
//            begin
//                //High write traffic -> earlier warning //High write burst
//                if(write_count>read_count+2)
//                    begin
//                        dynamic_high<=4;
//                        dynamic_low<=1;
//                    end
//               // Low write traffic // High read burst
//               else if(read_count>write_count+2)
//                begin
//                       dynamic_high<=6;
//                       dynamic_low<=3;
//                end
//               //Normal traffic
//               else
//                    begin
//                        dynamic_high<=5;
//                        dynamic_low<=2;
//                    end
//            end
//    end

//wire [ADDR_WIDTH:0] final_high,final_low;
////final_high should be minimum (more strict OR safer boundary depending design intent) OR clean override logic
////final_low should be maximum (avoid too aggressive empty condition)
//assign final_high=(dynamic_high<threshold_high)?dynamic_high:threshold_high;
//assign final_low=(dynamic_low>threshold_low)?dynamic_low:threshold_low;


// //logic for almost_full and almost_empty
// always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            begin
//                almost_full<=0;
//                almost_empty<=0;
//            end
//        else
//            begin
//                //default
//                almost_full<=0;
//                almost_empty<=0;
//                if(level>=final_high)
//                    almost_full<=1;
//                else if(level<=final_low)
//                    almost_empty<=1;
//            end
//    end

////logic for interrupt signal
//always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            interrupt<=0;
//        else if(overflow_flag|underflow_flag|almost_full|almost_empty)
//            interrupt<=1;
//        else
//            interrupt<=0;
//    end

//endmodule






















 












































