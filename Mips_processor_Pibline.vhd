library ieee;
use ieee.std_logic_1164.all;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
entity Mips_Processor_Pipline is
port (
	CLK: in std_logic
);
end  Mips_Processor_Pipline;
architecture behavier of Mips_Processor_Pipline is
Component SIGN_EXTEND is
    Port ( INPUT : in  STD_LOGIC_VECTOR (15 downto 0);
           OUTPUT : out  STD_LOGIC_VECTOR (31 downto 0));
end Component;
Component SHIFT is
    Port ( INPUT : in  STD_LOGIC_VECTOR (31 downto 0);
           OUTPUT : out  STD_LOGIC_VECTOR (31 downto 0));
end Component;
Component Jump_Shift is
    Port ( INPUT : in  STD_LOGIC_VECTOR (25 downto 0);
           OUTPUT : out  STD_LOGIC_VECTOR (27 downto 0));
end Component;

Component reg_file is
    port (
        clk : in  std_logic;
        we  : in std_logic; --wrtie enable                                     
        
        read1_addr     : in std_logic_vector(4 downto 0);
	read2_addr     : in std_logic_vector(4 downto 0);
	write_addr     : in std_logic_vector(4 downto 0);
        data_in    : in  std_logic_vector(31 downto 0);
        data_out_1 : out std_logic_vector(31 downto 0);
	data_out_2 : out std_logic_vector(31 downto 0)
    );
end Component;
Component instruction_momery_new is 
port(
address:in std_logic_vector(31 downto 0); 
word_out:out std_logic_vector(31 downto 0)
);
end Component;
Component data_mem is
    port (
        clk : in  std_logic;
        we  : in std_logic;
	re  : in std_logic;                                      
        
        addr     : in std_logic_vector(31 downto 0);                   
        data_in  : in std_logic_vector(31 downto 0);                   
        data_out : out std_logic_vector(31 downto 0)
    );
end Component;
Component Control_Unit is 
port ( 

op_code: in std_logic_vector (5 downto 0);
Regdst: out std_logic;
Jump: out std_logic;
Branch: out std_logic;
Memread: out std_logic;
Memtoreg: out std_logic;
Alu_op: out std_logic_vector (1 downto 0) ;
Memwrite: out std_logic;
Alusrc: out std_logic;
Regwrite: out std_logic
);
end Component;
Component ALU_Control_unit is 
port ( 

alu_op: in std_logic_vector (1 downto 0);
funct : in std_logic_vector (5 downto 0);
alu_control: out std_logic_vector (3 downto 0) 
);
end Component;
Component ALU is 
port ( 

alu_control: in std_logic_vector (3 downto 0);
opr1 : in std_logic_vector (31 downto 0);
opr2 : in std_logic_vector (31 downto 0);
result: inout std_logic_vector (31 downto 0);
zero_flag: out std_logic
);
end Component;
Component Adder is
    port (  
        A: in  std_logic_vector(31 downto 0);
        B: in  std_logic_vector(31 downto 0);
       Sum: out std_logic_vector(31 downto 0));
end Component;
Component PC is
    Port ( 
	CLK: in  STD_LOGIC;
	LOAD : in  STD_LOGIC_VECTOR (31 downto 0):=x"00000000";
           PC_OUTPUT : out  STD_LOGIC_VECTOR (31 downto 0):=x"00000000");
end Component;
Component Mux is
    port (
       A: in  std_logic_vector(31 downto 0);
       B: in  std_logic_vector(31 downto 0);
       Sel: in  std_logic;
       Y: out std_logic_vector(31 downto 0));
end  Component ;
Component Mux_5 is
    port (
       A_5: in  std_logic_vector(4 downto 0);
       B_5: in  std_logic_vector(4 downto 0);
       Sel_5: in  std_logic;
       Y_5: out std_logic_vector(4 downto 0));
end  Component ;
Component IF_ID_StateRegister is
    Port ( 
	CLK: in  STD_LOGIC;
	IF_ID_Write: in  STD_LOGIC;
	LOAD : in  STD_LOGIC_VECTOR (63 downto 0):= (others => '0');
    OUTPUT : out  STD_LOGIC_VECTOR (63 downto 0):= (others => '0')
    );
end Component;

Component Equality_Comparator is
    Port (
        A : in  std_logic_vector(31 downto 0);
        B : in  std_logic_vector(31 downto 0);
        EqualFlag : out std_logic          
    );
end Component;
Component Mux_Stall_Or_Continue is
    port (
       A: in  std_logic_vector(9 downto 0);
       Sel: in  std_logic;
       Y: out std_logic_vector(9 downto 0));
end Component;
Component Hazard_detection is
    port(
        memread_ID_EX : in std_logic; 
        rt_ID_EX      : in std_logic_vector(4 downto 0); 
        rs_IF_ID      : in std_logic_vector(4 downto 0);  
        rt_IF_ID      : in std_logic_vector(4 downto 0);  
        pcwrite       : out std_logic;     
        if_id_write   : out std_logic;      
        id_ex_mux_sel : out std_logic       
    );
end Component;
Component ID_EX_StateRegister is
    Port ( 
	CLK: in  STD_LOGIC;
	LOAD : in  STD_LOGIC_VECTOR (120 downto 0):= (others => '0');
        OUTPUT : out  STD_LOGIC_VECTOR (120 downto 0):= (others => '0')
    );
end Component ;



Component Mux_4_1 is
    port (
       A: in  std_logic_vector(31 downto 0);
       B: in  std_logic_vector(31 downto 0);
       C: in  std_logic_vector(31 downto 0);
       D: in  std_logic_vector(31 downto 0);
       Sel: in std_logic_vector(1 downto 0);
       Y: out std_logic_vector(31 downto 0));
end  Component ;
Component Forwarding_unit is
port (

    WB_EX_MEM       : in std_Logic; 
    WB_MEM_WB       : in std_Logic;    
    RT_OR_RD_EX_MEM : in std_logic_vector (4 downto 0);  
    RT_OR_RD_MEM_WB : in std_logic_vector (4 downto 0);  
    RS_ID_EX        : in std_logic_vector (4 downto 0);  
    RT_ID_EX        : in std_logic_vector (4 downto 0);  
    Sel_MUX_RS      : out std_logic_vector (1 downto 0);  
    Sel_MUX_RT      : out std_logic_vector (1 downto 0)   
);
end Component;
Component EX_MEM_StateRegister is
    Port ( 
	CLK: in  STD_LOGIC;
	LOAD : in  STD_LOGIC_VECTOR (72 downto 0):= (others => '0');
    	OUTPUT : out  STD_LOGIC_VECTOR (72 downto 0):= (others => '0')
    );
end Component ;

Component MEM_WB_StateRegister is
    Port ( 
	CLK: in  STD_LOGIC;
	LOAD : in  STD_LOGIC_VECTOR (70 downto 0):= (others => '0');
    OUTPUT : out  STD_LOGIC_VECTOR (70 downto 0):= (others => '0')
    );
end Component;

signal Jump_Address,pc_out,pc_out_Fetch,ReadData1,ReadData2,SignExtendOut,MuxAluSrcOut,AluResult,DataMemOut,MuxMemToRegOut,NextInsAdderOut,BranchShiftOut,BranchAdderOut,MuxBranchOut,MuxJumpOut: std_logic_vector(31 downto 0);
signal ins_out,ins_MEM_out,RT_Mux_FWD_out,RS_Mux_FWD_out,EX_MEM_Alu_output: std_logic_vector(31 downto 0);
signal newClk,Branch_flag,ZeroFlag_ALu,Comparator_Output,Regdst,Jump ,Branch,Memread,Memtoreg,Memwrite,Alusrc,Regwrite,IF_ID_Write_stall,id_ex_mux_sel,memread_ID_EX,pcwrite ,WB_EX_MEM,WB_MEM_WB,Regwrite_Mem_WB:std_logic;
signal Alu_op,Sel_MUX_RT,Sel_MUX_RS:std_logic_vector (1 downto 0) ;
signal Mux_Regdst_out,rt_ID_EX ,RT_OR_RD_EX_MEM,RT_OR_RD_MEM_WB,Mux_Regdst_out_WB:std_logic_vector (4 downto 0) ;
signal AluControlOut :std_logic_vector (3 downto 0) ;
signal JumpShiftLeftOut: std_logic_vector (27 downto 0);
signal IF_ID_Output,IF_ID_input: std_logic_vector (63 downto 0);
signal id_ex_mux_output,Mux_Stall_Or_Continue_Input:std_logic_vector (9 downto 0);
signal ID_EX_Output,ID_EX_input: std_logic_vector (120 downto 0);
signal EX_MEM_Output,EX_MEM_Input:std_logic_vector (72 downto 0);
signal MEM_WB_Output,MEM_WB_Input:std_logic_vector (70 downto 0);
begin
-- the concatnet of data in state register is from up to down from image
FETCH_STAGE_BLOCK_LABEL: if TRUE generate
-- Fetch-stage
newClk<=CLK and pcwrite;
pc_x: PC port map(newClk ,MuxJumpOut,pc_out_Fetch);

	-- instruction-memory --
inst_mem_x: instruction_momery_new port map(pc_out_Fetch,ins_MEM_out);

	-- adder to get next instruction address --
next_ins_adder_x: Adder port map(pc_out_Fetch,"00000000000000000000000000000100",NextInsAdderOut);

	-- this the first mux that determine the Pc in sigle cycle --
Branch_flag<=Branch and Comparator_Output;
Mux_Branch_x: Mux port map(NextInsAdderOut,BranchAdderOut,Branch_flag,MuxBranchOut); 
 	
	-- this second mux to determine next instr select between first mux out and the jump address --
Mux_Jump_x: Mux port map(MuxBranchOut,Jump_Address,Jump,MuxJumpOut);

	-- stage-register --
IF_ID_input<=NextInsAdderOut&ins_MEM_out;
IF_ID_StateRegister_x: IF_ID_StateRegister port map(CLK,IF_ID_Write_stall,IF_ID_input,IF_ID_Output);

-- 63-32 --> PC+4
-- 31-0 --> instruction

end generate FETCH_STAGE_BLOCK_LABEL;

DECODE_STAGE_BLOCK_LABEL: if TRUE generate

-- Decode-stage
		-- put the output of fetch stage to input of decode stage --
ins_out<=IF_ID_Output(31 downto 0);
pc_out<=IF_ID_Output(63 downto 32);

		-- register-file --
reg_file_x: reg_file port map(CLK,Regwrite_Mem_WB,ins_out(25 downto 21),ins_out(20 downto 16),Mux_Regdst_out_WB,MuxMemToRegOut,ReadData1,ReadData2);
Equality_Comparator_x: Equality_Comparator  port map(ReadData1,ReadData2,Comparator_Output);


		-- control-unite ---
control_unit_x: Control_Unit port map(ins_out(31 downto 26),Regdst,Jump ,Branch,Memread,Memtoreg,Alu_op,Memwrite,Alusrc,Regwrite);
Mux_Stall_Or_Continue_Input<= Regdst & Jump & Branch & Memread & Memtoreg & Alu_op & Memwrite & Alusrc & Regwrite;
Mux_Stall_Or_Continue_x: Mux_Stall_Or_Continue port map(Mux_Stall_Or_Continue_Input, id_ex_mux_sel,id_ex_mux_output); -- this determine the final output of control that will be zero if stall

		-- this for inst Jump --
Jump_Shift_Left_x:Jump_Shift port map(ins_out(25 downto 0), JumpShiftLeftOut);
Jump_Address <= pc_out(31 downto 28) &JumpShiftLeftOut;


		-- this for inst beq --
sign_Extend_16_x: SIGN_EXTEND port map(ins_out(15 downto 0),SignExtendOut);
branch_Shift_x: SHIFT port map(SignExtendOut,BranchShiftOut);
Branch_adder_x:Adder port map(pc_out,BranchShiftOut,BranchAdderOut);

		-- Hazard-detection --
Hazard_detection_x: Hazard_detection port map (memread_ID_EX,rt_ID_EX,ins_out(25 downto 21),ins_out(20 downto 16),pcwrite,IF_ID_Write_stall, id_ex_mux_sel);

		-- state-register --
ID_EX_input <= id_ex_mux_output & ReadData1 & ReadData2 & SignExtendOut & ins_out(25 downto 21)  & ins_out(20 downto 16)  & ins_out(15 downto 11);
ID_EX_StateRegister_x:  ID_EX_StateRegister port map(CLK,ID_EX_input,ID_EX_Output);

--120 --> 111  control
--	120 --> regdst
--	119 --> jump
--	118 --> branch
--	117 --> memread
--	116 --> memtoreg
--	115 - 114 --> aluop
--	113 --> memwrite
--	112 --> alusrc
--	111 --> regwrite 
--110 --> 79 operand1
--78 ---> 47 operand2
--46 ---> 15 offset
--14 ---> 10 rs
--9 --> 5 rt
--4 --> 0   rd

end generate DECODE_STAGE_BLOCK_LABEL;

Excute_STAGE_BLOCK_LABEL: if TRUE generate

-- Excute-stage

	-- assign old values depend on Excute stage for Hazard detedction unite
memread_ID_EX <= ID_EX_Output(117);
rt_ID_EX <=ID_EX_Output(9 downto 5);

	-- Mux to determine the rd value from rt or rd
Mux_Regdst_x: Mux_5 port map(ID_EX_Output(9 downto 5),ID_EX_Output(4 downto 0),ID_EX_Output(120),Mux_Regdst_out);

	-- this mux  determine the first operand of ALU
Mux_Forwarding_rs: Mux_4_1 port map(ID_EX_Output(110 downto 79) ,MuxMemToRegOut, EX_MEM_Alu_output,(others => '0'),  Sel_MUX_RS ,RS_Mux_FWD_out); -- this don't done yet the output of ex_mem_stage_output

	-- those muxes determine the second operand of ALU
Mux_Forwarding_rt: Mux_4_1 port map(ID_EX_Output(78 downto 47) ,MuxMemToRegOut, EX_MEM_Alu_output,(others => '0'),  Sel_MUX_RT,RT_Mux_FWD_out); -- this don't done yet the output of ex_mem_stage_output
Mux_AluSrc_x: Mux port map(RT_Mux_FWD_out,ID_EX_Output(46 downto 15),ID_EX_Output(112),MuxAluSrcOut);

	-- Alu unit and its control
Alu_Control_x: ALU_Control_unit port map(ID_EX_Output(115 downto 114), ID_EX_Output(20 downto 15), AluControlOut);
Alu_x: ALU  port map(AluControlOut,RS_Mux_FWD_out,MuxAluSrcOut,AluResult,ZeroFlag_ALu);

	-- forwarding unit
Forwarding_unit_x: Forwarding_unit port map(WB_EX_MEM ,WB_MEM_WB, RT_OR_RD_EX_MEM,RT_OR_RD_MEM_WB,ID_EX_Output(14 downto 10),ID_EX_Output(9 downto 5),Sel_MUX_RS,Sel_MUX_RT);

	-- State register --

EX_MEM_Input<=ID_EX_Output(111)&ID_EX_Output(116) & ID_EX_Output(117) & ID_EX_Output(113) & AluResult & RT_Mux_FWD_out & Mux_Regdst_out;
EX_MEM_StateRegister_x:  EX_MEM_StateRegister port map(CLK ,EX_MEM_Input , EX_MEM_Output);

-- 72 --> regwrite
-- 71 --> memtoreg
-- 70 --> memread
-- 69 --> memwrite
-- 68-37 --> aluResult
-- 36-5 --> writedata for SW
-- 4-0 --> rt or rd value 


end generate Excute_STAGE_BLOCK_LABEL;

MEM_STAGE_BLOCK_LABEL: if TRUE generate

-- Mem-Stage

	-- assign signals for fowarding unit depend on EX_MEM_Stage
WB_EX_MEM <= EX_MEM_Output(72);
RT_OR_RD_EX_MEM <= EX_MEM_Output(4 downto 0);
EX_MEM_Alu_output<= EX_MEM_Output(68 downto 37);
	-- data memory
Data_Mem_x: data_mem port map(CLK,EX_MEM_Output(69),EX_MEM_Output(70),EX_MEM_Output(68 downto 37),EX_MEM_Output(36 downto 5),DataMemOut);

	--state register
MEM_WB_Input <= EX_MEM_Output(72 downto 71) & DataMemOut & EX_MEM_Output(68 downto 37) & EX_MEM_Output(4 downto 0);
MEM_WB_StateRegister_x: MEM_WB_StateRegister port map(CLK,MEM_WB_Input, MEM_WB_Output );
-- 70 --> regwrite
-- 69 --> memtoreg
-- 68-37 --> memoryOutput
-- 36-5 --> aluresult
-- 4-0 --> rt or rd value

end generate MEM_STAGE_BLOCK_LABEL;

WB_STAGE_BLOCK_LABEL: if TRUE generate
-- WB-stage
	-- assig old values for regfile the flag of regwrite
Regwrite_Mem_WB <= MEM_WB_Output(70);
Mux_Regdst_out_WB <= MEM_WB_Output(4 downto 0); 

	-- assig old values for fowarding unit
RT_OR_RD_MEM_WB <=  MEM_WB_Output(4 downto 0);
WB_MEM_WB <= MEM_WB_Output(70);

	--mux to determine with value will write in regfile from alu or from MEM
Mux_MemToReg_x: Mux port map(MEM_WB_Output(36 downto 5),MEM_WB_Output(68 downto 37) ,MEM_WB_Output(69),MuxMemToRegOut);

end generate WB_STAGE_BLOCK_LABEL;



end behavier;

