
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Test_Register_Bank is
end Test_Register_Bank;

architecture Behavioral of Test_Register_Bank is

-- Inputs
signal addrA : std_logic_vector (3 downto 0);
signal addrB : std_logic_vector (3 downto 0);
signal addrW : std_logic_vector (3 downto 0);

signal DATA : std_logic_vector(7 downto 0);

signal W : std_logic := '0';
signal RST : std_logic := '1';
signal CLK : std_logic := '0';

signal QA : std_logic_vector(7 downto 0);
signal QB : std_logic_vector(7 downto 0);


component Register_Bank 
    Port ( addrA : STD_LOGIC_VECTOR (3 downto 0);
           addrB : STD_LOGIC_VECTOR (3 downto 0);
           addrW : STD_LOGIC_VECTOR (3 downto 0);
           DATA : STD_LOGIC_VECTOR (7 downto 0);
           W : STD_LOGIC;
           RST : STD_LOGIC;
           CLK : STD_LOGIC;
           QA : STD_LOGIC_VECTOR (7 downto 0);
           QB : STD_LOGIC_VECTOR (7 downto 0));
    end component;   

    -- Clock period definition
    constant CLK_period : time := 10 ns;


begin

    uut: entity work.Register_bank
    port map (
        addrA => addrA,
        addrB => addrB,
        addrW => addrW,
        DATA => DATA,
        W => W,
        RST => RST,
        CLK => CLK,
        QA => QA,
        QB => QB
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
       
        --TEST WRITE
        W <= '1';
        RST <= '1';
        
        
        addrW <= "0011";
        DATA <= "00001111";
        wait until rising_edge(CLK);

        wait for 50 ns;
                
        
        addrW <= "0111";
        DATA <= "00111111";
        wait until rising_edge(CLK);
        
        wait for 50 ns;
        
        -- Test writethrough
        addrA <= "0111";
        addrB <= "0111";
        DATA <= "11111111";
        wait until rising_edge(CLK);
    
        wait for 50 ns;        
        -- TEST read
        W <= '0';

        addrA <= "1111";
        addrB <= "0011";
        wait until rising_edge(CLK);

        wait for 50 ns;
        
        -- TEST RST
        RST <= '0';
        
        wait for 50 ns;        
        
        addrA <= "1111";
        addrB <= "0011";
        wait until rising_edge(CLK);
        
        
     end process; 


end Behavioral;
