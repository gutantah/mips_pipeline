library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.all;


entity ID_EX_REG is
    Port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           
           wb_in : in std_logic_vector(1 downto 0);
           m_in : in std_logic_vector(2 downto 0);
           ex_in : in std_logic_vector(4 downto 0);
           addr_in : in std_logic_vector(31 downto 0);
           rd1_in : in std_logic_vector(31 downto 0);
           rd2_in : in std_logic_vector(31 downto 0);
           sa_in : in std_logic_vector(4 downto 0);
           extimm_in : in std_logic_vector(31 downto 0);
           func_in : in std_logic_vector(5 downto 0);
           rt_in : in std_logic_vector(4 downto 0);
           rd_in : in std_logic_vector(4 downto 0);
           
           wb_out : out std_logic_vector(1 downto 0);
           m_out : out std_logic_vector(2 downto 0);
           ex_out : out std_logic_vector(4 downto 0);
           addr_out : out std_logic_vector(31 downto 0);
           rd1_out : out std_logic_vector(31 downto 0);
           rd2_out : out std_logic_vector(31 downto 0);
           sa_out : out std_logic_vector(4 downto 0);
           extimm_out : out std_logic_vector(31 downto 0);
           func_out : out std_logic_vector(5 downto 0);
           rt_out : out std_logic_vector(4 downto 0);
           rd_out : out std_logic_vector(4 downto 0)
           );
end ID_EX_REG;

architecture Behavioral of ID_EX_REG is
begin
process(clk)
begin
if rising_edge(clk) then
    if en = '1' then
        wb_out <= wb_in;
        m_out <= m_in;
        ex_out <= ex_in;
        addr_out <= addr_in;
        rd1_out <= rd1_in;
        rd2_out <= rd2_in;
        sa_out <= sa_in;
        extimm_out <= extimm_in;
        func_out <= func_in;
        rt_out <= rt_in;
        rd_out <= rd_in;
    end if;
end if;
end process;
end Behavioral;
