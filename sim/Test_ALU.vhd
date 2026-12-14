
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Test_ALU is
end Test_ALU;

architecture Behavioral of Test_ALU is

-- Inputs
signal A : std_logic_vector (7 downto 0) := "11111000";
signal B : std_logic_vector (7 downto 0) := "11110000";
-- TESTING PROCEDURES:
-- A<B, 
-- A*B>255,
-- A+B>255,
-- A=B
-- A=~B 


signal Ctrl_ALU : std_logic_vector (7 downto 0);

-- Output
signal N : std_logic;
signal O : std_logic;
signal C : std_logic;
signal S : std_logic_vector (7 downto 0);

component ALU is
    Port ( A : in STD_LOGIC_VECTOR (7 downto 0);
           B : in STD_LOGIC_VECTOR (7 downto 0);
           Ctrl_ALU : in STD_LOGIC_VECTOR (2 downto 0);
           S : out STD_LOGIC_VECTOR (7 downto 0);
           N : out STD_LOGIC;
           O : out STD_LOGIC;
           C : out STD_LOGIC);
    end component ALU;   



begin

    uut: entity work.ALU
    port map (
        A => A,
        B => B,
        Ctrl_ALU => Ctrl_ALU,
        S => S,
        N => N,
        O => O,
        C => C
        );
       
     process
     begin
        
        --Addition
        Ctrl_ALU <= X"01";
        wait for 10 ns;
        
        --Multiplication
        Ctrl_ALU <= X"02";
        wait for 10 ns;
        
        --Substraction
        Ctrl_ALU <= X"03";
        wait for 10 ns;
        
        -- AND
        Ctrl_ALU <= X"14";
        wait for 10 ns;
        
        Ctrl_ALU <= X"15";
        wait for 10 ns;
        
        Ctrl_ALU <= X"16";
        wait for 10 ns;
        
        Ctrl_ALU <= X"17";
        wait for 10 ns;
        
        
     end process; 


end Behavioral;
