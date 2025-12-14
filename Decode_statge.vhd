library ieee;
use ieee.std_logic_1164.all;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
entity Mips_single_cycle is
port (
ins_out: in STD_LOGIC_VECTOR (31 downto 0);
next_PC: in STD_LOGIC_VECTOR (31 downto 0);
Mux_Regdst_out: in STD_LOGIC_VECTOR (31 downto 0);
CLK:
Regwrite: in STD_LOGIC_VECTOR (31 downto 0)
);
end  Mips_single_cycle;
architecture behavier of Mips_single_cycle  is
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
Component Adder is
    port (  
        A: in  std_logic_vector(31 downto 0);
        B: in  std_logic_vector(31 downto 0);
       Sum: out std_logic_vector(31 downto 0));
end Component;
Component  Equality_Comparator is
    Port (
        A : in  std_logic_vector(31 downto 0);
        B : in  std_logic_vector(31 downto 0);
        EqualFlag : out std_logic          
    );
end Component ;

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
Component Mux_Stall_Or_Continue is
    port (
       A: in  std_logic_vector(9 downto 0);
       B: in  std_logic_vector(9 downto 0):= (others => '0');
       Sel: in  std_logic;
       Y: out std_logic_vector(9 downto 0));
end  Component ;
--signal Jump_Address,pc_out,ReadData1,ReadData2,SignExtendOut,MuxAluSrcOut,AluResult,DataMemOut,MuxMemToRegOut,NextInsAdderOut,BranchShiftOut,BranchAdderOut,MuxBranchOut,MuxJumpOut: std_logic_vector(31 downto 0);
--signal ins_out: std_logic_vector(31 downto 0);
--signal Branch_flag,ZeroFlag,Regdst,Jump ,Branch,Memread,Memtoreg,Memwrite,Alusrc,Regwrite:std_logic;
--signal Alu_op:std_logic_vector (1 downto 0) ;
--signal Mux_Regdst_out :std_logic_vector (4 downto 0) ;
--signal AluControlOut :std_logic_vector (3 downto 0) ;
--signal JumpShiftLeftOut: std_logic_vector (27 downto 0);
begin
reg_file_x: reg_file port map(CLK,Regwrite,ins_out(25 downto 21),ins_out(20 downto 16),Mux_Regdst_out,MuxMemToRegOut,ReadData1,ReadData2);
control_unit_x: Control_Unit port map(ins_out(31 downto 26),Regdst,Jump ,Branch,Memread,Memtoreg,Alu_op,Memwrite,Alusrc,Regwrite);
sign_Extend_16_x: SIGN_EXTEND port map(ins_out(15 downto 0),SignExtendOut);
branch_Shift_x: SHIFT port map(SignExtendOut,BranchShiftOut);
Branch_adder_x:Adder port map(pc_out,BranchShiftOut,BranchAdderOut);
Mux_Branch_x: Mux port map(NextInsAdderOut,BranchAdderOut,Branch_flag,MuxBranchOut);
Jump_Address <= NextInsAdderOut(31 downto 28) &JumpShiftLeftOut;
Mux_Jump_x: Mux port map(MuxBranchOut,Jump_Address,Jump,MuxJumpOut);

end behavier;

