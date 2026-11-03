-- Course: CMPE 413 
-- Author: Hazael Magino
-- Design: Cache Controller FSM
-- File : cache_FSM.vhd
-- Description: This file contains the FSM for the cache controller. It handles the states and transitions for cache operations.
-- It uses a write through with no write allocate policy, operating on the negative clock edges.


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

-- Archtectural Definitions 

architecture structural of cache_FSM is

    -- Components
    component dff
        port (
            d: in std_logic;
            clk: in std_logic;
            q : out std_logic;
            qbar: out std_logic
        );
    end component;

    component inv
        port(
            in1: in std_logic;
            out1: out std_logic
        );
    end component;

    component and_2
        port(
            in1: in std_logic;
            in2: in std_logic;
            out1: out std_logic
        );
    end component;

    component and_3
        port(
            in1: in std_logic;
            in2: in std_logic;
            in3: in std_logic;
            out1: out std_logic
        );
    end component;

    component or_2
        port(
            in1: in std_logic;
            in2: in std_logic;
            out1: out std_logic
        );
    end component;

    component or_3
        port(
            in1: in std_logic;
            in2: in std_logic;
            in3: in std_logic;
            out1: out std_logic 
        );
    end component;

    for all : dff use entity work.dff(structural);
    for all : inv use entity work.inv(structural);
    for all : and_2 use entity work.and_2(structural);
    for all : and_3 use entity work.and_3(structural);
    for all : or_2 use entity work.or_2(structural);
    for all : or_3 use entity work.or_3(structural);

    -- Output States (Q)
    signal q_idle: std_logic := '1'; 
    signal q_rd, q_rd_hit, q_rd_miss, q_rd_fill, q_rd_wait : std_logic :='0'; 
    signal q_rd_gap, q_rd_done, q_wr, q_wr_hit, q_wr_miss: std_logic := '0'; 

    -- Next State (Nx)
    signal nx_idle, nx_rd, nx_rd_hit, nx_rd_miss, nx_rd_fill, nx_rd_wait : std_logic := '0';
    signal nx_rd_gap, nx_rd_done, nx_wr, nx_wr_hit, nx_wr_miss: std_logic := '0';

    -- Next State before reset (_r), ANDed with ~reset to get Nx
    signal nx_rd_r, nx_rd_hit_r, nx_rd_miss_r, nx_rd_fill_r, nx_rd_wait_r : std_logic;
    signal nx_rd_gap_r, nx_rd_done_r, nx_wr_r, nx_wr_hit_r, nx_wr_miss_r: std_logic;

    -- Inverted signals
    signal start_n, rd_wr_n, hit_n, wait_6_n, reset_n: std_logic;

    -- Conditional signals
    -- ready: In idle, or in read hit (busy is already low there, so the CPU can start a new request)
    -- idle_hold: Ready and CPU hasn't initiated a process (ready & ~start)
    -- rd_hit: When in a read state and the tag matches
    -- wait_hold: In state where we are waiting for memory to fetch byte but counter hasnt reached 6
    -- wait_exit: Waiting state and the counter says the first memory byte is valid on this edge
    -- gap_loop: Gap state between byte writes and there are still bytes left to write
    -- idle return: When write hit updates completely, or Write miss occurs this goes high
    --              (read hit returns to idle through idle_hold)
    signal ready, idle_hold, rd_hit, wait_hold, wait_exit, gap_loop, idle_return: std_logic;
    signal miss_or_wait, fill_or_gap, fill_wr: std_logic;

    begin
        -- Inverted signals
        i_start: inv port map(in1 => start, out1 => start_n);
        i_rd_wr: inv port map(in1 => rd_wr, out1 => rd_wr_n);
        i_hit: inv port map(in1 => hit, out1 => hit_n);
        i_wait6: inv port map(in1 => wait_6, out1 => wait_6_n);
        i_reset: inv port map(in1 => reset, out1 => reset_n);

        -- ready = Q_idle | Q_rd_hit
        g_ready : or_2 port map (in1 => q_idle, in2 => q_rd_hit, out1 => ready);

        -- Next State combinations
        -- Nx_rd = ready & start & rd_wr
        g_Nx_rd: and_3 port map (in1 => ready, in2 => start, in3 => rd_wr, out1 => nx_rd_r);

        -- Nx_WR = ready &  start & ~(rd_wr)
        g_Nx_wr: and_3 port map (in1 => ready, in2 => start, in3 => rd_wr_n, out1 => nx_wr_r);

        --Nx_Rd_hit = (Q_Rd & hit) | (Q_rd_done)
        g_Nx_hit : and_2 port map (in1 => q_rd, in2 => hit, out1=> rd_hit);
        g_rd_hit : or_2 port map (in1 => rd_hit, in2 => q_rd_done, out1 => nx_rd_hit_r);

        --Nx_Rd_miss = Q_Rd & ~hit
        g_Nx_rd_miss : and_2 port map (in1 => q_rd, in2 => hit_n, out1 => nx_rd_miss_r);

        --Nx_Rd_wait = Q_Rd_miss | (Q_Rd_wait & ~wait6)
        g_wait_hold : and_2 port map (in1 => q_rd_wait, in2 => wait_6_n, out1 => wait_hold);
        g_Nx_rd_wait : or_2 port map (in1 => q_rd_miss, in2 => wait_hold, out1 => nx_rd_wait_r);

        --Nx_Rd_fill = (Q_Rd_wait & wait_6) | (Q_rd_gap & ~wait_6)
        -- RD_FILL writes one byte, RD_GAP waits for the next one, and RD_GAP loops back to RD_FILL
        -- until all 4 bytes are written (memory holds each byte for 2 cycles)
        g_wait_exit : and_2 port map (in1 => q_rd_wait, in2 => wait_6, out1 => wait_exit);
        g_gap_loop : and_2 port map (in1 => q_rd_gap, in2 => wait_6_n, out1 => gap_loop);
        g_Nx_rd_fill : or_2 port map (in1 => wait_exit, in2 => gap_loop, out1 => nx_rd_fill_r);

        --Nx_Rd_gap = Q_Rd_fill
        nx_rd_gap_r <= q_rd_fill;

        --Nx_Rd_done = Q_Rd_gap & wait_6
        g_Nx_rd_done :  and_2 port map (in1 => q_rd_gap, in2 => wait_6, out1 => nx_rd_done_r);

        --Nx_Wr_hit = Q_wr & hit
        g_d_wr_hit : and_2 port map (in1 => q_wr, in2 => hit, out1 => nx_wr_hit_r);

        --Nx_Wr_miss = Q_wr & ~hit
        g_Nx_wr_miss : and_2 port map (in1 => q_wr, in2 => hit_n, out1 => nx_wr_miss_r);

        -- Reset clears every state except idle: Nx = Nx_r & ~reset
        -- (reset only set idle before, so the other states started as U and spread U into idle and busy)
        g_rst_rd : and_2 port map (in1 => nx_rd_r, in2 => reset_n, out1 => nx_rd);
        g_rst_wr : and_2 port map (in1 => nx_wr_r, in2 => reset_n, out1 => nx_wr);
        g_rst_rd_hit : and_2 port map (in1 => nx_rd_hit_r, in2 => reset_n, out1 => nx_rd_hit);
        g_rst_rd_miss : and_2 port map (in1 => nx_rd_miss_r, in2 => reset_n, out1 => nx_rd_miss);
        g_rst_rd_wait : and_2 port map (in1 => nx_rd_wait_r, in2 => reset_n, out1 => nx_rd_wait);
        g_rst_rd_fill : and_2 port map (in1 => nx_rd_fill_r, in2 => reset_n, out1 => nx_rd_fill);
        g_rst_rd_gap : and_2 port map (in1 => nx_rd_gap_r, in2 => reset_n, out1 => nx_rd_gap);
        g_rst_rd_done : and_2 port map (in1 => nx_rd_done_r, in2 => reset_n, out1 => nx_rd_done);
        g_rst_wr_hit : and_2 port map (in1 => nx_wr_hit_r, in2 => reset_n, out1 => nx_wr_hit);
        g_rst_wr_miss : and_2 port map (in1 => nx_wr_miss_r, in2 => reset_n, out1 => nx_wr_miss);

        --Nx_Idle = reset | (ready & ~start) | Q_wr_hit | Q_wr_miss
        g_idle_hold : and_2 port map(in1 => ready, in2 => start_n, out1 => idle_hold);
        g_idle_return : or_2 port map(in1 => q_wr_hit, in2 => q_wr_miss, out1 =>idle_return);
        g_Nx_idle : or_3 port map(in1 => reset, in2 => idle_hold, in3 => idle_return, out1 =>Nx_idle);


        -- State transitions using D-FF 
        ff_idle  : dff port map (d => nx_idle, clk => clk, q => q_idle, qbar => open);
        ff_rd  : dff port map (d => nx_rd, clk => clk, q => q_rd, qbar => open);
        ff_rd_hit : dff port map (d => nx_rd_hit, clk => clk, q => q_rd_hit, qbar => open);
        ff_rd_miss  : dff port map (d => nx_rd_miss, clk => clk, q => q_rd_miss, qbar => open);
        ff_wait  : dff port map (d => nx_rd_wait, clk => clk, q => q_rd_wait, qbar => open);
        ff_fill  : dff port map (d => nx_rd_fill, clk => clk, q => q_rd_fill, qbar => open);
        ff_gap  : dff port map (d => nx_rd_gap, clk => clk, q => q_rd_gap, qbar => open);
        ff_done  : dff port map (d => nx_rd_done, clk => clk, q => q_rd_done, qbar => open);
        ff_wr  : dff port map (d => nx_wr, clk => clk, q => q_wr, qbar => open);
        ff_wr_hit  : dff port map (d => nx_wr_hit, clk => clk, q => q_wr_hit, qbar => open);
        ff_wr_miss  : dff port map (d => nx_wr_miss, clk => clk, q => q_wr_miss, qbar => open);


        -- Control Output Logic

        --busy = ~(Q_idle | Q_rd_hit), low on the edge the read data is output (spec "Read Hit")
        g_busy : inv port map (in1 => ready, out1 => busy);

        --in_latch = ready & start
        g_in_latch : and_2 port map (in1 => ready, in2 => start, out1 => in_latch);

        -- out_en = Q_rd_hit (one cycle, for a read hit and the last cycle of a read miss;
        -- RD_DONE reads the requested byte, then RD_HIT drives it)
        out_en <= q_rd_hit;

        --out_latch = Q_rd | Q_rd_done
        g_out_latch : or_2 port map (in1 => q_rd_hit, in2 => q_rd_done, out1 => out_latch);

        -- mem_en = Q_rd_miss
        mem_en <= q_rd_miss; 

        --wr_next = fill_wr | Q_wr_hit, fill_wr = Q_rd_fill & clk
        -- The refill write is only on while clk is high in RD_FILL, from the positive edge after the data is valid
        -- to the next negative edge. Memory may change data on either edge (falling in chip_test.vhd, rising in
        -- chip_test_stdout_orig.vhd), and each byte is held for 2 cycles, so the data is stable in that half cycle
        -- either way. Holding the write to the next positive edge latched the next byte when memory changed data
        -- on the rising edge.
        -- Q_rd_fill and clk both fall on the negative edge, so the AND can't glitch high at the end of the write
        -- (Q_rd_fill delayed by a dff on the inverted clock fell a delta after clk rose and wrote a glitch).
        -- The byte select (cnt(2:1)) only changes on the negative edge between bytes, outside the write.
        -- Starting the write on the falling edge instead opened the previous byte's cells while the counter
        -- moved the byte select, and wrote the new byte into them.
        g_fill_wr : and_2 port map (in1 => q_rd_fill, in2 => clk, out1 => fill_wr);
        g_wr_next : or_2 port map (in1 => fill_wr, in2 =>q_wr_hit, out1 => wr_next);

        --mux_sel = Q_rd_fill | Q_rd_gap
        -- Stays on through RD_GAP so the write data and byte select don't change on the edge
        -- where the write (Q_rd_fill) turns off
        g_mux_sel : or_2 port map (in1 => q_rd_fill, in2 => q_rd_gap, out1 => fill_or_gap);
        mux_sel <= fill_or_gap;

        --cnt_en = Q_rd_miss | Q_rd_wait | Q_rd_fill | Q_rd_gap
        -- The counter is cleared in RD (the edge before RD_MISS) and counts through the whole refill
        g_miss_or_wait : or_2 port map (in1 => q_rd_miss, in2 => q_rd_wait, out1 => miss_or_wait);
        g_cnt_en : or_2 port map (in1 => miss_or_wait, in2 => fill_or_gap, out1 => cnt_en);

end structural ;

