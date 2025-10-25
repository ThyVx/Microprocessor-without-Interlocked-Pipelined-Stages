library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_arith.all;
  use ieee.std_logic_unsigned.all;

entity inst_fetch is
  port (
    
    clk                   : in  std_logic;
    branch_target_address : in  std_logic_vector(15 downto 0);
    jump_address          : in  std_logic_vector(15 downto 0);
    pc_en                 : in  std_logic;
    pc_reset              : in  std_logic;
    
    -- control signal based inputs
    jump                  : in  std_logic;
    pc_src                : in  std_logic;
    
    instruction           : out std_logic_vector(15 downto 0);
    pc_plus_one           : out std_logic_vector(15 downto 0)
  );
end inst_fetch;

architecture Behavioral of inst_fetch is

    type t_rom is array (0 to 255) of std_logic_vector(15 downto 0);
    signal s_rom : t_rom := (
            b"000_001_010_011_0_000", --  ADD 3 <= 1 + 2 
            b"000_110_100_010_0_001", --  SUB 2 <= 6 - 4 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
            b"000_001_010_011_1_010", --  SLL 3 <= 1 << 1 
            b"000_001_010_111_1_011", --  SRL 7 <= 1 >> 1 
            b"000_000_000_000_0_010",
            b"000_001_010_011_0_100", --  AND 3 <= 1 & 2 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
            b"000_001_010_010_0_101", --  OR 2 <= 1 | 2 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
            b"000_001_010_001_0_110", --  XOR 1 <= 1 ^ 2 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
            b"000_001_010_011_0_111", --  SLT 3 <= (1 < 2) 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
    
            -- I-type instructions
            b"000_001_010_0000001",   --  ADDI 2 <= 1 + 1 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
            b"001_001_101_0000010",   --  LW 5 <= mem[1 + 2] 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
            b"010_001_010_0000011",   --  SW mem[1 + 3] <= 2 
            b"011_001_010_0000100",   --  BEQ if 1 == 2, branch to PC + 1
            b"100_001_010_0000101",   --  ORI 2 <= 1 | 5 
            b"000_000_000_000_0_010",
            b"000_000_000_000_0_010",
            b"101_001_010_0000110",   --  SLTI 2 <= (1 < 6) 
    
            -- J-type instruction
            b"111_0000000000100",     --  J jump to address 4                
        others => (others => '1') 
    );

    signal s_pc_out      : std_logic_vector(15 downto 0); 
    signal s_adder_out   : std_logic_vector(15 downto 0); 
    signal s_mux_jump_out    : std_logic_vector(15 downto 0); 
    signal s_mux_branch_out    : std_logic_vector(15 downto 0); 

begin
    process(clk, pc_reset)
    begin
        if pc_reset = '1' then
            s_pc_out <= (others => '0'); 
        elsif rising_edge(clk) then
            if pc_en = '1' then
                s_pc_out <= s_mux_jump_out;
            end if;
        end if;
    end process;

    s_adder_out <= s_pc_out + 1;

    s_mux_jump_out <= jump_address when jump = '1' else s_adder_out;

    s_mux_branch_out <= branch_target_address when pc_src = '1' else s_pc_out;

    instruction <= s_rom(conv_integer(s_pc_out(7 downto 0)));

    pc_plus_one <= s_mux_branch_out;

end Behavioral;