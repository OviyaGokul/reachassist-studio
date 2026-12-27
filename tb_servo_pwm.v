`timescale 1ns/1ps
module tb_servo_pwm;
 reg clk=0; always #500 clk=~clk;
 reg rst_n=0,enable=1,cmd_valid=0;
 reg [11:0] c0=500,c1=1250,c2=1500,c3=3000;
 wire [3:0] pwm;wire fault;
 servo_pwm #(.CLK_HZ(1000000),.WATCHDOG_FRAMES(2)) dut(clk,rst_n,enable,cmd_valid,c0,c1,c2,c3,pwm,fault);
 integer i,j;integer high[0:3];
 initial begin
 $dumpfile("servo_pwm.vcd");$dumpvars(0,tb_servo_pwm);
 repeat(4) @(negedge clk);rst_n=1;
 repeat(25) @(negedge clk);cmd_valid=1;@(negedge clk);cmd_valid=0;
 wait(!fault); @(negedge clk);
 for(j=0;j<4;j=j+1) high[j]=0;
 for(i=0;i<20000;i=i+1) begin
  for(j=0;j<4;j=j+1) if(pwm[j]) high[j]=high[j]+1;
  // Change commands mid-frame: must not alter this frame's widths.
  if(i==500) begin c0=1800;c1=1800;c2=1800;c3=1800;cmd_valid=1;end
  if(i==501) cmd_valid=0;
  @(negedge clk);
 end
 if(high[0]!==1000||high[1]!==1250||high[2]!==1500||high[3]!==2000) $fatal(1,"Pulse widths mismatch %d %d %d %d",high[0],high[1],high[2],high[3]);
 for(j=0;j<4;j=j+1) high[j]=0;
 for(i=0;i<20000;i=i+1) begin
  for(j=0;j<4;j=j+1) if(pwm[j]) high[j]=high[j]+1;
  @(negedge clk);
 end
 for(j=0;j<4;j=j+1) if(high[j]!==1800) $fatal(1,"Atomic frame update failed");
 enable=0; #10;if(pwm!==0) $fatal(1,"Disable failed");enable=1;
 repeat(40000) @(negedge clk);
 if(!fault||pwm!==0) $fatal(1,"Watchdog failed");
 $display("PASS: bounded pulse widths, atomic update, output disable, watchdog");
 $finish;
 end
 initial begin #150000000; $fatal(1,"Timeout");end
endmodule
