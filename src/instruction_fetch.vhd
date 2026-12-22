library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.ALL;

entity instruction_fetch is
  Port (jump: in std_logic;
        jumpAddress: in std_logic_vector(31 downto 0);
        pcSrc: in std_logic; 
        branchAddress: in std_logic_vector(31 downto 0);
        en: in std_logic;
        rst: in std_logic;
        clk: in std_logic;
        pcPlus4: out std_logic_vector(31 downto 0);
        instruction: out std_logic_vector(31 downto 0) );
end instruction_fetch;

architecture Behavioral of instruction_fetch is

type mem_rom is array(0 to 127) of std_logic_vector(31 downto 0);
signal rom_signal : mem_rom := (
    0  => B"100011_00000_00001_0000000000000000",         -- x"8C010000" | PC:0   | lw $1, 0($0)                      | incarca valoarea min din ram 
    1  => B"100011_00000_00010_0000000000000100",         -- x"8C020004" | PC:4   | lw $2, 4($0)                      | incarca valoarea max din ram
    2  => B"100011_00000_00011_0000000000001000",         -- x"8C030008" | PC:8   | lw $3, 8($0)                      | incarca numarul de elemente din ram
    3  => B"000000_00000_00000_00101_00000_100000",       -- x"00002820" | PC:12  | add $5, $0, $0                    | init contorul (i=0)
    4  => B"001000_00000_00100_0000000000010100",         -- x"20040014" | PC:16  | addi $4, $0, 20                   | init adresa de start a vectorului
    5  => B"000000_00000_00000_00110_00000_100000",       -- x"00003020" | PC:20  | add $6, $0, $0                    | init suma numere pare
    6  => B"000000_00000_00000_00111_00000_100000",       -- x"00003820" | PC:24  | add $7, $0, $0                    | init suma numere impare
    7  => B"000100_00101_00011_0000000000100011",         -- x"10A30023" | PC:28  | loop: beq $5, $3, final           | daca i=N iesire din loop
    8  => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:32  | NOOP
    9  => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:36  | NOOP
    10 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:40  | NOOP
    11 => B"100011_00100_01000_0000000000000000",         -- x"8C880000" | PC:44  | lw $8, 0($4)                      | incarca elementul v[i] din ram
    12 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:48  | NOOP
    13 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:52  | NOOP
    14 => B"000000_01000_00001_01110_00000_101010",       -- x"0101702A" | PC:56  | slt $14, $8, $1                   | $14=1 daca v[i] < min altfel 0
    15 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:60  | NOOP
    16 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:64  | NOOP
    17 => B"000101_01110_00000_0000000000010101",         -- x"15C00015" | PC:68  | bne $14, $0, skip                 | daca v[i] < min jump la urmatorul element
    18 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:72  | NOOP
    19 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:76  | NOOP
    20 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:80  | NOOP
    21 => B"000000_00010_01000_01110_00000_101010",       -- x"0048702A" | PC:84  | slt $14, $2, $8                   | $14=1 daca v[i] > max altfel 0
    22 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:88  | NOOP
    23 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:92  | NOOP
    24 => B"000101_01110_00000_0000000000001110",         -- x"15C0000E" | PC:96  | bne $14, $0, skip                 | daca v[i] > max jump la urmatorul element
    25 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:100 | NOOP
    26 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:104 | NOOP
    27 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:108 | NOOP
    28 => B"001100_01000_01001_0000000000000001",         -- x"31090001" | PC:112 | andi $9, $8, 1                    | verifica ultimul bit daca numarul este par sau impar
    29 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:116 | NOOP
    30 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:120 | NOOP
    31 => B"000100_01001_00000_0000000000000110",         -- x"11200006" | PC:124 | beq $9, $0, par                   | daca e par sari la eticheta par
    32 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:128 | NOOP
    33 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:132 | NOOP
    34 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:136 | NOOP
    35 => B"000000_00111_01000_00111_00000_100000",       -- x"00E83820" | PC:140 | add $7, $7, $8                    | adauga v[i] la suma impara
    36 => B"000010_00000000000000000000100111",           -- x"08000027" | PC:144 | j skip                            | sare la eticheta skip
    37 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:148 | NOOP
    38 => B"000000_00110_01000_00110_00000_100000",       -- x"00C83020" | PC:152 | par: add $6, $6, $8               | adauga v[i] la suma para
    39 => B"001000_00100_00100_0000000000000100",         -- x"20840004" | PC:156 | skip: addi $4, $4, 4              | inc adresa vectorului
    40 => B"001000_00101_00101_0000000000000001",         -- x"20A50001" | PC:160 | addi $5, $5, 1                    | inc contor (i++)
    41 => B"000010_00000000000000000000000111",           -- x"08000007" | PC:164 | j loop                            | sare la inceputul loop
    42 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:168 | NOOP
    43 => B"000000_00110_00111_00101_00000_101010",       -- x"00C7282A" | PC:172 | final: slt $5, $6, $7             | $5 = 1 daca suma para < suma impara, altfel 0
    44 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:176 | NOOP
    45 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:180 | NOOP
    46 => B"000100_00101_00000_0000000000000110",         -- x"10A00006" | PC:184 | beq $5, $0, max_par               | daca suma para >= suma impara sari la max par
    47 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:188 | NOOP
    48 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:192 | NOOP
    49 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:196 | NOOP
    50 => B"101011_00000_00111_0000000000001100",         -- x"AC07000C" | PC:200 | sw $7, 12($0)                     | salveaza suma impara ca suma maxima la adresa 12
    51 => B"000010_00000000000000000000110110",           -- x"08000036" | PC:204 | j bit_swap                        | sari la bit_swap
    52 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:208 | NOOP
    53 => B"101011_00000_00110_0000000000001100",         -- x"AC06000C" | PC:212 | max_par: sw $6, 12($0)            | salveaza suma para ca suma maxima la adresa 12
    54 => B"100011_00000_01010_0000000000001100",         -- x"8C0A000C" | PC:216 | bit_swap: lw $10, 12($0)          | incarca suma maxima din ram
    55 => B"000000_00000_00000_01011_00000_100000",       -- x"00005820" | PC:220 | add $11, $0, $0                   | initializeaza rezultatul bit_swap cu 0 
    56 => B"001000_00000_01100_0000000000100000",         -- x"200C0020" | PC:224 | addi $12, $0, 32                  | initializeaza contorul celor 32 de biti (j=32)
    57 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:228 | NOOP
    58 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:232 | NOOP
    59 => B"000100_01100_00000_0000000000001100",         -- x"1180000C" | PC:236 | swap_loop: beq $12, $0, end_swap  | daca s-au procesat toti cei 32 de biti sare la final
    60 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:240 | NOOP
    61 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:244 | NOOP
    62 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:248 | NOOP
    63 => B"001100_01010_01101_0000000000000001",         -- x"314D0001" | PC:252 | andi $13, $10, 1                  | extrage LSB 
    64 => B"000000_00000_01011_01011_00001_000000",       -- x"000B5840" | PC:256 | sll $11, $11, 1                   | shifteaza logic la stanga rezultatul pentru a face loc bitului
    65 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:260 | NOOP
    66 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:264 | NOOP
    67 => B"000000_01011_01101_01011_00000_100101",       -- x"016D5825" | PC:268 | or $11, $11, $13                  | insereaza bitul extras in rezultatul inversat
    68 => B"000000_00000_01010_01010_00001_000010",       -- x"000A5042" | PC:272 | srl $10, $10, 1                   | shifteaza logic la dreapta numarul sursa pentru urmatorul bit
    69 => B"001000_01100_01100_1111111111111111",         -- x"218CFFFF" | PC:276 | addi $12, $12, -1                 | decrementeaza contorul (j--)
    70 => B"000010_00000000000000000000111011",           -- x"0800003B" | PC:280 | j swap_loop                       | sare la incepului swap_loop
    71 => B"000000_00000_00000_00000_00000_000000",       -- x"00000000" | PC:284 | NOOP
    72 => B"101011_00000_01011_0000000000010000",         -- x"AC0B0010" | PC:288 | end_swap: sw $11, 16($0)          | salveaza numarul inversat in ram la adresa 16
    others => X"00000000"
);

signal address: std_logic_vector(6 downto 0);
signal d: std_logic_vector(31 downto 0);
signal q: std_logic_vector(31 downto 0);
signal add: std_logic_vector(31 downto 0);

signal mux_br: std_logic_vector(31 downto 0);

begin
process(clk, rst)
begin
    if rst = '1' then
        q <= (others => '0');
    elsif rising_edge(clk) then
        if en = '1' then
            q <= d;
        end if;
    end if;
end process;
    
    add <= q + 4;
    pcPlus4 <= add;
    mux_br <= branchAddress when pcSrc = '1' else add;
    d <= jumpAddress when jump = '1' else mux_br;
    address <= q(8 downto 2);
    instruction <= rom_signal(conv_integer(address)); 
end Behavioral;