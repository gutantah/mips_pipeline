library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.all;
use IEEE.numeric_std.all;

entity instruction_execute is
    Port ( rd1 : in STD_LOGIC_VECTOR (31 downto 0);
           rd2 : in STD_LOGIC_VECTOR (31 downto 0);
           ext_imm : in STD_LOGIC_VECTOR (31 downto 0);
           sa : in STD_LOGIC_VECTOR (4 downto 0);
           func : in STD_LOGIC_VECTOR (5 downto 0);
           ALUop : in STD_LOGIC_VECTOR (2 downto 0);
           ALUsrc : in STD_LOGIC;
           pc_plus_4 : in STD_LOGIC_VECTOR (31 downto 0);
           rt : in STD_LOGIC_VECTOR (4 downto 0);
           rd : in STD_LOGIC_VECTOR (4 downto 0);
           regdst : in STD_LOGIC;
           zero : out STD_LOGIC;
           ALUres : out STD_LOGIC_VECTOR (31 downto 0);
           Branch_address : out STD_LOGIC_VECTOR (31 downto 0);
           rwa : out STD_LOGIC_VECTOR (4 downto 0));
end instruction_execute;

architecture Behavioral of instruction_execute is
signal aluctrl_signal : std_logic_vector(2 downto 0);
signal alu_res_signal: std_logic_vector(31 downto 0);
signal A : std_logic_vector(31 downto 0);
signal B : std_logic_vector(31 downto 0);
begin
A<=rd1;
B<=rd2 when alusrc='0' else ext_imm;
process(aluop, func)
begin
case aluop is
    when "000" =>
        case func is
            when "100000" => aluctrl_signal <= "000"; --add
            when "100010" => aluctrl_signal <= "001"; --sub
            when "100101" => aluctrl_signal <= "010"; --or
            when "100100" => aluctrl_signal <= "011"; --and
            when "100110" => aluctrl_signal <= "111"; --xor
            
            when "000000" => aluctrl_signal <= "100"; --sll
            when "000010" => aluctrl_signal <= "101"; --srl
            when "101010" => aluctrl_signal <= "110"; --slt
            when others => aluctrl_signal <= (others => 'X');
        end case;
    when "001" => aluctrl_signal <= "000"; --cod + si add
    when "011" => aluctrl_signal <= "001"; --cod - si sub
    when "100" => aluctrl_signal <= "011"; --cod & si and
    when others => aluctrl_signal <= (others => 'X');
end case;
end process;
process(aluctrl_signal, sa, A, B)
begin
case aluctrl_signal is
    when "000" => alu_res_signal <= A + B;
    when "001" => alu_res_signal <= A - B;
    when "010" => alu_res_signal <= A or B;
    when "011" => alu_res_signal <= A and B;
    when "100" => alu_res_signal <= to_stdlogicvector(to_bitvector(B) sll conv_integer(sa));
    when "101" => alu_res_signal <= to_stdlogicvector(to_bitvector(B) srl conv_integer(sa));
    when "110" => if signed(A)<signed(B) then 
                     alu_res_signal <= x"00000001";
                  else
                     alu_res_signal <= x"00000000"; end if;
    when "111" => alu_res_signal <= A xor B;
    when others => alu_res_signal <=(others=> 'X');
end case;
end process;
process(alu_res_signal)
begin
    if alu_res_signal = x"00000000" then
        zero <= '1';
    else
        zero <= '0';
    end if;
end process;
branch_address <= pc_plus_4+(ext_imm(29 downto 0) & "00");
alures <= alu_res_signal;

rwa <= rt when regdst='0' else rd;

end Behavioral;
