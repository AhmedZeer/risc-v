`timescale 1ns/1ps

module testbench;
  reg         clk;
  reg         reset;
  wire [31:0] WriteData;
  wire [31:0] DataAdr;
  wire        MemWrite;
  
  // Clock counting variables
  reg [31:0] clock_count;
  reg [31:0] last_write_clock;

  // DUT instantiation
  top dut (
    clk,
    reset,
    WriteData,
    DataAdr,
    MemWrite
  );  // Dump waveforms for GTKWave
  initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, testbench);
    $dumpvars(0, dut.u_rvsingle.u_dp.rf.regs[10]); // a0 register
  end
  initial begin
    clk   = 0;
    reset = 1;
    clock_count = 0;
    last_write_clock = 0;
    #10   reset = 0;
    
    #50000;
    $display("Simulation completed after 5000ns");
    $finish;
  end
  // 100 MHz clock
  always #10 clk = ~clk;

  // Clock counter
  always @(posedge clk) begin
    if (reset) begin
      clock_count <= 0;
    end else begin
      clock_count <= clock_count + 1;
    end
  end

  always @(negedge clk) begin
    if (MemWrite) begin
      if (last_write_clock == 0) begin
        $display("Time %0t: Memory write - Address: %0d (0x%h), Data: %0d (0x%h) [First write at clock %0d]", 
                 $time, DataAdr, DataAdr, WriteData, WriteData, clock_count);
      end else begin
        $display("Time %0t: Memory write - Address: %0d (0x%h), Data: %0d (0x%h) [Clock %0d, %0d clocks since last write]", 
                 $time, DataAdr, DataAdr, WriteData, WriteData, clock_count, clock_count - last_write_clock);
      end
      last_write_clock <= clock_count;
    end
  end

endmodule
