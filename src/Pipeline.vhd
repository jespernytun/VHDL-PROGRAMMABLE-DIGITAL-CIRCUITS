-----------------------------------------------------------
-- TP VHDL AND PROGRAMMABLE CIRCUITS
-- Concept for a 5-stage microprocessor with pipelining
--
-- Part: Pipeline.vdh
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

entity Pipeline is
    Port ( CLK : in STD_LOGIC;
           RST : in STD_LOGIC;
           QA : out std_logic_vector(7 downto 0);
           QB : out std_logic_vector(7 downto 0);
           
           -- Debug outputs: values at each pipeline stage, to watch the data propagate
           PC_O  : out std_logic_vector(7 downto 0);
           OP1_O : out std_logic_vector(7 downto 0);
           OP2_O : out std_logic_vector(7 downto 0);
           OP3_O : out std_logic_vector(7 downto 0);
           OP4_O : out std_logic_vector(7 downto 0);
           A1_O  : out std_logic_vector(7 downto 0);
           A2_O  : out std_logic_vector(7 downto 0);
           A3_O  : out std_logic_vector(7 downto 0);
           A4_O  : out std_logic_vector(7 downto 0);
           B1_O  : out std_logic_vector(7 downto 0);
           B2_O  : out std_logic_vector(7 downto 0);
           B3_O  : out std_logic_vector(7 downto 0);
           B4_O  : out std_logic_vector(7 downto 0);
           JMP_FLUSH_O : out std_logic);
    
end Pipeline;

architecture Behavioral of Pipeline is
    
    -- INSTRUCTION MEMORY
    signal INSTRMEM_ADDRESS : std_logic_vector (7 DOWNTO 0);
    signal INSTRMEM_O : std_logic_vector (31 DOWNTO 0);
    signal INSTRMEM_CLK : STD_LOGIC;
    
    -- DATA MEMORY
    signal DATAMEM_ADDRESS : std_logic_vector (7 DOWNTO 0);
    signal DATAMEM_I : std_logic_vector (7 downto 0);
    signal DATAMEM_RW : std_logic;
    signal DATAMEM_RST : std_logic;
    signal DATAMEM_CLK : std_logic;
    signal DATAMEM_O : std_logic_vector (7 downto 0);
    
    -- REGISTER BANK
    signal REGBANK_ADDRA : std_logic_vector (3 downto 0);
    signal REGBANK_ADDRB : std_logic_vector (3 downto 0);
    signal REGBANK_ADDRW : std_logic_vector (3 downto 0);
    signal REGBANK_DATA : std_logic_vector (7 downto 0);
    signal REGBANK_W : std_logic;
    signal REGBANK_RST : std_logic;
    signal REGBANK_CLK : std_logic;
    signal REGBANK_QA : std_logic_vector (7 downto 0);
    signal REGBANK_QB : std_logic_vector (7 downto 0);
    
    -- ALU
    signal ALU_A : std_logic_vector (7 downto 0);
    signal ALU_B : std_logic_vector (7 downto 0);
    signal ALU_CTRL : std_logic_vector (7 downto 0);
    signal ALU_S : std_logic_vector (7 downto 0);
    signal ALU_N : std_logic;
    signal ALU_O : std_logic;
    signal ALU_C : std_logic;
    
    -- Program countr (PC)
    signal PC : std_logic_vector (7 downto 0) := X"00";
    
    -- Intermediary signals
    signal OP1, OP2, OP3, OP4 : std_logic_vector (7 downto 0);
    signal A1, A2, A3, A4 : std_logic_vector (7 downto 0);
    signal B1, B2, B3, B4 : std_logic_vector (7 downto 0);
    signal C1, C2 : std_logic_vector (7 downto 0);
    
    signal MUX_DI : std_logic_vector (7 downto 0);
    signal MUX_EX : std_logic_vector (7 downto 0);
    signal MUX_MEM1 : std_logic_vector (7 downto 0);
    signal MUX_MEM2: std_logic_vector (7 downto 0);
    
    signal HAZARD: std_logic;
    signal JMP_FLUSH : std_logic;
    
    -- OPCODE DEFINITION
    constant ADD : std_logic_vector (7 downto 0) := X"01";
    constant MUL : std_logic_vector (7 downto 0) := X"02";
    constant SUB : std_logic_vector (7 downto 0) := X"03";
    constant COP : std_logic_vector (7 downto 0) := X"05";
    constant AFC : std_logic_vector (7 downto 0) := X"06";
    constant LOAD : std_logic_vector (7 downto 0) := X"07";
    constant STORE : std_logic_vector (7 downto 0) := X"08";
    constant AAND : std_logic_vector (7 downto 0) := X"14";
    constant OOR : std_logic_vector (7 downto 0) := X"15";
    constant XXOR : std_logic_vector (7 downto 0) := X"16";
    constant NNOT : std_logic_vector (7 downto 0) := X"17";
    constant JMP : std_logic_vector (7 downto 0) := X"09";
    constant BX : std_logic_vector (7 downto 0) := X"10";
    
    
    

begin

    INSTRMEM: entity work.Instruction_memory
        Port map (
            ADDRESS => INSTRMEM_ADDRESS,
            O => INSTRMEM_O,
            CLK => INSTRMEM_CLK
            );
            
    DATAMEM: entity work.Data_memory
        Port map (
            ADDRESS => DATAMEM_ADDRESS,
            I => DATAMEM_I,
            RW => DATAMEM_RW,
            RST => DATAMEM_RST,
            CLK => DATAMEM_CLK,
            O => DATAMEM_O
            );

    REGBANK: entity work.Register_bank
        Port map (
            addrA => REGBANK_ADDRA,
            addrB => REGBANK_ADDRB,
            addrW => REGBANK_ADDRW,
            DATA => REGBANK_DATA,
            W => REGBANK_W,
            RST => REGBANK_RST,
            CLK => REGBANK_CLK,
            QA => REGBANK_QA,
            QB => REGBANK_QB
            );

    ALU: entity work.ALU
        Port map (
            A => ALU_A,
            B => ALU_B,
            Ctrl_ALU => ALU_CTRL,
            S => ALU_S,
            N => ALU_N,
            O => ALU_O,
            C => ALU_C
            );

    -- Synchronization of resets
    DATAMEM_RST <= RST;
    REGBANK_RST <= RST;
    
    -- Synchronization of clocks
    INSTRMEM_CLK <= CLK;
    DATAMEM_CLK <= CLK;
    REGBANK_CLK <= CLK;
    
    -- Output synchronization
    QA <= A4;
    QB <= B4;
    
    -- Debug outputs
    PC_O  <= PC;
    OP1_O <= OP1;  OP2_O <= OP2;  OP3_O <= OP3;  OP4_O <= OP4;
    A1_O  <= A1;   A2_O  <= A2;   A3_O  <= A3;   A4_O  <= A4;
    B1_O  <= B1;   B2_O  <= B2;   B3_O  <= B3;   B4_O  <= B4;
    JMP_FLUSH_O <= JMP_FLUSH;
    
    -- Stage 2; DI
    REGBANK_ADDRA <= B1 (3 downto 0);
    REGBANK_ADDRB <= C1 (3 downto 0);
    MUX_DI <= B1 when (OP1 = AFC) or (OP1 = LOAD) or (OP1 = JMP) or (OP1 = BX) else REGBANK_QA;
 


    -- Stage 3: Execution
    MUX_EX <= B2 when (OP2 = AFC) or (OP2 = COP) or (OP2 = LOAD) or (OP2 = STORE) or (OP2 = JMP) or (OP2 = BX) else ALU_S;

    -- branching up the ALU because async
    ALU_CTRL <= OP2;
    ALU_A <= B2;
    ALU_B <= C2;

    -- Stage 4: Memory LOAD/STORE
    MUX_MEM2 <= B2 when ((OP2 = LOAD) and (OP3 /= STORE)) or ((OP3 = JMP) or (OP3 = BX)) else A3;
    DATAMEM_I <= B3;
    DATAMEM_ADDRESS <= MUX_MEM2;
    -- We take the datamet from B2 instead of B3 because
    -- the memory is not async, meaning the OP and A3 will
    -- be gone before the stage has the chance to 
    MUX_MEM1 <= DATAMEM_O when (OP3 = LOAD) else B3;
    DATAMEM_RW <= '1' when (OP3 = STORE) else '0';
    
    -- jump handling process
    jump_check : process (OP1, OP2, OP3, OP4, INSTRMEM_O)
    begin
      JMP_FLUSH <= '0';

      -- we check if there are any JMPs in the pipeline
      -- WAIT FOR LR TO BE UPDATED BEFORE USING
      if (INSTRMEM_O (31 downto 24) = BX) then
        if (OP1 = JMP or
            OP2 = JMP or
            OP3 = JMP or
            OP4 = JMP) then
          JMP_FLUSH <= '1';
        end if;
     end if;

     if (OP1 = BX) then
       JMP_FLUSH <= '1';
     end if;
      
    end process;
    
    -- hazard handling process
    hazard_check: process (OP1, OP2, OP3, OP4, A1, A2, A3, A4, INSTRMEM_O)
    begin
        HAZARD <= '0';

        -- HAZ MEMORY
        if (OP1 = STORE and INSTRMEM_O (31 downto 24) = LOAD) then
            -- STORE followed by LOAD: both need the data memory
            HAZARD <= '1';

        -- We check if we need to wait for some results
        elsif (
            (INSTRMEM_O (31 downto 24) = ADD) or
            (INSTRMEM_O (31 downto 24) = MUL) or
            (INSTRMEM_O (31 downto 24) = SUB) or
            (INSTRMEM_O (31 downto 24) = AAND) or
            (INSTRMEM_O (31 downto 24) = OOR) or
            (INSTRMEM_O (31 downto 24) = XXOR)
            ) then
            -- New instruction reads registers B and C
            if ((
                    (OP1 = ADD) or
                    (OP1 = MUL) or
                    (OP1 = SUB) or
                    (OP1 = AAND) or
                    (OP1 = OOR) or
                    (OP1 = XXOR) or
                    (OP1 = NNOT) or
                    (OP1 = COP) or
                    (OP1 = AFC) or
                    (OP1 = LOAD)) and
                (A1(7 downto 0) = INSTRMEM_O (15 downto 8) or A1(7 downto 0) = INSTRMEM_O (7 downto 0))
                ) then
                HAZARD <= '1';   -- result of stage 1 not written yet

            elsif ((
                    (OP2 = ADD) or
                    (OP2 = MUL) or
                    (OP2 = SUB) or
                    (OP2 = AAND) or
                    (OP2 = OOR) or
                    (OP2 = XXOR) or
                    (OP2 = NNOT) or
                    (OP2 = COP) or
                    (OP2 = AFC) or
                    (OP2 = LOAD)) and
                (A2(7 downto 0) = INSTRMEM_O (15 downto 8) or A2(7 downto 0) = INSTRMEM_O (7 downto 0))
                ) then
                HAZARD <= '1';   -- wait for stage 2

            elsif ((
                    (OP3 = ADD) or
                    (OP3 = MUL) or
                    (OP3 = SUB) or
                    (OP3 = AAND) or
                    (OP3 = OOR) or
                    (OP3 = XXOR) or
                    (OP3 = NNOT) or
                    (OP3 = COP) or
                    (OP3 = AFC) or
                    (OP3 = LOAD)) and
                (A3(7 downto 0) = INSTRMEM_O (15 downto 8) or A3(7 downto 0) = INSTRMEM_O (7 downto 0))
                ) then
                HAZARD <= '1';   -- stage 3

            elsif ((
                    (OP4 = ADD) or
                    (OP4 = MUL) or
                    (OP4 = SUB) or
                    (OP4 = AAND) or
                    (OP4 = OOR) or
                    (OP4 = XXOR) or
                    (OP4 = NNOT) or
                    (OP4 = COP) or
                    (OP4 = AFC) or
                    (OP4 = LOAD)) and
                (A4(7 downto 0) = INSTRMEM_O (15 downto 8) or A4(7 downto 0) = INSTRMEM_O (7 downto 0))
                ) then
                HAZARD <= '1';   -- stage 4 same thing

            end if;

        elsif (
            (INSTRMEM_O (31 downto 24) = NNOT) or
            (INSTRMEM_O (31 downto 24) = COP) or
            (INSTRMEM_O (31 downto 24) = STORE)
            ) then
            -- New instruction reads register B only
            -- This is done because we do not want to introduce NOPs
            -- blocking our NOT COPY and STORE operations that are indep. of previous C
            -- Makes code look shit but is a small optimization
            if ((
                    (OP1 = ADD) or
                    (OP1 = MUL) or
                    (OP1 = SUB) or
                    (OP1 = AAND) or
                    (OP1 = OOR) or
                    (OP1 = XXOR) or
                    (OP1 = NNOT) or
                    (OP1 = COP) or
                    (OP1 = AFC) or
                    (OP1 = LOAD)) and
                (A1(7 downto 0) = INSTRMEM_O (15 downto 8))
                ) then
                HAZARD <= '1';   -- stage 1

            elsif ((
                    (OP2 = ADD) or
                    (OP2 = MUL) or
                    (OP2 = SUB) or
                    (OP2 = AAND) or
                    (OP2 = OOR) or
                    (OP2 = XXOR) or
                    (OP2 = NNOT) or
                    (OP2 = COP) or
                    (OP2 = AFC) or
                    (OP2 = LOAD)) and
                (A2(7 downto 0) = INSTRMEM_O (15 downto 8))
                ) then
                HAZARD <= '1';   -- stage 2

            elsif ((
                    (OP3 = ADD) or
                    (OP3 = MUL) or
                    (OP3 = SUB) or
                    (OP3 = AAND) or
                    (OP3 = OOR) or
                    (OP3 = XXOR) or
                    (OP3 = NNOT) or
                    (OP3 = COP) or
                    (OP3 = AFC) or
                    (OP3 = LOAD)) and
                (A3(7 downto 0) = INSTRMEM_O (15 downto 8))
                ) then
                HAZARD <= '1';   -- stage 3
            elsif ((
                    (OP4 = ADD) or
                    (OP4 = MUL) or
                    (OP4 = SUB) or
                    (OP4 = AAND) or
                    (OP4 = OOR) or
                    (OP4 = XXOR) or
                    (OP4 = NNOT) or
                    (OP4 = COP) or
                    (OP4 = AFC) or
                    (OP4 = LOAD)) and
                (A4(7 downto 0) = INSTRMEM_O (15 downto 8))
                ) then
                HAZARD <= '1';   -- stage 4

            end if;

        end if;
    end process;
    
    main: process(CLK)
    begin
      if rising_edge(CLK) then
        if RST = '0' then
          INSTRMEM_ADDRESS <= X"00";
          PC <= X"01";
          OP1 <= X"00";
          OP2 <= X"00";
          OP3 <= X"00";
          OP4 <= X"00";
          REGBANK_W <= '0';
        else
            -----------------------------------------------------
            -- Stage 1: (LI/DI)
            -----------------------------------------------------
            -- Hazard handling
            -- If STORE followed by a LOAD there will be a memory hazard
            -- If we need to wait for a result we will have a data hazard
            -- this is treated by the hazard process defined above
           
            if (HAZARD = '1') or (JMP_FLUSH = '1') then
              OP1 <= X"00";
              A1 <= X"00";
              B1 <= X"00";
              C1 <= X"00";
            else
              -- JMP 
              if (INSTRMEM_O (31 downto 24) = JMP) then
                OP1 <= INSTRMEM_O (31 downto 24);
                A1 <= X"0F"; -- <= LR
                B1 <= std_logic_vector(PC);
                PC <= std_logic_vector(unsigned(INSTRMEM_O (23 downto 16)) + 1);
                INSTRMEM_ADDRESS <= INSTRMEM_O (23 downto 16);  
                      
              -- RETURN
              elsif (INSTRMEM_O (31 downto 24) = BX) then
                OP1 <= INSTRMEM_O (31 downto 24);
                C1 <= X"0F"; -- <= LR
                PC <= std_logic_vector(unsigned(PC) + 1);
                  
              else -- NO JUMPS
                INSTRMEM_ADDRESS <= PC;
                OP1 <= INSTRMEM_O (31 downto 24);
                A1 <= INSTRMEM_O (23 downto 16);
                B1 <= INSTRMEM_O (15 downto 8);
                C1 <= INSTRMEM_O (7 downto 0);
                PC <= std_logic_vector(unsigned(PC) + 1);
    
              end if;
            end if;
            
            -----------------------------------------------------
            -- Stage 2: (DI/EX)
            -----------------------------------------------------
            A2 <= A1;
            OP2 <= OP1;
            
            if (OP1 = BX) then
              INSTRMEM_ADDRESS <= REGBANK_QB;
              PC <= std_logic_vector(unsigned(REGBANK_QB) + 1);
            else
              C2 <= REGBANK_QB;
            end if;
            
            B2 <= MUX_DI;

            -----------------------------------------------------
            -- Stage 3: (EX/Mem)
            -----------------------------------------------------

            A3 <= A2;
            OP3 <= OP2;
            B3 <= MUX_EX;
            
            -----------------------------------------------------
            -- Stage 4: (Mem/RE)
            -----------------------------------------------------
            
            A4 <= A3;
            OP4 <= OP3;
            B4 <= MUX_MEM1;
            
            -----------------------------------------------------
            -- Stage 5: (RE/LI)
            -----------------------------------------------------

            -- Test if we need to use the registerbank
            if (OP4 = AFC) or (OP4 = COP) or (OP4 = ADD) or (OP4 = SUB) or (OP4 = AAND) or (OP4 = OOR) or (OP4 = NNOT) or (OP4 = XXOR) or (OP4 = MUL) or (OP4 = LOAD) or (OP4 = JMP) then
                REGBANK_W <= '1';
            else
                REGBANK_W <= '0'; 
            end if;
            
            REGBANK_ADDRW <= A4 (3 downto 0);
            REGBANK_DATA <= B4;
            
        end if;
      end if;
  end process;
end Behavioral;
