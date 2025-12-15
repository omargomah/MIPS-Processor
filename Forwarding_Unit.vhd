library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Forwarding_unit is
port (
    -- Control Signals from Pipeline Registers
    WB_EX_MEM         : in std_Logic;  -- Write Enable from EX/MEM Register
    WB_MEM_WB         : in std_Logic;  -- Write Enable from MEM/WB Register

    -- Destination Register Fields (Potential Writers)
    RT_OR_RD_EX_MEM   : in std_logic_vector (4 downto 0); 
    RT_OR_RD_MEM_WB   : in std_logic_vector (4 downto 0); 

    -- Source Register Fields from ID/EX Register (Hazard Targets)
    RS_ID_EX          : in std_logic_vector (4 downto 0);   -- rs field (Read Data 1)
    RT_ID_EX          : in std_logic_vector (4 downto 0);   -- rt field (Read Data 2)

    -- Mux Select Outputs
    Sel_MUX_RS        : out std_logic_vector (1 downto 0);   -- Selector for RS Mux
    Sel_MUX_RT        : out std_logic_vector (1 downto 0)    -- Selector for RT Mux
);
end Forwarding_unit;


architecture behavioral of Forwarding_unit is
signal Sel_MUX_RS_Check_Priority : std_logic_vector (1 downto 0);
signal Sel_MUX_RT_Check_Priority : std_logic_vector (1 downto 0); 
begin

-- Combinational Process for Forwarding Logic
process(WB_EX_MEM, WB_MEM_WB, RT_OR_RD_EX_MEM, RT_OR_RD_MEM_WB, RS_ID_EX, RT_ID_EX)
begin

    -- 1. Default to NO FORWARDING ("00") at the start of the combinational process
    Sel_MUX_RS_Check_Priority <= "00";
    Sel_MUX_RT_Check_Priority <= "00";

    -- ==========================================================
    -- LOGIC FOR RS (Read Data 1) - Highest Priority Check First
    -- ==========================================================
    
    -- PRIORITY 1: EX/MEM Hazard (Result available at ALU output, Select "10")
    if (WB_EX_MEM = '1') and (RT_OR_RD_EX_MEM /= "00000") and (RT_OR_RD_EX_MEM = RS_ID_EX) then
        Sel_MUX_RS_Check_Priority <= "10";
    
    -- PRIORITY 2: MEM/WB Hazard (Result available at MEM/WB output, Select "01")
    -- Only check this if the EX/MEM hazard above is NOT present.
    elsif (WB_MEM_WB = '1') and (RT_OR_RD_MEM_WB /= "00000") and (RT_OR_RD_MEM_WB = RS_ID_EX) then
        Sel_MUX_RS_Check_Priority <= "01";
        
    end if;


    -- ==========================================================
    -- LOGIC FOR RT (Read Data 2) - Highest Priority Check First
    -- ==========================================================
    
    -- PRIORITY 1: EX/MEM Hazard (Result available at ALU output, Select "10")
    if (WB_EX_MEM = '1') and (RT_OR_RD_EX_MEM /= "00000") and (RT_OR_RD_EX_MEM = RT_ID_EX) then
        Sel_MUX_RT_Check_Priority <= "10";
    
    -- PRIORITY 2: MEM/WB Hazard (Result available at MEM/WB output, Select "01")
    -- Only check this if the EX/MEM hazard above is NOT present.
    elsif (WB_MEM_WB = '1') and (RT_OR_RD_MEM_WB /= "00000") and (RT_OR_RD_MEM_WB = RT_ID_EX) then
        Sel_MUX_RT_Check_Priority <= "01";
        
    end if;

end process;

-- Assign internal signals to the output ports
Sel_MUX_RS <= Sel_MUX_RS_Check_Priority;
Sel_MUX_RT <= Sel_MUX_RT_Check_Priority;

end behavioral;
