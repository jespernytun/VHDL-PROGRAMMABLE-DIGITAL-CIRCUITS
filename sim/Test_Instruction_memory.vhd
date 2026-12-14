library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Test_Instruction_memory is
end Test_Instruction_memory;

architecture Behavioral of Test_Instruction_memory is

-- Inputs

signal ADDRESS : std_logic_vector(7 downto 0);
signal CLK : std_logic := '0';
signal O : std_logic_vector(7 downto 0);


component Register_Bank 
    Port ( ADDRESS : STD_LOGIC_VECTOR (7 downto 0);
           CLK : STD_LOGIC;
           O : STD_LOGIC_VECTOR (7 downto 0));
    end component;   

    -- Clock period definition
    constant CLK_period : time := 10 ns;


begin

    uut: entity work.Instruction_memory
    port map (
        ADDRESS => ADDRESS,
        CLK => CLK,
        O => O
        );
    
    -- Clock process definition
    CLK_process: process
    begin
        CLK <= not(CLK);
        wait for CLK_period/2;
    end process;
     
     stim : process
     begin
        
       wait for 50 ns;
        
        ADDRESS <= "00000000";
        wait until rising_edge(CLK);

        wait for 50 ns;
                
        
        ADDRESS <= "00000001";
        wait until rising_edge(CLK);
        
        wait for 50 ns;
        
        ADDRESS <= "00001111";
        wait until rising_edge(CLK);
    
        wait for 50 ns;      
                
        
     end process; 


end Behavioral;
