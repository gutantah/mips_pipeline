library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity IF_ID_REG is
    Port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           instr_in : in std_logic_vector(31 downto 0);
           addr_in : in std_logic_vector(31 downto 0);
           
           instr_out : out std_logic_vector(31 downto 0);
           addr_out : out std_logic_vector(31 downto 0)
           );
end IF_ID_REG;

architecture Behavioral of IF_ID_REG is
begin
process(clk)
begin
if rising_edge(clk) then
    if en = '1' then
        instr_out <= instr_in;
        addr_out <= addr_in;
    end if;
end if;
end process;
end Behavioral;
