library ieee;
use ieee.std_logic_1164.all;
entity Mux_Stall_Or_Continue is
    port (
       A: in  std_logic_vector(9 downto 0);
       Sel: in  std_logic;
       Y: out std_logic_vector(9 downto 0));
end  Mux_Stall_Or_Continue ;
architecture behavier of Mux_Stall_Or_Continue  is
begin
    Y<= (others => '0') when Sel = '1' else A;
end behavier;
