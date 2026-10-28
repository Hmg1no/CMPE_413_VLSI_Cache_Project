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
        wait_cnt : in  std_logic_vector(3 downto 0); -- refill timing wait counter for memory access

    -- CPU outputs
        busy : out std_logic; -- 1 = busy state
        in_latch : out std_logic; -- 1 = latch input from CPU address and data 
        out_latch : out std_logic;  -- 1 = latch output read response to CPU
        out_en : out std_logic; -- 1 = Drive CPU data bus

    -- Memory outputs
        mem_en : out std_logic; -- 1 = Memory enable select 

    -- Cache Control outputs
        mux_sel : out std_logic; -- 1 = memory 0 = CPU data - Mux selector for where data is selected 
        wr_next : out std_logic -- Cache write enable signal for Write hits and Read miss refill (READ_FILL & READ_GAP)

    );

end entity cache_FSM;

-- Archtectural Definitions 

architecture behavioral of cache_FSM is

    -- STATE DEFINITIONS
    type state_type is(
    IDLE, -- Waiting for CPU request
    RD, -- Read request from CPU & latch inputs given
    READ_HIT, -- Drive data to output register for CPU to read (2 cycles)
    READ_MISS, -- Assert memory enable to start a request from memory 
    READ_WAIT, -- Wait for memory to respond (6 cycles)
    READ_FILL, -- Latch data from memory to cache block (1 cycle)
    READ_GAP, -- Wait interval for memory to finish writing to cache block (1 cycle)
    READ_DONE, -- Final state to drive data to CPU 
    WR, -- Write request from CPU & latch inputs given
    WRITE_HIT, -- Update cache line and mmemory 
    WRITE_MISS -- Update memory only (write through, no write allocate)
    );

    -- State Signals
    signal state, next_state: state_type; 

begin

    -- State Register 
    -- Neg-edge clock for falling edge trigger actions

    process (clk, reset) is
        begin
            if (reset = '1') then
                state <= IDLE;
            elsif (falling_edge(clk)) then 
                state <= next_state; 
            end if;
    end process; 


    process (state, start, rd_wr, hit, wait_cnt) is
        begin
            -- Default (prevent inferred latch)
            next_state <= state; 

            case state is

                when IDLE =>
                if (start = '1') then
                    if (rd_wr = '1') then
                        next_state <= RD;
                    else
                        next_state <= WR;
                    end if;
                else
                    next_state <= IDLE;
                end if;
        
    -- READ PATH -- 

                when READ =>
                    if(hit = '1') then
                        next_state <= READ_HIT;
                    else
                        next_state <= READ_MISS;
                    end if;

                when READ_HIT => 
                    next_state <= IDLE;

                when RD_MISS =>
                    next_state <= READ_WAIT; 
                
                when READ_WAIT =>
                    if( wait_cnt = "0110") then
                        next_state <= READ_FILL;
                    else
                        next_state <= READ_WAIT; 
                    end if; 
                
                when READ_FILL =>
                    next_state <= READ_GAP; 
                
                when READ_GAP => 
                    if( wait_cnt = "0110") then
                        next_state <= READ_DONE;
                    else
                        next_state <= READ_GAP; 
                    end if;
                
                when READ_DONE =>
                    next_state <= READ_HIT;
                
    -- WRITE PATH -- 
                when WRITE =>
                    if (hit = '1') then
                        next_state <= WRITE_HIT;
                    else
                        next_state <= WRITE_MISS; 
                    end if;
                
                when WRITE_HIT =>
                    next_state <= IDLE;

                when WRITE_MISS =>
                    next_state <= IDLE;
                
            end case;
    end process; 

    -- Output Logic -- 

    process (state) is
        begin
        
            -- Default initializations to prevent inferred latches 

            busy <= '1'; --assume active unless otherwise stated
            in_latch <= '0';
            out_latch <= '0';
            out_en <= '0';
            mem_en <= '0';
            wr_next <= '0';
            mux_sel <= '0'; 

            case state is -- State driven outputs based on current state
                when IDLE =>
                    busy <= '0';
                    out_en <= '0';
                
                when READ =>
                    in_latch <= '1';

                when READ_HIT =>
                    busy <= '0';
                    out_en <= '1'; 
                    out_latch <= '1';
                
                when READ_MISS =>
                    mem_en <= '1';
                
                when READ_FILL =>
                    wr_next <= '1';
                    mux_sel <= '1';
                
                when READ_DONE =>
                    out_latch <= '1';
                
                when WRITE =>
                    in_latch <= '1';
                
                when WRITE_HIT =>
                    busy <= '0';
                    wr_next <= '1';
                    mux_sel <= '0';
                    

                when WRITE_MISS =>
                    busy <= '0';
                    wr_next <= '0';
                    mux_sel <= '0';
                    
                
                when others => 
                    null; -- READ_WAIT & READ_GAP states have nothing to change; state changes handle logic in accordance of FSM
            
            end case;
    end process;
end architecture behavioral;





