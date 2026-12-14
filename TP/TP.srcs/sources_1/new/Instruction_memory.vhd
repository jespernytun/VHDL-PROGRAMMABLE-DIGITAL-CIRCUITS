-----------------------------------------------------------
-- TP VHDL AND PROGRAMMABLE CIRCUITS
-- Concept for a 5-stage microprocessor with pipelining
--
-- Part: Instruction_Memory.vhd
--
-- Authors: Jesper Nytun, Peder Trones
-- INSA Toulouse
-----------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Instruction_memory is
    Port ( ADDRESS : in STD_LOGIC_VECTOR (7 downto 0);
           CLK : in STD_LOGIC;
           O : out STD_LOGIC_VECTOR (31 downto 0));
end Instruction_memory;

architecture Behavioral of Instruction_memory is

        -- Creation of a bank of 256 31-bit instructions
    type bank_t is array (0 to 255) of std_logic_vector(31 downto 0);
    signal bank : bank_t := (

    -- TEST AFC
    X"06003C00",    -- 0x00: AFC   R0 <- 0x3C
    X"06010F00",    -- 0x01: AFC   R1 <- 0x0F

    -- TEST ALU
    X"01020001",    -- 0x02: ADD   R2 <- R0 + R1      expect 4B
    X"03030001",    -- 0x03: SUB   R3 <- R0 - R1      expect 2D
    X"02040101",    -- 0x04: MUL   R4 <- R1 * R1      expect E1
    X"14050001",    -- 0x05: AND   R5 <- R0 and R1    expect 0C
    X"15060001",    -- 0x06: OR    R6 <- R0 or R1     expect 3F
    X"16070001",    -- 0x07: XOR   R7 <- R0 xor R1    expect 33
    X"17080000",    -- 0x08: NOT   R8 <- not R0       expect C3

    -- copy and memory
    X"05090800",    -- 0x09: COP   R9 <- R8           expect C3
    X"08100900",    -- 0x0A: STORE MEM[0x10] <- R9
    X"070A1000",    -- 0x0B: LOAD  R10 <- MEM[0x10]   expect C3
    X"070B0100",    -- 0x0C: LOAD  R11 <- MEM[0x01]   expect AA

    -- call and return
    X"09160000",    -- 0x0D: JMP   function

    -- after the return
    X"050D0C00",    -- 0x0E: COP   R13 <- R12         expect 6D
    X"010E0D01",    -- 0x0F: ADD   R14 <- R13 + R1    expect 7C
    X"08110E00",    -- 0x10: STORE MEM[0x11] <- R14
    X"07001100",    -- 0x11: LOAD  R0  <- MEM[0x11]   expect 7C
    X"03020005",    -- 0x12: SUB   R2  <- R0 - R5     expect 70
    X"16030201",    -- 0x13: XOR   R3  <- R2 xor R1   expect 7F
    X"17040300",    -- 0x14: NOT   R4  <- not R3      expect 80
    X"09150000",    -- 0x15: JMP   0x15               halt

    -- function: R12 <- R10 + R11
    X"010C0A0B",    -- 0x16: ADD   R12 <- R10 + R11   expect 6D (C3 + AA wraps)
    X"10000000",    -- 0x17: BX

    others => (others => '0'));

begin
    
    process(CLK)
    
    begin
    
        if rising_edge(CLK) then
        
            O <= bank(to_integer(unsigned(ADDRESS)));
            
        end if;

    end process;

end Behavioral;
