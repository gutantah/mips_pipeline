library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.all;

entity EX_MEM_REG is
    Port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           
           wb_in : in std_logic_vector(1 downto 0);
           m_in : in std_logic_vector(2 downto 0);
           branch_address_in : in std_logic_vector(31 downto 0);
           alures_in : in std_logic_vector(31 downto 0);
           rd2_in : in std_logic_vector(31 downto 0);
           write_reg_in : in std_logic_vector(4 downto 0);
           zero_in : in std_logic;
           
           wb_out : out std_logic_vector(1 downto 0);
           m_out : out std_logic_vector(2 downto 0);
           branch_address_out : out std_logic_vector(31 downto 0);
           alures_out : out std_logic_vector(31 downto 0);
           rd2_out : out std_logic_vector(31 downto 0);
           write_reg_out : out std_logic_vector(4 downto 0);
           zero_out : out std_logic
         );
end EX_MEM_REG;

architecture Behavioral of EX_MEM_REG is
begin
process(clk)
begin
    if rising_edge(clk) then 
        if en = '1' then
            wb_out <= wb_in;
            m_out <= m_in;
            branch_address_out <= branch_address_in;
            alures_out <= alures_in;
            rd2_out <= rd2_in;
            write_reg_out <= write_reg_in;
            zero_out <= zero_in;
        end if;
    end if;
end process;
end Behavioral;
