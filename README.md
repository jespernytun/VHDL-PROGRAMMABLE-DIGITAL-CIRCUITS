# TP VHDL & PROGRAMMABLE DIGITAL CIRCUITS
#### Authors <br>
Jesper **Nytun** <br>
Peder **Trones** <br>

#### Background

RISC Microprocessor with five pipeline stages made with VHDL. Consisting of a ALU, a register bank, and seperate data and instruction memory. Done as coursework as part of our 7th semester at INSA Toulouse. <br>
****

## File Structure
```bash
project/
├── sim.sh                             GHDL compile
├── TP/
│   └── TP.srcs/
│       ├── sources_1/new/             Design sources
│       │   ├── Pipeline.vhd                    Top level: 5-stage pipeline, hazard handling
│       │   ├── ALU.vhd                         ADD, SUB, MUL, AND, OR, XOR, NOT + flags N, O, C
│       │   ├── Register_bank1.vhd              16 x 8-bit registers 
│       │   ├── Data_memory.vhd                 256 x 8-bit data memory
│       │   ├── Instruction_memory.vhd          256 x 32-bit program memory (contains the test program)
│       │   └── Memory_bank.vhd                 empty stub (not used)
│       ├── sim_1/new/                 Testbenches
│       │   ├── Test_Pipeline.vhd               full processor
│       │   ├── Test_ALU.vhd                    ALU
│       │   ├── Test_Register_Bank.vhd          register bank
│       │   ├── Test_Data_memory.vhd            data memory
│       │   └── Test_Instruction_memory.vhd     instruction memory
```

## Instructions
List of accessible operations in our Microprocessor
| Operation | Code | Instruction format | Description |
|---|---|---|---|
| Addition | `0x01` | `ADD Ri Rj Rk` | `[Ri] ← [Rj] + [Rk]` |
| Multiplication | `0x02` | `MUL Ri Rj Rk` | `[Ri] ← [Rj] * [Rk]` |
| Subtraction | `0x03` | `SOU Ri Rj Rk` | `[Ri] ← [Rj] - [Rk]` |
| AND | `0x14` | `AND Ri Rj Rk` | `[Ri] ← [Rj] and [Rk]` |
| OR | `0x15` | `OR Ri Rj Rk` | `[Ri] ← [Rj] or [Rk]` |
| XOR | `0x16` | `XOR Ri Rj Rk` | `[Ri] ← [Rj] xor [Rk]` |
| NOT | `0x17` | `NOT Ri Rj _` | `[Ri] ← not [Rj]` |
| Copy | `0x05` | `COP Ri Rj _` | `[Ri] ← [Rj]` |
| Assign (load constant) | `0x06` | `AFC Ri j _` | `[Ri] ← j` |
| Load | `0x07` | `LOAD Ri @j _` | `[Ri] ← [@j]` |
| Store | `0x08` | `STORE @i Rj _` | `[@i] ← [Rj]` |

## Results
TBA
## Architecture

### ALU - Arithmetic Logic Unit
The ALU is designed as following
|I/O| Function|
|---|---|
| A, B | Input Register |
| Ctrl_ALU | Operator Select |
| S | Output Register |
| N, O, C | Flags: Negative, Overflow and Carry |

``` vhdl
entity ALU is
    Port ( A : in STD_LOGIC_VECTOR (7 downto 0);
           B : in STD_LOGIC_VECTOR (7 downto 0);
           Ctrl_ALU : in STD_LOGIC_VECTOR (2 downto 0);
           S : out STD_LOGIC_VECTOR (7 downto 0);
           N : out STD_LOGIC;
           O : out STD_LOGIC;
           C : out STD_LOGIC);
end ALU;

```

### Register Bank
| I/O | Function |
|---|---|
| addrA, addrB | Read Adresse |
| addrW | Write Address |
| W | Write Enable|
| DATA | Data Input |
| RST | Reset |
| CLK | Clock |
| QA, QB | Output Registers A and B |

```vhdl
entity Register_bank is
    Port ( addrA : in STD_LOGIC_VECTOR (3 downto 0);
           addrB : in STD_LOGIC_VECTOR (3 downto 0);
           addrW : in STD_LOGIC_VECTOR (3 downto 0);
           W : in STD_LOGIC;
           DATA : in STD_LOGIC_VECTOR (7 downto 0);
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           QA : out STD_LOGIC_VECTOR (7 downto 0);
           QB : out STD_LOGIC_VECTOR (7 downto 0));
end Register_bank;
```

### Instruction memory

| I/O | Function |
|---|---|
| ADDRESS | Instruction Address |
| CLK | Clock |
| O | Instruction Output |

```vhdl
entity Instruction_memory is
    Port ( ADDRESS : in STD_LOGIC_VECTOR (7 downto 0);
           CLK : in STD_LOGIC;
           O : out STD_LOGIC_VECTOR (31 downto 0));
end Instruction_memory;
```

### Data memory

| I/O | Function |
|---|---|
| ADDRESS | Data Address |
| I | Data Input |
| RW | Read/Write Select |
| RST | Reset |
| CLK | Clock |
| O | Data Output |

```vhdl
entity Data_memory is
    Port ( ADDRESS : in STD_LOGIC_VECTOR (7 downto 0);
           I : in STD_LOGIC_VECTOR (7 downto 0);
           RW : in STD_LOGIC;
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           O : out STD_LOGIC_VECTOR (7 downto 0));
end Data_memory;
```

## Lessons and Difficulties
### Hazards in our pipeline
We later implemented hazard handling process for the following situations:
1) LOAD following a STORE creates a conflict in memory, we therefore add a NOP in between
2) Operations that depends on the results of the preceding operations still in the pipeline.
   Solved by checking the destination registers for each stage in the pipeline to the source
   registers for the next instructions in the memory. In our case this was solved using many
   nested if statements, which is perchance... ... not optimal.
   Instructions that use only one source register (NOT, COP, LOAD, STORE) have fewer situations in which hazards may occur.
   These instructions can use the @A-register in the register bank as long as preceding instructions write to the @B-register.
   We therefore implemented separate logic for these instructions. 

The hazard handling process is executed in parallel to the pipeline and has the following architecture.
```vhdl
 hazard_check: process (OP1, OP2, OP3, OP4, A1, A2, A3, A4, INSTRMEM_O)
```

### Write protection of the data memory
```vhdl
DATAMEM_RW <= '1' when (OP3 = STORE) else '0';
```
`DATAMEM_RW` is driven to `'1'` only when the instruction is STORE and is
forced to `'0'. The memory can therefore only be modified by an explicit STORE,
which prevents accidental writes from other instructions.

### LOAD: Why the data memory address comes from B2 and not B3
The data memory has a synchronous read: it samples the address on a clock
edge, and the data appears on its output one cycle later.

If the address came from `B3`, the data would arrive when the LOAD is already
in stage 4. `OP3` is no longer LOAD by then, so the loaded value is lost and
each LOAD in a chain returns the previous value.
