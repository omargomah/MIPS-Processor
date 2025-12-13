library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;


entity Hazard_detection is
    port(

        memread_ID_EX : in std_logic;       
        
        rt_ID_EX      : in std_logic_vector(4 downto 0); 
        rs_IF_ID      : in std_logic_vector(4 downto 0);  
        rt_IF_ID      : in std_logic_vector(4 downto 0); 
        
         
        pcwrite       : out std_logic;     
        if_id_write   : out std_logic;      
        id_ex_mux_sel : out std_logic       
    );
end entity Hazard_detection;


architecture Behavioral of Hazard_detection is


    signal hazard_detected : std_logic;

begin
    

    hazard_detected <= '1' when (memread_ID_EX = '1') and((rs_IF_ID = rt_ID_EX) or (rt_IF_ID = rt_ID_EX))
                       else '0';

    
    pcwrite <= not hazard_detected;     
    if_id_write <= not hazard_detected;  
    

    id_ex_mux_sel <= hazard_detected;    
                                       

end architecture Behavioral;