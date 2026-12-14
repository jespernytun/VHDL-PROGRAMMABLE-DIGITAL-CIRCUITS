-----------------------------------------------------------
-- TP VHDL AND PROGRAMMABLE CIRCUITS
-- Concept for a 5-stage microprocessor with pipelining
--
-- Part: Data_Memory.vhd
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

entity Data_memory is
    Port ( ADDRESS : in STD_LOGIC_VECTOR (7 downto 0);
           I : in STD_LOGIC_VECTOR (7 downto 0);
           RW : in STD_LOGIC;
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           O : out STD_LOGIC_VECTOR (7 downto 0));
end Data_memory;

architecture Behavioral of Data_memory is
    
    -- Creation of a 256 byte memory bank
    type bank_t is array (0 to 255) of std_logic_vector(7 downto 0);
    signal bank : bank_t := (
      X"FF",
      X"AA",
      X"12",
      X"01",
      others => (others => '0'));
    
begin
    
    process(CLK)
    
    begin


        if rising_edge(CLK) then
        
            if (RST = '1') then
            -- Reset not activated
             
                if (RW = '1') then
                    -- Normal write mode
                    bank(to_integer(unsigned(ADDRESS))) <= I;
            
                else
                    -- Read
                    O <= bank(to_integer(unsigned(ADDRESS)));
                    
                end if;
        
            else
                -- If RST = 0 then wipe the registers
                bank <= (others => (others => '0'));
            
            end if;
            
        end if;
        
    end process;
    
end Behavioral;

