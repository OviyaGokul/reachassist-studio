`timescale 1ns/1ps
// Four synchronized servo outputs; active-low reset, synchronous command staging.
// Set CLK_HZ to an integer multiple of 1 MHz.
module servo_pwm #(
 parameter integer CLK_HZ = 50_000_000,
 parameter integer WATCHDOG_FRAMES = 5
)(
 input wire clk, rst_n, enable, cmd_valid,
 input wire [11:0] cmd0_us, cmd1_us, cmd2_us, cmd3_us,
 output wire [3:0] pwm,
 output reg watchdog_fault
);
 localparam integer US_TICKS=CLK_HZ/1_000_000;
 localparam integer FRAME_US=20000;
 reg [31:0] divider;
 reg [14:0] frame_us;
 reg [11:0] pending[0:3], active[0:3];
 integer age;
 integer i;
 reg fresh;
 function [11:0] bounded;
 input [11:0] v;
 begin bounded=(v<1000)?12'd1000:(v>2000)?12'd2000:v; end
 endfunction
 assign pwm[0]=rst_n && enable && !watchdog_fault && frame_us<active[0];
 assign pwm[1]=rst_n && enable && !watchdog_fault && frame_us<active[1];
 assign pwm[2]=rst_n && enable && !watchdog_fault && frame_us<active[2];
 assign pwm[3]=rst_n && enable && !watchdog_fault && frame_us<active[3];
 always @(posedge clk) begin
  if(!rst_n) begin
   divider<=0; frame_us<=0; age<=WATCHDOG_FRAMES; fresh<=0; watchdog_fault<=1;
   for(i=0;i<4;i=i+1) begin pending[i]<=1500;active[i]<=1500;end
  end else begin
   if(cmd_valid) begin
    pending[0]<=bounded(cmd0_us);pending[1]<=bounded(cmd1_us);
    pending[2]<=bounded(cmd2_us);pending[3]<=bounded(cmd3_us);fresh<=1;
   end
   if(divider==US_TICKS-1) begin
    divider<=0;
    if(frame_us==FRAME_US-1) begin
     frame_us<=0;
     if(fresh || cmd_valid) begin
      age<=0;watchdog_fault<=0;fresh<=0;
      active[0]<=cmd_valid?bounded(cmd0_us):pending[0];
      active[1]<=cmd_valid?bounded(cmd1_us):pending[1];
      active[2]<=cmd_valid?bounded(cmd2_us):pending[2];
      active[3]<=cmd_valid?bounded(cmd3_us):pending[3];
     end else if(age<WATCHDOG_FRAMES) begin
      age<=age+1;
      if(age==WATCHDOG_FRAMES-1) watchdog_fault<=1;
     end
    end else frame_us<=frame_us+1;
   end else divider<=divider+1;
  end
 end
endmodule
