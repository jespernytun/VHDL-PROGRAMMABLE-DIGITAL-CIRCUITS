-----------------------------------------------------------
-- TP VHDL AND PROGRAMMABLE CIRCUITS
-- Concept for a 5-stage microprocessor with pipelining
--
-- Part: Register_Bank1.vhd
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

entity Register_bank is

-- Register bank, two read access inputs, one write access input. Set to write when W=1.
    Port ( addrA : in STD_LOGIC_VECTOR (3 downto 0);
           addrB : in STD_LOGIC_VECTOR (3 downto 0);
           addrW : in STD_LOGIC_VECTOR (3 downto 0);
           W : in STD_LOGIC;
           DATA : in STD_LOGIC_VECTOR (7 downto 0);
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           
           -- Outputs
           QA : out STD_LOGIC_VECTOR (7 downto 0);
           QB : out STD_LOGIC_VECTOR (7 downto 0)
    );
end Register_bank;

architecture Behavioral of Register_bank is
    
    -- Creation of a bank of 16 8-bit registers
    type bank_t is array (0 to 15) of std_logic_vector(7 downto 0);
    signal bank : bank_t := (others => (others => '0'));
    
begin
    
    QA <= DATA when (W = '1' and addrW = addrA) else bank(to_integer(unsigned(addrA)));
    QB <= DATA when (W = '1' and addrW = addrB) else bank(to_integer(unsigned(addrB)));
    
    process(CLK)
    
    begin

        if rising_edge(CLK) then
        
            if (RST = '1') then
            -- Reset not activated
                
                if (W = '1') then
                    -- Normal write mode
                    bank(to_integer(unsigned(addrW))) <= DATA;
                    
                end if;
        
            else
                -- If RST = 0 then wipe the registers
                bank <= (others => (others => '0'));
            
            end if;
            
        end if;
        
    end process;
    
end Behavioral;
