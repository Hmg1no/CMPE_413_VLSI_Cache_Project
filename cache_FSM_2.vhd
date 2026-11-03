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
        wait_6 : in  std_logic; -- 1 = last cycle of RD_WAIT (RD_WAIT has run 6 cycles, first byte arrives next edge)
        last_byte : in std_logic; -- 1 = byte counter is on the 4th refill byte (count = 11)

    -- CPU outputs
        busy : out std_logic; -- 1 = busy state
        in_latch : out std_logic; -- 1 = latch input from CPU address and data 
        out_latch : out std_logic;  -- 1 = latch output read response to CPU
        out_en : out std_logic; -- 1 = Drive CPU data bus

    -- Memory outputs
        mem_en : out std_logic; -- 1 = Memory enable select 

    -- Cache Control outputs
        mux_sel : out std_logic; -- 1 = memory, 0 = CPU data - Mux selector used to detirmine where data is selected (held through READ_GAP)
        wr_next : out std_logic -- Cache write enable signal for Write hits and Read miss refill (register on the positive edge in chip)

    );

end entity cache_FSM;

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

    component nor_2
        port(
            in1: in std_logic;
            in2: in std_logic;
            out1: out std_logic
        );
    end component;

    for all : dff use entity work.dff(structural);
    for all : inv use entity work.inv(structural);
    for all : and_2 use entity work.and_2(structural);
    for all : and_3 use entity work.and_3(structural);
    for all : or_2 use entity work.or_2(structural);
    for all : or_3 use entity work.or_3(structural);
    for all : nor_2 use entity work.nor_2(structural);

    -- Output States (Q)
    signal q_idle, q_rd, q_rd_hit, q_rd_miss, q_rd_fill, q_rd_wait : std_logic; 
    signal q_rd_gap, q_rd_done, q_wr, q_wr_hit, q_wr_miss: std_logic; 

    -- Next State before reset gating (D)
    signal d_rd, d_rd_hit, d_rd_miss, d_rd_fill, d_rd_wait : std_logic;
    signal d_rd_done, d_wr, d_wr_hit, d_wr_miss: std_logic;

    -- Next State (Nx)
    signal nx_idle, nx_rd, nx_rd_hit, nx_rd_miss, nx_rd_fill, nx_rd_wait : std_logic;
    signal nx_rd_gap, nx_rd_done, nx_wr, nx_wr_hit, nx_wr_miss: std_logic;

    -- Inverted signals
    signal start_n, rd_wr_n, hit_n, wait_6_n, last_byte_n, reset_n: std_logic;

    -- Conditional signals 
    -- idle_hold: In idle state and CPU hasn't initiated a process (q & ~start)
    -- rd_hit: When in a read state and the tag matches
    -- wait_hold: In state where we are waiting for memory to fetch byte but counter hasnt reached 6
    -- wait_done: Last wait cycle, first refill byte arrives on the next edge
    -- next_byte: Leaving a gap with more refill bytes still to come
    -- idle return: When read hit finishes cycle, write hit updates completely, or Write miss occurs this goes high
    signal idle_hold, rd_hit, wait_hold, wait_done, next_byte, idle_return: std_logic; 

    begin
        -- Inverted signals
        i_start: inv port map(in1 => start, out1 => start_n);
        i_rd_wr: inv port map(in1 => rd_wr, out1 => rd_wr_n);
        i_hit: inv port map(in1 => hit, out1 => hit_n);
        i_wait6: inv port map(in1 => wait_6, out1 => wait_6_n);
        i_last: inv port map(in1 => last_byte, out1 => last_byte_n);
        i_reset: inv port map(in1 => reset, out1 => reset_n);


        -- Next State combinations
        -- D_rd = Q_idle & start & rd_wr
        g_d_rd: and_3 port map (in1 => q_idle, in2 => start, in3 => rd_wr, out1 => d_rd);

        -- D_WR = Q_idle &  start & ~(rd_wr)
        g_d_wr: and_3 port map (in1 => q_idle, in2 => start, in3 => rd_wr_n, out1 => d_wr);

        --D_Rd_hit = (Q_Rd & hit) | (Q_rd_done)
        g_rd_hit : and_2 port map (in1 => q_rd, in2 => hit, out1=> rd_hit); 
        g_d_rd_hit : or_2 port map (in1 => rd_hit, in2 => q_rd_done, out1 => d_rd_hit);

        --D_Rd_miss = Q_Rd & ~hit
        g_d_rd_miss : and_2 port map (in1 => q_rd, in2 => hit_n, out1 => d_rd_miss); 

        --D_Rd_wait = Q_Rd_miss | (Q_Rd_wait & ~wait6)
        g_wait_hold : and_2 port map (in1 => q_rd_wait, in2 => wait_6_n, out1 => wait_hold);
        g_d_rd_wait : or_2 port map (in1 => q_rd_miss, in2 => wait_hold, out1 => d_rd_wait);

        --D_Rd_fill = (Q_Rd_wait & wait_6) | (Q_rd_gap & ~last_byte)
        g_wait_done : and_2 port map (in1 => q_rd_wait, in2 => wait_6, out1 => wait_done);
        g_next_byte : and_2 port map (in1 => q_rd_gap, in2 => last_byte_n, out1 => next_byte);
        g_d_rd_fill : or_2 port map (in1 => wait_done, in2 => next_byte, out1 => d_rd_fill);

        --D_Rd_gap = Q_Rd_fill (one cycle between refill bytes, gated directly below)
        
        --D_Rd_done = Q_Rd_gap & last_byte
        g_d_rd_done :  and_2 port map (in1 => q_rd_gap, in2 => last_byte, out1 => d_rd_done);

        --D_Wr_hit = Q_wr & hit
        g_d_wr_hit : and_2 port map (in1 => q_wr, in2 => hit, out1 => d_wr_hit);

        --D_Wr_miss = Q_wr & ~hit
        g_d_wr_miss : and_2 port map (in1 => q_wr, in2 => hit_n, out1 => d_wr_miss);

        --Nx_Idle = reset | (Q_idle & ~start) | Q_rd_hit | Q_wr_hit | or Q_wr_miss 
        g_idle_hold : and_2 port map(in1 => q_idle, in2 => start_n, out1 => idle_hold);
        g_idle_return : or_3 port map(in1 => q_rd_hit, in2 => q_wr_hit, in3 => q_wr_miss, out1 =>idle_return);
        g_Nx_idle : or_3 port map(in1 => reset, in2 => idle_hold, in3 => idle_return, out1 =>Nx_idle);

        -- Reset gating: every state except idle is forced to 0 while reset is high
        g_Nx_rd : and_2 port map (in1 => d_rd, in2 => reset_n, out1 => nx_rd);
        g_Nx_rd_hit : and_2 port map (in1 => d_rd_hit, in2 => reset_n, out1 => nx_rd_hit);
        g_Nx_rd_miss : and_2 port map (in1 => d_rd_miss, in2 => reset_n, out1 => nx_rd_miss);
        g_Nx_rd_wait : and_2 port map (in1 => d_rd_wait, in2 => reset_n, out1 => nx_rd_wait);
        g_Nx_rd_fill : and_2 port map (in1 => d_rd_fill, in2 => reset_n, out1 => nx_rd_fill);
        g_Nx_rd_gap : and_2 port map (in1 => q_rd_fill, in2 => reset_n, out1 => nx_rd_gap);
        g_Nx_rd_done : and_2 port map (in1 => d_rd_done, in2 => reset_n, out1 => nx_rd_done);
        g_Nx_wr : and_2 port map (in1 => d_wr, in2 => reset_n, out1 => nx_wr);
        g_Nx_wr_hit : and_2 port map (in1 => d_wr_hit, in2 => reset_n, out1 => nx_wr_hit);
        g_Nx_wr_miss : and_2 port map (in1 => d_wr_miss, in2 => reset_n, out1 => nx_wr_miss);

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

        --busy = ~(Q_idle | Q_rd_hit), busy drops on the same edge the read data is output
        g_busy : nor_2 port map (in1 => q_idle, in2 => q_rd_hit, out1 => busy);

        --in_latch = Q_idle & start
        g_in_latch : and_2 port map (in1 => q_idle, in2 => start, out1 => in_latch);

        -- out_en = Q_rd_hit (one cycle for both read hit and the end of a read miss)
        out_en <= q_rd_hit;

        --out_latch = Q_rd_hit | Q_rd_done
        g_out_latch : or_2 port map (in1 => q_rd_hit, in2 => q_rd_done, out1 => out_latch);

        -- mem_en = Q_rd_miss
        mem_en <= q_rd_miss; 

        --wr_next = Q_rd_fill | Q_wr_hit
        g_wr_next : or_2 port map (in1 => q_rd_fill, in2 =>q_wr_hit, out1 => wr_next);

        --mux_sel = Q_rd_fill | Q_rd_gap, the write runs into the gap so memory data and the refill address are held through it
        g_mux_sel : or_2 port map (in1 => q_rd_fill, in2 => q_rd_gap, out1 => mux_sel);

end structural ;