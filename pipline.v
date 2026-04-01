`define OR   6'b000000
`define ADD  6'b000001
`define SUB  6'b000010
`define CMP  6'b000011
`define ORI  6'b000100
`define ADDI 6'b000101
`define LW   6'b000110
`define SW   6'b000111
`define LDW  6'b001000
`define SDW  6'b001001
`define BZ   6'b001010
`define BGZ  6'b001011
`define BLZ  6'b001100
`define JR   6'b001101
`define J    6'b001110
`define CLL  6'b001111


// ================== MUX Modules ==================
module mux2_1(input sel, input [31:0] in0, in1, output [31:0] out);
  assign out = sel ? in1 : in0;
endmodule

module mux5to1(sel, in0, in1, in2, in3, in4, out);
  input  [2:0] sel;        
  input  [31:0] in0, in1, in2, in3, in4;
  output reg [31:0] out;

  always @(*)
    case (sel)
      3'd0: out = in0;
      3'd1: out = in1;
      3'd2: out = in2;
      3'd3: out = in3;
      3'd4: out = in4;
      default: out = 32'bx;  
    endcase
endmodule

module mux3to1(sel, in0, in1, in2, out);
  input  [1:0] sel;        
  input  [31:0] in0, in1, in2;
  output reg [31:0] out;

  always @(*)
    case (sel)
      2'd0: out = in0;
      2'd1: out = in1;
      2'd2: out = in2;
      default: out = 32'bx; 
    endcase
endmodule

module mux3to1Rd(sel, in0, in1, in2, out);
  input  [1:0] sel;        
  input  [3:0] in0, in1, in2;
  output reg [3:0] out;

  always @(*)
    case (sel)
      2'd0: out = in0;
      2'd1: out = in1;
      2'd2: out = in2;
      default: out = 4'bx; 
    endcase
endmodule 






module mux4to1Rt(sel, in0, in1, in2, in3, out);
  input  [1:0] sel;        
  input  [3:0] in0, in1, in2, in3;
  output reg [3:0] out;

  always @(*)
    case (sel)
      2'd0: out = in0;
      2'd1: out = in1;
      2'd2: out = in2;	
      2'd3: out = in3;
      default: out = 4'bx; 
    endcase
endmodule

module mux4_1(input [1:0] sel, input [31:0] in0, in1, in2, in3, output [31:0] out);
  assign out = (sel == 2'b00) ? in0 :
               (sel == 2'b01) ? in1 :
               (sel == 2'b10) ? in2 :
                                in3;
endmodule

// ================== Functional Modules ==================
module signext(a, ExtOp, y);
  parameter WIDTH = 14;
  input  [WIDTH-1:0] a;
  input     ExtOp;
  output [31:0]      y;

  assign y = ExtOp ? {{(32-WIDTH){a[WIDTH-1]}}, a} :
                     {{(32-WIDTH){1'b0}}, a};
endmodule													   

module PC(clk, NextPC, CurrentPC, en);
  input [31:0] NextPC; 
  input clk;
  input en;
  output reg [31:0] CurrentPC;	 
  
  initial CurrentPC = 0;
  
  always @(posedge clk) begin
    if (en == 1)  
      CurrentPC <= NextPC;	
  end	 
endmodule

module Inst_MEM(clk, en ,address, inst);  
  input en;	
  input clk;
  input [31:0] address;
  output reg [31:0] inst;

  reg [31:0] ROM[65535:0]; // 2^16 locations

  initial begin  
    $display("Loading ROM from InstFile.dat");
    $readmemh("InstFile.dat", ROM);
	inst = 0 ;
  end

  always @(posedge clk) begin 
      #1ps
	  if (en)	  
    inst = ROM[address];  
	
	
  	
	
	
	end
endmodule

module regfile(clk, RegWr, Rs1, Rs2, Rd, WBus, Bus1, Bus2, PCForRegFile);  
  input clk;  
  input [31:0] PCForRegFile;
  input RegWr;				
  input [3:0] Rs1, Rs2, Rd; 
  input [31:0] WBus; 
  output reg [31:0] Bus1, Bus2;

  reg [31:0] rf [15:0];
  
  integer i;
  
  initial begin
    for (i = 0; i < 16; i = i + 1)
      rf[i] = 32'b0;
	rf[3] = 32'd4 ; 
	//rf[6] = 32'd12;
	rf[7] = 32'd14;
  end
  
  always @(negedge clk) begin
	  
    if (RegWr) begin 
      rf[Rd] <= WBus;	
    end	
	
	
    #1ps rf[15] = PCForRegFile;
  end	
  
  always @(posedge clk) begin
    #1ps; // Read delay
    Bus1 = rf[Rs1];
    Bus2 = rf[Rs2];
  end
endmodule

module subtractor(a, b, Z, N, y);
  input [31:0] a, b;			 
  output Z, N;			 
  output [31:0] y;			 
  assign y = a - b;
  assign N = y[31];
  assign Z = ~|y;
endmodule

module compForBranch (a, Z, N) ;
	input [31:0] a ;
	output reg Z, N ;
	always @(*)begin  
		if (a > 0 && a[31] != 1 )begin
			Z = 0 ;
			N = 0 ;
		end
	else if (a == 0)begin 
			Z = 1 ;
			N = 0 ;
	end
	else begin
			Z = 0 ;
			N = 1 ;
	end
	end
endmodule

// ================== Buffer Modules ==================
module instraBuffer(
  input clk,
  input reset,
  input en,
  input [31:0] in,
  output reg [5:0] opbuf,
  output reg [3:0] Rdbuf,
  output reg [3:0] RsBuf,
  output reg [3:0] RtBuf,
  output reg [13:0] ImmBuf
);
  always @(posedge clk) begin 
    if (reset) begin
      opbuf  <= 6'b0;
      Rdbuf  <= 4'b0;
      RsBuf  <= 4'b0;
      RtBuf  <= 4'b0;
      ImmBuf <= 14'b0;
    end else if (en) begin
      opbuf  <= in[31:26];
      Rdbuf  <= in[25:22];
      RsBuf  <= in[21:18];
      RtBuf  <= in[17:14];
      ImmBuf <= in[13:0];
    end
  end
endmodule

module AluBuffer(
  input clk,
  input reset,
  input en,
  input [31:0] Imm,
  input [31:0] A,
  input [31:0] B,
  input [3:0] Rd,
  output reg [31:0] ImmBuf,
  output reg [31:0] ABuf,
  output reg [31:0] BBuf,
  output reg [3:0] RdBuf
);
  always @(posedge clk) begin
    #1ps
    if (reset) begin   
      ImmBuf <= 31'b0;
      ABuf   <= 32'b0;
      BBuf   <= 32'b0;
      RdBuf  <= 4'b0;
    end else if (en) begin 
      RdBuf  <= Rd;	
      ImmBuf <= Imm;
      ABuf   <= A;
      BBuf   <= B;
    end
  end
endmodule

module MemoryBuffer(
  input clk,
  input reset,
  input en,
  input [31:0] R,    
  input [31:0] D,    
  input [3:0] Rd,   
  output reg [31:0] RBuf,
  output reg [31:0] DBuf,
  output reg [3:0] RdBuf
);
  always @(posedge clk) begin 
    #100ps
    if (reset) begin
      RBuf  <= 32'b0;
      DBuf  <= 32'b0;
      RdBuf <= 4'b0;
    end else if (en) begin
      RBuf  <= R;
      DBuf  <= D;
      RdBuf <= Rd;
    end
  end
endmodule

module WBBuffer(
  input clk,
  input reset,
  input en,
  input [3:0] Rd_in,
  input [31:0] WBus_in,
  output reg [3:0] Rd_out,
  output reg [31:0] WBus_out
);
  always @(posedge clk) begin 
    if (reset) begin
      Rd_out   <= 4'b0;
      WBus_out <= 32'b0;
    end else if (en) begin
      Rd_out   <= Rd_in;
      WBus_out <= WBus_in;
    end
  end 
endmodule

module Buffer32(clk, en, in, out);
  input clk;
  input en;
  input [31:0] in;
  output reg [31:0] out;

  always @(posedge clk) begin
    #1fs
    if (en)
      out <= in;
  end
endmodule

module Buffer4(clk, en, in, out);
  input clk;
  input en;
  input [3:0] in;
  output reg [3:0] out;

  always @(posedge clk) begin
    #1fs
    if (en)
      out <= in;
  end
endmodule	 



module Buffer2(clk, en, in, out);
  input clk;
  input en;
  input [1:0] in;
  output reg [1:0] out;

  always @(posedge clk) begin
    #1ps
    if (en)
      out <= in;
  end
endmodule

// ================== ALU Module ==================
module alu(a, b, alucont, result, Z, N);
  input    [31:0] a, b;
  input    [5:0]  alucont;
  output reg [31:0] result;
  output reg  Z, N;

  always @(*) begin
    // Initialize flags
    Z = 0;
    N = 0;
    #1ps
    case (alucont)
      `OR, `ORI : result = a | b;
      `ADD , `ADDI, `LW, `SW, `LDW, `SDW : result = a + b;
      `SUB: result = a - b;
      `CMP: begin
        if (a > b)
          result = 1;
        else if (a == b)
          result = 0;
        else
          result = -1;
      end
      `BZ, `BGZ, `BLZ: begin
        result = 32'bx;
        if (a > 0) begin
          Z = 0;
          N = 0;
        end
        else if (a == 0) begin
          Z = 1;
          N = 0;
        end
        else begin
          Z = 0;
          N = 1;
        end
      end
      default: result = 32'bx;
    endcase
  end
endmodule

// ================== Memory Module ==================
module dataMem(clk, MemRd, MemWr, address, DataIn, Dataout);	   
  input clk, MemRd, MemWr;
  input [31:0] address;
  input [31:0] DataIn;
  output reg [31:0] Dataout;

  reg [31:0] RAM[255:0]; // 256 words
  
  integer i;
  
  initial begin
    for (i = 0; i < 256; i = i + 1)
      RAM[i] = 32'b0;
	RAM[2] = 7 ;
	RAM[3] = 8 ;
  end
  
  always @(posedge clk) begin
    #1ps
    if (MemRd) begin
      Dataout = RAM[address];
    end
	  
  end	
	
  always @(posedge clk) begin  
    #1ps
    if (MemWr) begin
      RAM[address] <= DataIn[31:0];
    end  
	
  end
endmodule

// ================== Control Modules ==================
module mainControl(
  input clk,
  input [5:0] op,
  input [3:0] Rd,
  input stall,
  output reg [1:0] RegSrc,
  output reg [1:0] RegDst,
  output reg RegWr,
  output reg ExtOp,
  output reg ALUSrc,
  output reg MemRd,
  output reg MemWr,
  output reg WBdata,
  output reg ExtOpPlusOne,
  output reg WBORPC,
  output reg J,
  output reg JR
);
  reg whichCycle = 0;
  always @ (posedge clk)begin
	 if (whichCycle == 1) begin
			{RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
			12'bxx_01_1_1_1_1_0_1_1_0;
	 end 
	 
	 
	 
	 
  end  
  
  
  reg  whichCycle2=0;
  
  always @ (posedge clk)begin
	 if (whichCycle2 == 1) begin
			{RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
			12'b10_xx_0_1_1_0_1_x_1_x;
	 end 
	 
	 
	 
	 
  end  
  
  
  always @(*) begin	 
	 if (whichCycle != 1 && whichCycle2 != 1)begin		
	J =0 ;
	JR = 0 ;
    /*if (stall) begin
      ExtOpPlusOne <= 0;*/
   /* end else begin*/
      case (op)
        `OR, `ADD, `SUB, `CMP: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
              12'b00_00_1_0_0_0_0_0_0_0;
        end

        `ORI: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
              12'bxx_00_1_0_1_0_0_0_0_0;
        end

        `ADDI: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
              12'bxx_00_1_1_1_0_0_0_0_0;
        end

        `LW: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
              12'bxx_00_1_1_1_1_0_1_0_0;
        end

        `SW: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
              12'b01_xx_0_1_1_0_1_x_0_x;
        end

        `LDW :begin
			if (whichCycle == 0 ) begin
		  {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
			 12'bxx_00_1_1_1_1_0_1_0_0;
			 whichCycle = 1 ;
			end
		end
		
		
		`SDW :begin
			if (whichCycle == 0 ) begin
		  {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
		  12'b01_xx_0_1_1_0_1_x_0_x; 
		  
		  whichCycle2=1;
			end
		end
		/*begin
          if (Rd[0] == 1'b0) begin
            if (whichCycle == 0) begin
              ExtOpPlusOne <= 0;
              whichCycle <= 1;
            end else begin
              if (op == `LDW) begin
                {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
                    12'bxx_01_1_1_1_1_0_1_1_0;
              end else begin // SDW
                {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
                    12'b10_xx_0_1_1_0_1_x_1_x;
              end
              whichCycle <= 0;
            end
          end else begin
            {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
                12'bxx_xx_0_0_0_0_0_0_0_0;
          end
        end		 */

        `BZ, `BGZ, `BLZ: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
              12'b11_xx_0_1_0_0_0_x_x_x;
        end

        `J: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
		  	  12'bxx_xx_0_1_x_0_0_x_x_x; 
		  	  J = 1 ;
        end

        `CLL: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
		  	12'bxx_10_1_1_x_0_0_x_0_1;
		  	J = 1 ;
        end

        `JR: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
		  	12'bxx_xx_0_x_x_0_0_x_x_x;
		  	JR = 1 ;
        end

        default: begin
          {RegSrc, RegDst, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata, ExtOpPlusOne, WBORPC} =
              12'bxx_xx_0_0_0_0_0_0_0_0;
        end
      endcase
    //end
end	

else if (whichCycle == 1)begin
	whichCycle=0;  
	
	
	
	
end    else if (whichCycle2 == 1)begin
	whichCycle2 =0;  
	
	
end 



end
endmodule

module stall_unit_ldwsdw(
  input clk,
  input [5:0] opcode,
  input [3:0] Rd,
  output reg stall_ldw
);	  
  reg started = 0;
  reg lastWasStall = 0;
  initial stall_ldw = 0;

  always @(posedge clk) begin	  ///==========================
    if (!started) begin
      stall_ldw <= 0;
      lastWasStall <= 0;
      started <= 1;
    end
    else if ((opcode == 6'b001000 || opcode == 6'b001001) && Rd[0] == 1'b0) begin
      if (!lastWasStall) begin
        stall_ldw <= 1;
        lastWasStall <= 1;
      end else begin
        stall_ldw <= 0;
        lastWasStall <= 0;
      end
    end else begin
      stall_ldw <= 0;																									 
      lastWasStall <= 0;
    end
  end
endmodule



module stall_ldwsdw(
  input clk,
  input [5:0] opcode,
  input [3:0] Rd,
  output reg stall_ldw
);	  
  reg started = 0;
  reg lastWasStall = 0;
  initial stall_ldw = 0;

  always @(*) begin
    if (!started) begin
      stall_ldw <= 0;
      lastWasStall <= 0;
      started <= 1;
    end
    else if ((opcode == 6'b001000 || opcode == 6'b001001) && Rd[0] == 1'b0) begin
      if (!lastWasStall) begin
        stall_ldw <= 1;
        lastWasStall <= 1;
      end else begin
        stall_ldw <= 0;
        lastWasStall <= 0;
      end
    end else begin
      stall_ldw <= 0;
      lastWasStall <= 0;
    end
  end
endmodule







module stall_unit_datahazard(
  input [3:0] Rs, Rt,
  input [3:0] Rd_ex,
  input MemRd_ex,
  output reg stall
);	  
  initial stall = 0;

  always @(*) begin
    if ((MemRd_ex === 1'b1) && 
       ((Rd_ex === Rs) || (Rd_ex === Rt)) && 
       (Rd_ex !== 4'bxxxx) && (Rs !== 4'bxxxx) && (Rt !== 4'bxxxx))
      stall = 1;
    else
      stall = 0;
  end
endmodule





module PcCtrl(
  input clk,
  input [5:0] op,         // This input will be connected to opcode_out_ex
  input [3:0] Rd,         // This input will be connected to RdBufAlu
  input zero, neg,
  input BZ,
  input BGZ,
  input BLZ,
  input J,
  input JR,
  output reg [2:0] PCSrc,
  output reg PCWrite,
  output reg RdNotEVEN,
  output reg kill1
  
);

  // This wire combinationally determines if a conditional branch should be taken.
  wire branch_taken = (BZ && zero) || (BGZ && !zero && !neg) || (BLZ && neg);
  always @(BZ or BGZ or BLZ or J or JR) begin
    // 1. Set default values for all outputs (fetch PC+1).
    PCSrc     = 3'b000;
    PCWrite   = 1'b1;
    RdNotEVEN = 1'b0;
	kill1 = 1'b0;
 

    // 2. Prioritize control flow changes. A taken branch is highest.
    if (branch_taken) begin
      // A conditional branch (BZ, BGZ, BLZ) is TAKEN.
      PCSrc = 3'b001;  // Select the branch target address
      kill1 = 1'b1;   // Flush instruction in IF
    
    end
    // Next priority: An unconditional jump
    else if (J) begin
        PCSrc = 3'b100;  // Select calculated target addres
      	kill1 = 1'b1;     // Flush instruction in IF
    end
	else if (JR) begin
        PCSrc = 3'b010;  // Select address from register   
      	kill1 = 1'b1;     // Flush instruction in IF
 
    end
	
    // Other instructions
    else if (op == `LDW || op == `SDW) begin
      if (Rd[0] == 1'b1) begin // Check Rd from EX stage
        RdNotEVEN = 1'b1;
      end
    end
  end
endmodule









// ================== Arithmetic Modules ==================
module adder(a, b, y);		   
  input [31:0] a, b;
  output [31:0] y;
  assign y = a + b;
endmodule 	  


module adder_with_small_delay (
    input [31:0] a, b,
    output reg [31:0] y
);
    always @(*) begin
        #1ps;  // simulate 1ns delay
        y = a + b;
    end
endmodule

module addert(a, b, y, clk);		   
  input [31:0] a, b;
  input clk;
  output reg [31:0] y;
  
  always @(posedge clk)
    y <= a + b;
endmodule

module adderForRd(a, b, y);		   
  input [3:0] a, b;
  output [3:0] y;
  assign y = a + b;
endmodule

// ================== Forwarding Unit ==================
module forwarding_unit(
  input [3:0] Rs, Rt, Rd_exmem, Rd_memwb, Rd_wb,
  input RegWr_exmem, RegWr_memwb, RegWr_wb, MemWr_ex,
  output reg [1:0] forwordsel1, forwordsel2
);
  always @(*) begin
    // Forwarding logic for Rs (ALU input A)
    if (RegWr_exmem && (Rd_exmem == Rs))
      forwordsel1 = 2'b01;
    else if (RegWr_memwb && (Rd_memwb == Rs))
      forwordsel1 = 2'b10;
    else if (RegWr_wb && (Rd_wb == Rs))
      forwordsel1 = 2'b11;
    else
      forwordsel1 = 2'b00;

    // Forwarding logic for Rt (ALU input B or source of SDW)
    if (MemWr_ex) begin
      if (RegWr_exmem && (Rd_exmem == Rt))
        forwordsel2 = 2'b01;
      else if (RegWr_memwb && (Rd_memwb == Rt))
        forwordsel2 = 2'b10;
      else if (RegWr_wb && (Rd_wb == Rt))
        forwordsel2 = 2'b11;
      else
        forwordsel2 = 2'b00;
    end else begin
      if (RegWr_exmem && (Rd_exmem == Rt))
        forwordsel2 = 2'b01;
      else if (RegWr_memwb && (Rd_memwb == Rt))
        forwordsel2 = 2'b10;
      else if (RegWr_wb && (Rd_wb == Rt))
        forwordsel2 = 2'b11;
      else
        forwordsel2 = 2'b00;
    end
  end
endmodule

// ================== Control Buffers ==================
module EXControlBuffer(
  input clk,
  input [5:0] opcode_in,
  input RegWr_in,
  input ALUSrc_in,
  input MemRd_in,
  input MemWr_in,
  input WBdata_in,
  input ExtOpPlusOne_in,
  input WBORPC_in,
  output reg [5:0] opcode_out,
  output reg RegWr_out,
  output reg ALUSrc_out,
  output reg MemRd_out,
  output reg MemWr_out,
  output reg WBdata_out,
  output reg ExtOpPlusOne_out,
  output reg WBORPC_out,
  output reg BZ,
  output reg BLZ,
  output reg BGZ
);
  always @(posedge clk ) begin
    opcode_out <= opcode_in;
    RegWr_out <= RegWr_in;
    ALUSrc_out <= ALUSrc_in;
    MemRd_out <= MemRd_in;
    MemWr_out <= MemWr_in;
    WBdata_out <= WBdata_in;
    ExtOpPlusOne_out <= ExtOpPlusOne_in;
    WBORPC_out <= WBORPC_in;
	if (opcode_in == `BZ)begin
		 BZ =  1'b1;
		 BLZ = 1'b0;
		 BGZ = 1'b0;
	end
  else if (opcode_in == `BGZ)begin
	  	 BZ =  1'b0;
		 BLZ = 1'b0;
		 BGZ = 1'b1;
  end
  else if (opcode_in == `BLZ)begin
	  	 BZ =  1'b0;
		 BLZ = 1'b1;
		 BGZ = 1'b0;
  end
  else begin
	     BZ =  1'b0;
		 BLZ = 1'b0;
		 BGZ = 1'b0;
	end	
  end 
endmodule

module MEMControlBuffer(
  input clk,
  input RegWr_in,
  input MemRd_in,
  input MemWr_in,
  input WBdata_in,
  input WBORPC_in,
  output reg RegWr_out,
  output reg MemRd_out,
  output reg MemWr_out,
  output reg WBdata_out,
  output reg WBORPC_out
);
  always @(posedge clk) begin
    RegWr_out <= RegWr_in;
    MemRd_out <= MemRd_in;
    MemWr_out <= MemWr_in;
    WBdata_out <= WBdata_in;
    WBORPC_out <= WBORPC_in;
  end
endmodule

module WBControlBuffer(
  input clk,
  input RegWr_in,
  input WBORPC_in,
  output reg RegWr_out,
  output reg WBORPC_out
);																									   
  always @(posedge clk) begin
    RegWr_out <= RegWr_in;
    WBORPC_out <= WBORPC_in;
  end
endmodule

// ================== Main Processor ==================
module piplinedProcessor(input clk);
  // Wires and registers
  wire [31:0] instr;
  wire [31:0] Bus1;
  wire [31:0] Bus2;
  wire [31:0] afterExt;
  wire [31:0] afterExtPlusOne;
  wire [31:0] afterMuxExt; 
  wire [31:0] afterMuxAlUSrc;  
  wire [31:0] resultOfALU;
  wire [31:0] Dataout;
  wire [31:0] WBus;
  wire [31:0] WBusaftermux;
  wire [31:0] CurrentPC;
  wire [31:0] NextPC; 
  wire [31:0] branchTarget;
  wire [31:0] forwordOut1;
  wire [31:0] forwordOut2;
  
  wire [3:0] afterRdPlusOne;
  wire [3:0] afterRtPlusOne;
  wire [3:0] afterRdMux;   
  wire [3:0] afterRtMux;

  wire WBORPC, ExtOpPlusOne, RegWr, ExtOp, ALUSrc, MemRd, MemWr, WBdata; 
  wire [1:0] RegDst, RegSrc;
  wire [2:0] PCSrc;
  wire PCWrite, RdNotEVEN;
  wire Z, N;  
  
  wire [31:0] one = 32'd1; 	   
  wire [3:0] oneForRd = 4'd1; 
  wire [3:0] zeroForRt = 4'd0; 
  wire [3:0] fourteenForRd = 4'd14; 
  wire [31:0] next_pc_full;
  
 wire [13:0] imm = outOfMuxBrforeInstra[13:0]; 
wire [3:0] rt = outOfMuxBrforeInstra[17:14]; 
wire [3:0] rs = outOfMuxBrforeInstra[21:18];
wire [3:0] rd = outOfMuxBrforeInstra[25:22];	
wire [5:0] opcode = outOfMuxBrforeInstra[31:26];	
  
  wire [3:0] Rdbuf, RsBuf, RtBuf;
  wire [5:0] opbuf; 
  wire [13:0] ImmBuf; 
  wire [31:0] ImmBufAlu; 
  wire [31:0] ABuf, BBuf;	
  wire [3:0] RdBufAlu;
  wire [31:0] RBuf, DBuf; 
  wire [3:0] RdBufMem;
  wire [3:0] RdBufWB; 
  wire [31:0] WBusBuf; 
  
  // Control signals
  wire en1 = 1;
  wire en2 = 1;
  wire en3 = 1;
  wire en4 = 1;
  wire reset1 = 0;
  wire reset2 = 0;
  wire reset3 = 0;
  wire reset4 = 0;	
  
  wire [5:0] opcode_out_ex;
  wire RegWr_out_ex;
  wire ALUSrc_out_ex;
  wire MemRd_out_ex;
  wire MemWr_out_ex;
  wire WBdata_out_ex;
  wire ExtOpPlusOne_out_ex;
  wire WBORPC_out_ex;
  wire RegWr_out_mem;
  wire MemRd_out_mem;
  wire MemWr_out_mem;
  wire WBdata_out_mem;
  wire WBORPC_out_mem;   
  wire RegWrOutWb;
  wire WBORPC_out_wb;
  wire [31:0] afterDummyImmBuf;
  
  wire [31:0] next_pc_full_afterBuff1;
  wire [31:0] next_pc_full_afterBuff2; 
  wire [31:0] next_pc_full_afterBuff3; 
  wire [31:0] next_pc_full_afterBuff4; 
  
  wire enForPC1 = 1;
  wire enForPC2 = 1;
  wire enForPC3 = 1;		
  wire enForPC4 = 1;
  wire DumyEnBuf = 1 ;
  
  wire [1:0] forwordsel1, forwordsel2;  
  wire [31:0] branchTargetAfterBuf;	
  wire [31:0] resultOfALUDumy;
  wire branchen = 1;
  wire dumyen = 1; 
  wire PCWrite2;
  
  wire stall_ldwsdw;
  wire stall_datahazard;
  wire stall;
  wire IFID_write;
  wire insertBubble;
  
  wire J ;
  wire BZ ;
  wire BLZ ;
  wire BGZ ;
  wire JR ;
  wire [31:0]outOfMuxBrforeInstra;
  wire kill1;
  
  assign stall = stall_ldwsdw | stall_datahazard;
  assign IFID_write = ~stall;
  assign PCWrite2 = ~stall;
  assign insertBubble = stall_datahazard  ;
  
  
  // Instantiate modules
  adder adder2(CurrentPC, one, next_pc_full);	
  
  Buffer32 buf32_1(clk, enForPC1, next_pc_full, next_pc_full_afterBuff1);
  
  adder adder3(next_pc_full_afterBuff1, afterExt, branchTarget); 
  
  
  Buffer32 branchTargetBuf(clk, branchen, branchTarget, branchTargetAfterBuf);
  
  mux5to1 mux5(PCSrc, next_pc_full, branchTargetAfterBuf, Bus1,CurrentPC,branchTarget, NextPC);
  
  PC P1(clk, NextPC, CurrentPC, PCWrite);  	
  
  stall_unit_ldwsdw stall1(
    .clk(clk),
    .opcode(instr [31:26]),
    .Rd(instr [25:22]),
    .stall_ldw(stall_ldwsdw)
  );	
  
  
  
  
  
  
  stall_unit_datahazard stall2(
    .Rs(RsBuf),
    .Rt(afterRtMux),
    .Rd_ex(RdBufAlu),
    .MemRd_ex(MemRd_out_ex),
    .stall(stall_datahazard)
  );
  
  Inst_MEM IM1(clk,IFID_write ,CurrentPC, instr); 
  
  
  
  mux2_1 m0(kill1,instr,32'b0,outOfMuxBrforeInstra);   
  
  
  
  
  	mux4to1Rt muxForRt(RegSrc, rt  , rd , afterRdPlusOne, zeroForRt, afterRtMux);  
  
  
  instraBuffer instraBuffer1(clk, reset1, dumyen , {opcode, afterRdMux , rs , afterRtMux  , imm  } , opbuf, Rdbuf, RsBuf, RtBuf, ImmBuf);
  
  Buffer32 buf32_2(clk, enForPC2, next_pc_full, next_pc_full_afterBuff2);
  Buffer32 buf32_3(clk, enForPC3, next_pc_full_afterBuff2, next_pc_full_afterBuff3);
  Buffer32 buf32_4(clk, enForPC4, next_pc_full_afterBuff3, next_pc_full_afterBuff4);
  
  // adderForRd adderForRd1(Rdbuf, oneForRd, afterRdPlusOne); 		 
  
  	 adderForRd adderForRd1(rd, oneForRd, afterRdPlusOne); 	
  
  wire [1:0] wireRd;
  
  
     
  Buffer2  Buffer2rd (clk, enForPC1 , RegDst , wireRd);
  
  
  					//
 // mux3to1Rd mux6(wireRd, Rdbuf , afterRdPlusOne  , fourteenForRd, afterRdMux);	  
  
  
  	  mux3to1Rd mux6(wireRd, rd , afterRdPlusOne  , fourteenForRd, afterRdMux);
  
  
  
  
  regfile rf1(clk, RegWrOutWb, RsBuf, RtBuf , RdBufWB, WBusaftermux, Bus1, Bus2, CurrentPC);  
  
  signext s1(ImmBuf, ExtOp, afterExt);	 
  
  adder adder1(afterExt, one, afterExtPlusOne); 
  
  mux2_1 mux1(ExtOpPlusOne, afterExt, afterExtPlusOne, afterMuxExt);
  
 Buffer32 DumyBufImm (clk, DumyEnBuf, afterMuxExt , afterDummyImmBuf);
  
  forwarding_unit fwd(
    RsBuf,
    afterRtMux,
    RdBufAlu,
    RdBufMem,
    RdBufWB,
    RegWr_out_ex,
    RegWr_out_mem,
    RegWrOutWb,
    MemWr_out_ex,
    forwordsel1,
    forwordsel2
  );
  
  mux4_1 muxForword1(forwordsel1, Bus1, resultOfALU, WBus, WBusBuf, forwordOut1);
  mux4_1 muxForword2(forwordsel2, Bus2, resultOfALU, WBus, WBusBuf, forwordOut2);
  
  wire [3:0] DumyRdbuf;
  wire enForDumyRdbuf = 1; 
  
  
  
  Buffer4 Buffer4DumyRd(clk, enForDumyRdbuf, Rdbuf  , DumyRdbuf);
  																				   //
  AluBuffer aluBuf(clk, reset2, en2, afterDummyImmBuf, forwordOut1 , forwordOut2, DumyRdbuf, ImmBufAlu, ABuf, BBuf, RdBufAlu);	

  
  mux2_1 mux2(ALUSrc_out_ex, BBuf, ImmBufAlu , afterMuxAlUSrc); 
  
  
  
  
  
  alu alu1(ABuf, afterMuxAlUSrc, opcode_out_ex, resultOfALU, Z, N);
  
  MemoryBuffer memBuf(clk, reset3, en3, resultOfALU, BBuf, RdBufAlu, RBuf, DBuf, RdBufMem);
  dataMem DM1(clk, MemRd_out_mem, MemWr_out_mem, RBuf, DBuf, Dataout);
  
  Buffer32 Buffer32_dumy(clk, dumyen, resultOfALU, resultOfALUDumy);  
  wire [3:0] DumyRdbufMem;
  wire enForDumyRdbufMem = 1;
  Buffer4 Buffer4DumyRdbufMem(clk, enForDumyRdbufMem, RdBufMem, DumyRdbufMem);
  
  mux2_1 mux3(WBdata_out_mem, resultOfALUDumy, Dataout, WBus);
  WBBuffer wbBuf(clk, reset4, en4, DumyRdbufMem, WBus, RdBufWB, WBusBuf);
  wire [31:0]delNextPc , delCS;
  Buffer32 dealyCs(clk, dumyen, WBORPC_out_wb, delCS);
  Buffer32 dealyPc(clk, dumyen, next_pc_full_afterBuff4, delNextPc);
  mux2_1 mux4(delCS, WBusBuf, delNextPc, WBusaftermux); 
  
  
  EXControlBuffer EXControlBuffer1(
    clk,
    opbuf,
    insertBubble ? 1'b0 : RegWr,
    insertBubble ? 1'b0 : ALUSrc,
    insertBubble ? 1'b0 : MemRd,
    insertBubble ? 1'b0 : MemWr,
    insertBubble ? 1'b0 : WBdata,
    insertBubble ? 1'b0 : ExtOpPlusOne,
    insertBubble ? 1'b0 : WBORPC,
    opcode_out_ex,
    RegWr_out_ex,
    ALUSrc_out_ex,
    MemRd_out_ex,
    MemWr_out_ex,
    WBdata_out_ex,
    ExtOpPlusOne_out_ex,
    WBORPC_out_ex,
	BZ,
	BLZ,
	BGZ
  );
  
  MEMControlBuffer MEMControlBuffer1(
    clk,
    RegWr_out_ex,
    MemRd_out_ex,
    MemWr_out_ex,
    WBdata_out_ex,
    WBORPC_out_ex,
    RegWr_out_mem,
    MemRd_out_mem,
    MemWr_out_mem,
    WBdata_out_mem,
    WBORPC_out_mem
  );
  
  WBControlBuffer WBControlBuffer1(
    clk,
    RegWr_out_mem,
    WBORPC_out_mem,
    RegWrOutWb,
    WBORPC_out_wb
  );
  
  mainControl c1(
    clk,
    opbuf,
    RdBuf,
    stall,
    RegSrc,
    RegDst,
    RegWr,
    ExtOp,
    ALUSrc,
    MemRd,
    MemWr,
    WBdata,
    ExtOpPlusOne,
    WBORPC,
	J,
	JR
  );
  
  wire 	Zsub;
  wire 	Nsub;
  
  compForBranch CMP (forwordOut1, Zsub, Nsub);
  
  PcCtrl pcC1(clk, opcode  , rd , Zsub , Nsub ,BZ,BGZ,BLZ,J,JR,PCSrc, PCWrite, RdNotEVEN,kill1);
endmodule  

/////////////////////////test bench///////////////////////////////////
`timescale 1ns / 1ps
module tb_pipelinedProcessor();

reg clk;
wire [31:0] PC;
integer cycle_count = 0;

// Instantiate the processor
piplinedProcessor uut (.clk(clk));

// Clock generation (100 MHz)
always #5 clk = ~clk;

// Hierarchical access to internal signals
wire [31:0] regfile [0:15];
wire [31:0] data_mem [0:255];
wire [31:0] if_instr, id_instr, ex_alu_result, mem_data_out, wb_data;
wire [3:0] wb_rd;

genvar i;
generate
    for (i = 0; i < 16; i = i + 1) begin
        assign regfile[i] = uut.rf1.rf[i];
    end
    for (i = 0; i < 256; i = i + 1) begin
        assign data_mem[i] = uut.DM1.RAM[i];
    end
endgenerate

assign if_instr = uut.instr;
assign id_instr = {uut.opbuf, uut.Rdbuf, uut.RsBuf, uut.RtBuf, uut.ImmBuf};
assign ex_alu_result = uut.resultOfALU;
assign mem_data_out = uut.Dataout;
assign wb_data = uut.WBusaftermux;
assign wb_rd = uut.RdBufWB;
assign PC = uut.CurrentPC;

// Display header
task display_header;
    $display("\n%5s | %8s | %24s | %24s | %24s | %24s | %8s | %24s", 
             "Cycle", "PC", "IF Stage", "ID Stage", "EX Stage", "MEM Stage", "WB Reg", "WB Data");
    $display("------+----------+--------------------------+--------------------------+--------------------------+--------------------------+----------+--------------------------");
endtask

// Display pipeline state
task display_pipeline;
    $display("%5d | %8h | %24h | %24h | %24h | %24h | %8d | %24h",
             cycle_count,
             PC,
             if_instr,
             id_instr,
             ex_alu_result,
             mem_data_out,
             wb_rd,
             wb_data);
endtask

// Display register file
task display_regfile;
    $display("\nRegister File Contents:");
    $display("R0  = %h", regfile[0]);
    $display("R1  = %h", regfile[1]);
    $display("R2  = %h", regfile[2]);
    $display("R3  = %h", regfile[3]);
    $display("R4  = %h", regfile[4]);
    $display("R5  = %h", regfile[5]);
    $display("R6  = %h", regfile[6]);
    $display("R7  = %h", regfile[7]);
    $display("R8  = %h", regfile[8]);
    $display("R9  = %h", regfile[9]);
    $display("R10 = %h", regfile[10]);
    $display("R11 = %h", regfile[11]);
    $display("R12 = %h", regfile[12]);
    $display("R13 = %h", regfile[13]);
    $display("R14 = %h", regfile[14]);
    $display("R15 = %h", regfile[15]);
endtask

// Display memory contents (non-zero only)
task display_memory;
    integer i;
    $display("\nData Memory Contents (non-zero values):");
    for (i = 0; i < 256; i = i + 1) begin
        if (data_mem[i] !== 0) begin
            $display("Addr %h = %h", i, data_mem[i]);
        end
    end
endtask

// Main simulation
initial begin
    // Initialize and reset
    clk = 0;
    #100;
    
    $display("==================== PIPELINED PROCESSOR SIMULATION ====================");
    $display("Initial Register State:");
    display_regfile();
    
    // Start monitoring
    display_header();
    
    // Run simulation
    for (integer i = 0; i < 50; i = i + 1) begin
        @(negedge clk); // Sample at negative edge for stability
        display_pipeline();
        cycle_count = cycle_count + 1;
    end
    
    // Final state
    $display("\n==================== SIMULATION COMPLETED ====================");
    $display("Final State:");
    display_regfile();
    display_memory();
    
    $finish;
end

endmodule