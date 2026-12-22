library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.all;


entity test_env is
  Port ( clk : in std_logic;
         btn : in std_logic_vector(4 downto 0);
         sw : in std_logic_vector(15 downto 0);
         led : out std_logic_vector(15 downto 0);
         an : out std_logic_vector(7 downto 0);
         cat : out std_logic_vector(6 downto 0)
         );
end test_env;

architecture Behavioral of test_env is
signal en : std_logic;

signal instr_if : std_logic_vector(31 downto 0);
signal instr_id : std_logic_vector(31 downto 0);
signal addr_if : std_logic_vector(31 downto 0);
signal addr_id : std_logic_vector(31 downto 0);

signal addr_ex : std_logic_vector(31 downto 0);

signal extop : std_logic;
signal jump : std_logic;
signal pcsrc : std_logic;
signal jumpaddress : std_logic_vector(31 downto 0);

signal wb_id : std_logic_vector(1 downto 0);
signal wb_ex : std_logic_vector(1 downto 0);
signal wb_mem : std_logic_vector(1 downto 0);
signal wb_wb : std_logic_vector(1 downto 0);

signal m_id : std_logic_vector(2 downto 0);
signal m_ex : std_logic_vector(2 downto 0);
signal m_mem : std_logic_vector(2 downto 0);

signal ex_id : std_logic_vector(4 downto 0);
signal ex_ex : std_logic_vector(4 downto 0);

signal rd1_id : std_logic_vector(31 downto 0);
signal rd1_ex : std_logic_vector(31 downto 0);

signal rd2_id : std_logic_vector(31 downto 0);
signal rd2_ex : std_logic_vector(31 downto 0);
signal rd2_mem : std_logic_vector(31 downto 0);

signal ext_imm_id : std_logic_vector(31 downto 0);
signal ext_imm_ex : std_logic_vector(31 downto 0);

signal func_id : std_logic_vector(5 downto 0);
signal func_ex : std_logic_vector(5 downto 0);

signal sa_id : std_logic_vector(4 downto 0);
signal sa_ex : std_logic_vector(4 downto 0);
signal rt_id : std_logic_vector(4 downto 0);
signal rt_ex : std_logic_vector(4 downto 0);
signal rd_id : std_logic_vector(4 downto 0);
signal rd_ex : std_logic_vector(4 downto 0);

signal branch_address_ex : std_logic_vector(31 downto 0);
signal branch_address_mem : std_logic_vector(31 downto 0);

signal alures_ex : std_logic_vector(31 downto 0);
signal alures_mem : std_logic_vector(31 downto 0);
signal aluresout_mem : std_logic_vector(31 downto 0);
signal alures_wb : std_logic_vector(31 downto 0);

signal write_reg_ex : std_logic_vector(4 downto 0);
signal write_reg_mem : std_logic_vector(4 downto 0);
signal write_reg_wb : std_logic_vector(4 downto 0);

signal wd_wb : std_logic_vector(31 downto 0);

signal zero_ex : std_logic;
signal zero_mem : std_logic;

signal read_data_mem : std_logic_vector(31 downto 0);
signal read_data_wb : std_logic_vector(31 downto 0);

signal sel : std_logic_vector(2 downto 0);
signal mux : std_logic_vector(31 downto 0);
--mpg
component mpg is 
    Port ( enable : out std_logic;
           btn : in std_logic;
           clk : in std_logic
           );
end component;
--ssd
component ssd is
    Port ( clk : in std_logic;
           digits : in std_logic_vector(31 downto 0);
           an : out std_logic_vector(7 downto 0);
           cat : out std_logic_vector(6 downto 0)
           );
end component;
--IF
component instruction_fetch is
    Port ( jump : in std_logic;
           jumpAddress : in std_logic_vector(31 downto 0);
           pcSrc : in std_logic;
           branchAddress : in std_logic_vector(31 downto 0);
           en : in std_logic;
           rst : in std_logic;
           clk : in std_logic;
           pcPlus4 : out std_logic_vector(31 downto 0);
           instruction: out std_logic_vector(31 downto 0)
           );
end component;
--IF_ID_REG
component IF_ID_REG is
    Port ( clk : in std_logic;
           en : in std_logic;
           instr_in : in std_logic_vector(31 downto 0);
           addr_in : in std_logic_vector(31 downto 0);
           instr_out : out std_logic_vector(31 downto 0);
           addr_out : out std_logic_vector(31 downto 0)
           );
end component;
--ID
component instruction_decode is
    Port ( clk : in std_logic;
           en : in std_logic;
           instr : in std_logic_vector(31 downto 0);
           wa : in std_logic_vector(4 downto 0);
           regwrite : in std_logic;
           extop : in std_logic;
           wd : in std_logic_vector(31 downto 0);
           rd1 : out std_logic_vector(31 downto 0);
           rd2 : out std_logic_vector(31 downto 0);
           ext_imm : out std_logic_vector(31 downto 0);
           func : out std_logic_vector(5 downto 0);
           sa : out std_logic_vector(4 downto 0);
           rt : out std_logic_vector(4 downto 0);
           rd : out std_logic_vector(4 downto 0)
           );
end component;
--UC
component control_unit is
    Port ( instr : in std_logic_vector(5 downto 0);
           branch : out std_logic;
           bne: out std_logic;
           regdst: out std_logic;
           extop: out std_logic;
           alusrc: out std_logic;
           jump: out std_logic;
           aluop: out std_logic_vector(2 downto 0);
           memwrite: out std_logic;
           memtoreg: out std_logic;
           regwrite: out std_logic
           );
end component;
--ID_EX_REG
component ID_EX_REG is
    Port ( clk : in std_logic;
           en : in std_logic;
           wb_in : in std_logic_vector(1 downto 0);
           wb_out : out std_logic_vector(1 downto 0);
           m_in : in std_logic_vector(2 downto 0);
           m_out : out std_logic_vector(2 downto 0);
           ex_in : in std_logic_vector(4 downto 0);
           ex_out : out std_logic_vector(4 downto 0);
           addr_in : in std_logic_vector(31 downto 0);
           addr_out : out std_logic_vector(31 downto 0);
           rd1_in : in std_logic_vector(31 downto 0);
           rd1_out : out std_logic_vector(31 downto 0);
           rd2_in : in std_logic_vector(31 downto 0);
           rd2_out : out std_logic_vector(31 downto 0);
           sa_in : in std_logic_vector(4 downto 0);
           sa_out : out std_logic_vector(4 downto 0);
           extimm_in : in std_logic_vector(31 downto 0);
           extimm_out : out std_logic_vector(31 downto 0);
           func_in : in std_logic_vector(5 downto 0);
           func_out : out std_logic_vector(5 downto 0);
           rt_in : in std_logic_vector(4 downto 0);
           rt_out : out std_logic_vector(4 downto 0);
           rd_in : in std_logic_vector(4 downto 0);
           rd_out : out std_logic_vector(4 downto 0)
           );
end component;
--ex
component instruction_execute is
    Port ( rd1 : in std_logic_vector(31 downto 0);
           rd2 : in std_logic_vector(31 downto 0);
           ext_imm : in std_logic_vector(31 downto 0);
           sa : in std_logic_vector(4 downto 0);
           func : in std_logic_vector(5 downto 0);
           aluop : in std_logic_vector(2 downto 0);
           alusrc : in std_logic;
           pc_plus_4 : in std_logic_vector(31 downto 0);
           rt : in std_logic_vector(4 downto 0);
           rd : in std_logic_vector(4 downto 0);
           regdst : in std_logic;
           zero : out std_logic;
           alures : out std_logic_vector(31 downto 0);
           branch_address : out std_logic_vector(31 downto 0);
           rwa : out std_logic_vector(4 downto 0)
           );
end component;
--EX_MEM_REG
component EX_MEM_REG is
    Port ( clk : in std_logic;
           en : in std_logic;
           wb_in : in std_logic_vector(1 downto 0);
           wb_out : out std_logic_vector(1 downto 0);
           m_in : in std_logic_vector(2 downto 0);
           m_out : out std_logic_vector(2 downto 0);
           branch_address_in : in std_logic_vector(31 downto 0);
           branch_address_out : out std_logic_vector(31 downto 0);
           alures_in : in std_logic_vector(31 downto 0);
           alures_out : out std_logic_vector(31 downto 0);
           rd2_in : in std_logic_vector(31 downto 0);
           rd2_out : out std_logic_vector(31 downto 0);
           write_reg_in : in std_logic_vector(4 downto 0);
           write_reg_out : out std_logic_vector(4 downto 0);
           zero_in : in std_logic;
           zero_out : out std_logic
           );
end component;
--mem
component mem is
    Port ( clk : in std_logic;
           en : in std_logic;
           memwrite : in std_logic;
           aluresin : in std_logic_vector(31 downto 0);
           writedata : in std_logic_vector(31 downto 0);
           read_data : out std_logic_vector(31 downto 0);
           aluresout : out std_logic_vector(31 downto 0)
           );
end component;
--MEM_WB_REG
component MEM_WB_REG is
    Port ( clk : in std_logic;
           en : in std_logic;
           wb_in : in std_logic_vector(1 downto 0);
           wb_out : out std_logic_vector(1 downto 0);
           rd_in : in std_logic_vector(31 downto 0);
           rd_out : out std_logic_vector(31 downto 0);
           alures_in : in std_logic_vector(31 downto 0);
           alures_out : out std_logic_vector(31 downto 0);
           write_reg_in : in std_logic_vector(4 downto 0);
           write_reg_out : out std_logic_vector(4 downto 0)
           );
end component;
begin
mpg_label: mpg Port map (
    enable => en,
    btn => btn(0),
    clk => clk
    );
ssd_label: ssd Port map (
    clk => clk,
    digits => mux,
    cat => cat,
    an => an
    );
sel <= sw(7 downto 5);
process(sel, instr_if, addr_if, rd1_ex, rd2_ex, ext_imm_ex, alures_ex, read_data_mem, wd_wb)
begin
case sel is
    when "000" => mux <= instr_if;
    when "001" => mux <= addr_if;
    when "010" => mux <= rd1_ex;
    when "011" => mux <= rd2_ex;
    when "100" => mux <= ext_imm_ex;
    when "101" => mux <= alures_ex;
    when "110" => mux <= read_data_mem;
    when "111" => mux <= wd_wb;
    when others => mux <= (others => '0');
end case;
end process;
led(15 downto 12) <= (others => '0');
led(11 downto 9) <= ex_id(4 downto 2); --aluop
led(8) <= ex_id(0); --regdst
led(7) <= extop; -- extop
led(6) <= ex_id(1);  --alusrc
led(5) <= m_id(1); --bne
led(4) <= m_id(0); --branch
led(3) <= jump;
led(2) <= m_id(2); --memwrite
led(1) <= wb_id(0); --memtoreg
led(0) <= wb_id(1); --regwrite
if_label: instruction_fetch Port map (
    clk => clk,
    en => en,
    rst => btn(1),
    jump => jump,
    jumpAddress => jumpaddress, 
    branchAddress => branch_address_mem,
    pcsrc => pcsrc,
    pcplus4 => addr_if,
    instruction => instr_if
    );
    pcsrc <= (m_mem(0) and zero_mem) or (m_mem(1) and not zero_mem);
    jumpaddress <= addr_id(31 downto 28) & instr_id(25 downto 0) & "00";
if_id_reg_label: IF_ID_REG Port map (
    clk => clk,
    en => en,
    instr_in => instr_if,
    addr_in => addr_if,
    instr_out => instr_id,
    addr_out => addr_id
    );
id_label: instruction_decode Port map (
    clk => clk,
    en => en,
    instr => instr_id,
    wa => write_reg_wb,
    regwrite => wb_wb(1),
    extop => extop,
    wd => wd_wb,
    rd1 => rd1_id,
    rd2 => rd2_id,
    ext_imm => ext_imm_id,
    func => func_id,
    sa => sa_id,
    rt => rt_id,
    rd => rd_id
    );
    wd_wb <= read_data_wb when wb_wb(0)='1' else alures_wb;
uc_label: control_unit Port map (
    instr => instr_id(31 downto 26),
    branch => m_id(0),
    bne => m_id(1),
    memwrite => m_id(2),
    regdst => ex_id(0),
    alusrc => ex_id(1),
    aluop => ex_id(4 downto 2),
    extop => extop,
    jump => jump,
    memtoreg => wb_id(0),
    regwrite => wb_id(1)
    );
id_ex_reg_label: ID_EX_REG Port map (
    clk => clk,
    en => en,
    wb_in => wb_id,
    wb_out => wb_ex,
    m_in => m_id,
    m_out => m_ex,
    ex_in => ex_id,
    ex_out => ex_ex,
    addr_in => addr_id,
    addr_out => addr_ex,
    rd1_in => rd1_id,
    rd1_out => rd1_ex,
    rd2_in => rd2_id,
    rd2_out => rd2_ex,
    sa_in => sa_id,
    sa_out => sa_ex,
    extimm_in => ext_imm_id,
    extimm_out => ext_imm_ex,
    func_in => func_id,
    func_out => func_ex,
    rt_in => rt_id,
    rt_out => rt_ex,
    rd_in => rd_id,
    rd_out => rd_ex
    );
ex_label: instruction_execute Port map (
    rd1 => rd1_ex,
    rd2 => rd2_ex,
    ext_imm => ext_imm_ex,
    sa => sa_ex,
    func => func_ex,
    aluop => ex_ex(4 downto 2),
    alusrc => ex_ex(1),
    regdst => ex_ex(0),
    rt => rt_ex,
    rd => rd_ex,
    pc_plus_4 => addr_ex,
    zero => zero_ex,
    alures => alures_ex,
    branch_address => branch_address_ex,
    rwa => write_reg_ex
    );
ex_mem_reg_label: EX_MEM_REG Port map (
    clk => clk,
    en => en,
    wb_in => wb_ex,
    wb_out => wb_mem,
    m_in => m_ex,
    m_out => m_mem,
    branch_address_in => branch_address_ex,
    branch_address_out => branch_address_mem,
    alures_in => alures_ex,
    alures_out => alures_mem,
    rd2_in => rd2_ex,
    rd2_out => rd2_mem,
    write_reg_in => write_reg_ex,
    write_reg_out => write_reg_mem,
    zero_in => zero_ex,
    zero_out => zero_mem
    );
mem_label: mem Port map (
    clk => clk,
    en => en,
    memwrite => m_mem(2),
    aluresin => alures_mem,
    writedata => rd2_mem,
    read_data => read_data_mem,
    aluresout => aluresout_mem
    );
mem_wb_reg_label: MEM_WB_REG Port map (
    clk => clk,
    en => en,
    wb_in => wb_mem,
    wb_out => wb_wb,
    rd_in => read_data_mem,
    rd_out => read_data_wb,
    alures_in => aluresout_mem,
    alures_out => alures_wb,
    write_reg_in => write_reg_mem,
    write_reg_out => write_reg_wb
    );
end Behavioral;
