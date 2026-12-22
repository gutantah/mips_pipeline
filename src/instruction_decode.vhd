library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.all;

entity instruction_decode is
    Port ( instr : in STD_LOGIC_VECTOR (31 downto 0);
           wa : in STD_LOGIC_VECTOR (4 downto 0);
           regwrite : in STD_LOGIC;
           clk : in STD_LOGIC;
           en : in STD_LOGIC;
           extop : in STD_LOGIC;
           wd : in STD_LOGIC_VECTOR (31 downto 0);
           rd1 : out STD_LOGIC_VECTOR (31 downto 0);
           rd2 : out STD_LOGIC_VECTOR (31 downto 0);
           ext_imm : out STD_LOGIC_VECTOR (31 downto 0);
           func : out STD_LOGIC_VECTOR (5 downto 0);
           sa : out STD_LOGIC_VECTOR (4 downto 0);
           rt : out STD_LOGIC_VECTOR (4 downto 0);
           rd : out STD_LOGIC_VECTOR (4 downto 0));
end instruction_decode;

architecture Behavioral of instruction_decode is
type rf_type is array (0 to 31) of std_logic_vector(31 downto 0);
signal mem : rf_type:=(others => x"00000000");

signal rs_signal : std_logic_vector(4 downto 0);
signal rt_signal : std_logic_vector(4 downto 0);
signal rd_signal : std_logic_vector(4 downto 0);

begin
rs_signal<=instr(25 downto 21);
rt_signal<=instr(20 downto 16);
rd_signal<=instr(15 downto 11);

rd<=rd_signal;
rt<=rt_signal;
func<=instr(5 downto 0);
sa<=instr(10 downto 6);

ext_imm (15 downto 0) <= instr(15 downto 0);
ext_imm (31 downto 16) <= (others => instr(15)) when extop = '1' else (others => '0');

--rf
process(clk)
begin
    if falling_edge(clk) then 
        if en = '1' and regwrite='1' and wa /= "00000" then
            mem(conv_integer (wa))<=wd;
        end if;
    end if;
end process;
rd1<=mem(conv_integer(rs_signal));
rd2<=mem(conv_integer(rt_signal));
end Behavioral;
