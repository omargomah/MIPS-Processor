library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Forwarding_unit is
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
end Forwarding_unit;


architecture behavioral of Forwarding_unit is
signal Sel_MUX_RS_Check_Priority, Sel_MUX_RT_Check_Priority : std_logic_vector (1 downto 0):="00"; 
begin

 
process(WB_EX_MEM, WB_MEM_WB, RT_OR_RD_EX_MEM, RT_OR_RD_MEM_WB, RS_ID_EX, RT_ID_EX)
begin

 
    if (WB_EX_MEM = '1') and (RT_OR_RD_EX_MEM /= "00000") and (RT_OR_RD_EX_MEM = RS_ID_EX) then
        Sel_MUX_RS_Check_Priority <= "10"; 
    end if;

 
    if (WB_EX_MEM = '1') and (RT_OR_RD_EX_MEM /= "00000") and (RT_OR_RD_EX_MEM = RT_ID_EX) then
         Sel_MUX_RT_Check_Priority <= "10";  
    end if;


 
    if (Sel_MUX_RS_Check_Priority = "00") then
        if (WB_MEM_WB = '1') and (RT_OR_RD_MEM_WB /= "00000") and (RT_OR_RD_MEM_WB = RS_ID_EX) then
            Sel_MUX_RS_Check_Priority <= "01";  
        end if;
    end if;

 
    if (Sel_MUX_RT_Check_Priority = "00") then
        if (WB_MEM_WB = '1') and (RT_OR_RD_MEM_WB /= "00000") and (RT_OR_RD_MEM_WB = RT_ID_EX) then
            Sel_MUX_RT_Check_Priority <= "01";  
        end if;
    end if;


end process;
Sel_MUX_RS <= Sel_MUX_RS_Check_Priority;
Sel_MUX_RT <=Sel_MUX_RT_Check_Priority;
end behavioral;
