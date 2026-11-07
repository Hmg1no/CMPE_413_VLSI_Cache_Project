-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:35:53 2026


Library ieee  ;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Entity Declaration
entity cache_FSM is
    port(
        
    -- Clock and reset signals
        clk     : in  std_logic;
        reset   : in  std_logic; 

    --CPU inputs
        start     : in  std_logic; -- 1 = New request for CPU
        rd_wr     : in  std_logic; -- 1 = read, 0 = write
        hit      : in  std_logic; -- 1 = hit (Tag must be valid and match), 0 = miss

    --Memory count (read_miss)
        wait_6 : in  std_logic; -- refill timing from the counter: 1 in the last RD_WAIT cycle (first byte valid
                                -- on the next falling edge), and 1 in the last RD_GAP (4th byte written)

    -- CPU outputs
        busy : out std_logic; -- 1 = busy state
        in_latch : out std_logic; -- 1 = latch input from CPU address and data 
        out_latch : out std_logic;  -- 1 = latch output read response to CPU
        out_en : out std_logic; -- 1 = Drive CPU data bus

    -- Memory outputs
        mem_en : out std_logic; -- 1 = Memory enable select 

    -- Cache Control outputs
        mux_sel : out std_logic; -- 1 = memory, 0 = CPU data - Mux selector used to detirmine where data is selected 
        wr_next : out std_logic; -- Cache write enable signal for Write hits and Read miss refill (READ_FILL & READ_GAP)

    -- Counter control
        cnt_en : out std_logic -- 1 = counter_4 counts (read miss), 0 = counter_4 clears

    );

end cache_FSM;
