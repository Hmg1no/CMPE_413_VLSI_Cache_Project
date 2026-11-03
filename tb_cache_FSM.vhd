-- File : tb_cache_FSM.vhd
-- Entity : tb_cache_FSM
-- Architecture : testbench
-- Author : Hazael Magino
-- Date : 10/30/2026

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;
use STD.textio.all;

entity tb_cache_FSM is
end tb_cache_FSM;


architecture testbench of tb_cache_FSM is

    component cache_FSM
        port(
            clk: in std_logic;
            reset: in std_logic;
            start: in std_logic;
            rd_wr: in std_logic;
            hit: in std_logic;
            wait_6: in std_logic;
            busy: out std_logic;
            in_latch: out std_logic;
            out_latch: out std_logic;
            out_en: out std_logic;
            mem_en: out std_logic;
            mux_sel: out std_logic;
            wr_next: out std_logic;
            cnt_en: out std_logic
        );
    end component;

    for cf1 : cache_FSM use entity work.cache_FSM(structural);

    -- Default signal values
    signal clock : std_logic := '0';
    signal clk : std_logic := '0';
    signal reset : std_logic := '1'; -- start in active reset to eilimate U
    signal start : std_logic := '0';
    signal rd_wr : std_logic := '0';
    signal hit : std_logic := '0';
    signal wait_6 : std_logic := '0';

    signal busy : std_logic;
    signal in_latch : std_logic;
    signal out_latch : std_logic;
    signal out_en : std_logic;
    signal mem_en : std_logic;
    signal mux_sel : std_logic;
    signal wr_next : std_logic;
    signal cnt_en : std_logic;

    signal clk_count : integer := 0;

	

    procedure print_out is 
        variable out_line : line; 
    begin
        write(out_line, string'("Clock: "));
		write(out_line, clk_count); 
		write(out_line, string'(" | Start: ")); 
		write(out_line, start); 
		write(out_line, string'(" | R/W: ")); 
		write(out_line, rd_wr); 
		write(out_line, string'(" | Hit: ")); 
		write(out_line, hit); 
		write(out_line, string'(" | Wait6 count: ")); 
		write(out_line, wait_6); 
		write(out_line, string'(" | Reset: ")); 
		write(out_line, reset); 
		writeline(output, out_line);

		write(out_line, string'("---->"));
		
		write(out_line, string'(" | Busy: ")); 
		write(out_line, busy); 
		write(out_line, string'(" | MemEn: ")); 
		write(out_line, mem_en); 
		write(out_line, string'(" | MuxSel: ")); 
		write(out_line, mux_sel); 
		write(out_line, string'(" | WrNext: ")); 
		write(out_line, wr_next); 
		write(out_line, string'(" | OutEn: ")); 
		write(out_line, out_en);

		writeline(output, out_line);
	end print_out;

	begin
		clk <= clock;

		cf1: cache_FSM
			port map(
				clk => clk,
				reset => reset,
				start => start, 
				rd_wr => rd_wr,
				hit => hit, 
				wait_6 => wait_6,
				busy => busy, 
				in_latch => in_latch,
				out_latch => out_latch,
				out_en => out_en,
				mem_en => mem_en,
				mux_sel => mux_sel,
				wr_next => wr_next,
				cnt_en => cnt_en
			);
		
	--CLOCK GEN
	clk_run : process
	begin
		clock <= not clock after 5 ns;
		wait for 10 ns;
	end process clk_run; 
		

	io_process : process
		variable c : integer;
		variable banner_line : line;
		begin
			--Reset 
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			write(banner_line, string'("======== INITIALIZATION & RESET========="));
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			writeline(output, banner_line);
			reset <= '1';
			start <= '0';
			rd_wr <= '0';
			hit <= '0';
			wait_6 <= '0';
			wait until falling_edge(clock);
			print_out;
			reset <= '0'; 
		
			--Read Hit (2 cycles)
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			write(banner_line, string'("======== SCENARIO 1: READ HIT ========="));
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			writeline(output, banner_line);
			wait until rising_edge(clock);
			start <= '1';
			rd_wr <= '1';
			hit <= '1';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			wait until rising_edge(clock);
			start <= '0';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			--Write Hit (3 cycles)
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			write(banner_line, string'("======== SCENARIO 2: WRITE HIT ========="));
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			writeline(output, banner_line);
			wait until rising_edge(clock);
			start <= '1';
			rd_wr <= '0';
			hit <= '1';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;
		
			wait until rising_edge(clock);
			start<= '0';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			wait until rising_edge(clock);
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			--Write Miss (3 cycles)
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			write(banner_line, string'("======== SCENARIO 3: WRITE MISS ========="));
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			writeline(output, banner_line);
			wait until rising_edge(clock);
			start <= '1';
			rd_wr <= '0';
			hit <= '0';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			wait until rising_edge(clock);
			start <= '0';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			wait until rising_edge(clock);
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;


			--Read Miss Refill (18 Cycles)
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			write(banner_line, string'("======== SCENARIO 4: READ MISS & REFILL ========="));
			write(banner_line, string'(" "));
			write(banner_line, string'(" "));
			writeline(output, banner_line);
			wait until rising_edge(clock); --10 Cycle
			start <= '1';
			rd_wr <= '1';
			hit <= '0';
			wait_6 <= '0';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			wait until rising_edge(clock); --Memory Enabled (Cycle 11)
			start <= '0';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			for c in 1 to 5 loop -- (Cycles 12-17)
				wait until rising_edge(clock); 
				wait until falling_edge(clock);
				clk_count <= clk_count + 1;
				print_out;
			end loop; 

			wait until rising_edge(clock); -- (Cycle 18)
			wait_6 <= '1';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;
		
			wait until rising_edge(clock); -- (Cycle 19) - byte Capture stage
			wait_6 <= '0';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			for c in 1 to 5 loop -- (Cycles 20-24) RD_Gap for 5 cycles
				wait until rising_edge(clock); 
				wait until falling_edge(clock);
				clk_count <= clk_count + 1;
				print_out;
			end loop; 

			wait until rising_edge(clock); -- (Cycle 25 )- Block refill complete and waiting for rising edge
			wait_6 <= '1';
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;

			wait until rising_edge(clock);
			wait until falling_edge(clock);
			clk_count <= clk_count + 1;
			print_out;
			wait;
		end process io_process;
	end testbench;
			









