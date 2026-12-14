-----------------------------------------------------------
-- TP VHDL AND PROGRAMMABLE CIRCUITS
-- Concept for a 5-stage microprocessor with pipelining
--
-- Part: ALU.vhd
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

entity ALU is
    Port ( A : in STD_LOGIC_VECTOR (7 downto 0);
           B : in STD_LOGIC_VECTOR (7 downto 0);
           Ctrl_ALU : in STD_LOGIC_VECTOR (7 downto 0);
           S : out STD_LOGIC_VECTOR (7 downto 0);
           N : out STD_LOGIC;
           O : out STD_LOGIC;
           C : out STD_LOGIC);
end ALU;



architecture Behavioral of ALU is

    signal S_aux: std_logic_vector(15 downto 0);

begin

    process(A, B, Ctrl_ALU) 

    begin 
        case Ctrl_ALU is
            -- Addition
            when X"01" =>
                S_aux <= std_logic_vector(resize(unsigned(A), 16) + resize(unsigned(B), 16));
                
            -- Multiplication
            when X"02" =>
                S_aux <= std_logic_vector(unsigned(A) * unsigned(B));
               
            -- Substraction 
            when X"03" =>
                S_aux <= std_logic_vector(resize(unsigned(A), 16) - resize(unsigned(B), 16));
            
            -- AND    
            when X"14" =>
                S_aux <= std_logic_vector(resize(unsigned(A), 16) and resize(unsigned(B), 16));
            
            -- OR    
            when X"15" =>
                S_aux <= std_logic_vector(resize(unsigned(A), 16) or resize(unsigned(B), 16));
                
            -- XOR    
            when X"16" =>
                S_aux <= std_logic_vector(resize(unsigned(A), 16) xor resize(unsigned(B), 16));
            
            -- NOT    
            when X"17" =>
                S_aux <= std_logic_vector(resize(not unsigned(A), 16));
                
            when others =>
                S_aux <= (others => '0');
        end case;
        
    end process;

    S <= S_aux(7 downto 0);
        -- Flag conditions N=Negative, O=Overflow, C=Carry
    N <= '1' when (Ctrl_ALU = X"03" and unsigned(A) < unsigned(B)) else '0';
    O <= '1' when (Ctrl_ALU = X"02" and S_aux(15 downto 8) /= "00000000") else '0';
    C <= S_aux(8) when (Ctrl_ALU = X"01") else '0';
end Behavioral;
