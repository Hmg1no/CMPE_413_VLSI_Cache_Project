-- Course: CMPE 413 
-- Author: Hazael Magino
-- Design: Cache Controller FSM
-- File : cache_FSM.vhd
-- Description: This file contains the FSM for the cache controller. It handles the states and transitions for cache operations.
-- It usesa write through with no write allocate policy, operating on the negative clock edges.


use Library ieee  ;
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
        wait_cnt : in  std_logic_vector(3 downto 0); -- refull timing wait counter for memory access

    -- CPU outputs
        busy : out std_logic; -- 1 = busy state
        in_latch : out std_logic; -- 1 = latch input from CPU address and data 
        out_latch : out std_logic;  -- 1 = latch output read response to CPU
        out_en : out std_logic; -- 1 = Drive CPU data bus

    -- Memory outputs
        mem_en : out std_logic; -- 1 = Memory enable select 

    -- Cache Control outputs
        mux_sel : out std_logic; -- 1 = Write enable to write to selected block if write hit
        wr_next : out std_logic -- 1 = CPU data write to selected cache block (write hit)

    );

end entity cache_FSM;

