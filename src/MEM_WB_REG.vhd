library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity MEM_WB_REG is
    Port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           wb_in : in std_logic_vector(1 downto 0);
           rd_in : in std_logic_vector(31 downto 0);
           alures_in : in std_logic_vector(31 downto 0);
           write_reg_in : in std_logic_vector(4 downto 0);
           
           wb_out : out std_logic_vector(1 downto 0);
           rd_out : out std_logic_vector(31 downto 0);
           alures_out : out std_logic_vector(31 downto 0);
           write_reg_out : out std_logic_vector(4 downto 0)
           );
end MEM_WB_REG;

architecture Behavioral of MEM_WB_REG is
begin
process(clk)
begin
if rising_edge(clk) then
    if en = '1' then
        wb_out <= wb_in;
        rd_out <= rd_in;
        alures_out <= alures_in;
        write_reg_out <= write_reg_in;
    end if;
end if;
end process;
end Behavioral;
