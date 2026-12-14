
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Test_Pipeline is
           
end Test_Pipeline;

    


architecture Behavioral of Test_Pipeline is

signal CLK : std_logic := '0';
signal RST : std_logic := '0';

signal QA : std_logic_vector (7 downto 0);
signal QB : std_logic_vector (7 downto 0);

-- Debug outputs of the pipeline
signal PC_O : std_logic_vector (7 downto 0);
signal OP1_O : std_logic_vector (7 downto 0);
signal OP2_O : std_logic_vector (7 downto 0);
signal OP3_O : std_logic_vector (7 downto 0);
signal OP4_O : std_logic_vector (7 downto 0);
signal A1_O : std_logic_vector (7 downto 0);
signal A2_O : std_logic_vector (7 downto 0);
signal A3_O : std_logic_vector (7 downto 0);
signal A4_O : std_logic_vector (7 downto 0);
signal B1_O : std_logic_vector (7 downto 0);
signal B2_O : std_logic_vector (7 downto 0);
signal B3_O : std_logic_vector (7 downto 0);
signal B4_O : std_logic_vector (7 downto 0);
signal JMP_FLUSH_O : std_logic;

component Pipeline is
Port ( CLK : in STD_LOGIC;
           RST : in STD_LOGIC;
           QA : out STD_LOGIC_VECTOR (7 downto 0);
           QB : out std_logic_vector (7 downto 0);
           PC_O : out std_logic_vector (7 downto 0);
           OP1_O : out std_logic_vector (7 downto 0);
           OP2_O : out std_logic_vector (7 downto 0);
           OP3_O : out std_logic_vector (7 downto 0);
           OP4_O : out std_logic_vector (7 downto 0);
           A1_O : out std_logic_vector (7 downto 0);
           A2_O : out std_logic_vector (7 downto 0);
           A3_O : out std_logic_vector (7 downto 0);
           A4_O : out std_logic_vector (7 downto 0);
           B1_O : out std_logic_vector (7 downto 0);
           B2_O : out std_logic_vector (7 downto 0);
           B3_O : out std_logic_vector (7 downto 0);
           B4_O : out std_logic_vector (7 downto 0);
           JMP_FLUSH_O : out std_logic
           );
           
end component;

    constant CLK_period : time := 10 ns;

begin

    uut: entity work.Pipeline
    port map (
        RST => RST,
        CLK => CLK,
        QA => QA,
        QB => QB,
        PC_O => PC_O,
        OP1_O => OP1_O,
        OP2_O => OP2_O,
        OP3_O => OP3_O,
        OP4_O => OP4_O,
        A1_O => A1_O,
        A2_O => A2_O,
        A3_O => A3_O,
        A4_O => A4_O,
        B1_O => B1_O,
        B2_O => B2_O,
        B3_O => B3_O,
        B4_O => B4_O,
        JMP_FLUSH_O => JMP_FLUSH_O
        );
    
    -- Clock process definition
    CLK_process: process
    begin
        CLK <= not(CLK);
        wait for CLK_period/2;
    end process;
    
    
    stim : process
    begin
        RST <= '1';
        wait;
    end process;


end Behavioral;
