library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;
use IEEE.std_logic_arith.all;
use STD.textio.all;

entity cache_block_tb is
end cache_block_tb;

architecture test of cache_block_tb is

  component cache_block
    port (
        wr_data : in std_logic_vector(7 downto 0);
        byte_sel : in std_logic_vector(3 downto 0);
        blk_sel : in std_logic;
        data_rd_wrn : in std_logic;
        tag_in : in std_logic_vector(1 downto 0);
        tag_rd_wrn : in std_logic;
        valid_in : in std_logic;
        valid_rd_wrn : in std_logic;
        rst : in std_logic;
        rd_wrn : in std_logic;
        r_data : out std_logic_vector(7 downto 0);
        tag_out : out std_logic_vector(1 downto 0);
        valid_out : out std_logic
    );
  end component;

  for c1 : cache_block use entity work.cache_block(structural);

  signal wr_data, r_data: std_logic_vector(7 downto 0) := "00000000";
  signal byte_sel: std_logic_vector(3 downto 0) := "0000";
  signal tag_in, tag_out: std_logic_vector(1 downto 0) := "00";
  signal blk_sel, data_rd_wrn, tag_rd_wrn, valid_in, valid_rd_wrn, rst, valid_out: std_logic := '0';
  signal clock, clk: std_logic := '0';

  signal clk_count: integer := 0;

  procedure print_output is
    variable out_line: line;
  begin
    write(out_line, string'(" Clock: "));
    write(out_line, clk_count);
    write(out_line, string'(" Reset: "));
    write(out_line, rst);
    write(out_line, string'(" Block Select: "));
    write(out_line, blk_sel);
    write(out_line, string'(" Byte Select: "));
    write(out_line, byte_sel);
    writeline(output, out_line);

    write(out_line, string'(" Data Read/Write: "));
    write(out_line, data_rd_wrn);
    write(out_line, string'(" Write Data: "));
    write(out_line, wr_data);
    write(out_line, string'(" Read Data: "));
    write(out_line, r_data);
    writeline(output, out_line);

    write(out_line, string'(" Tag Read/Write: "));
    write(out_line, tag_rd_wrn);
    write(out_line, string'(" Tag In: "));
    write(out_line, tag_in);
    write(out_line, string'(" Tag Out: "));
    write(out_line, tag_out);
    writeline(output, out_line);

    write(out_line, string'(" Valid Read/Write: "));
    write(out_line, valid_rd_wrn);
    write(out_line, string'(" Valid In: "));
    write(out_line, valid_in);
    write(out_line, string'(" Valid Out: "));
    write(out_line, valid_out);
    writeline(output, out_line);

    write(out_line, string'(" ----------------------------------------------"));
    writeline(output, out_line);
  end print_output;

begin
  clk <= clock;
  c1 : cache_block port map (wr_data => wr_data, byte_sel => byte_sel, blk_sel => blk_sel, data_rd_wrn => data_rd_wrn,
                             tag_in => tag_in, tag_rd_wrn => tag_rd_wrn, valid_in => valid_in, valid_rd_wrn => valid_rd_wrn,
                             rst => rst, rd_wrn => data_rd_wrn, r_data => r_data, tag_out => tag_out, valid_out => valid_out);

  -- Clock Generation
  clking: process
  begin
    clock <= '1', '0' after 5 ns;
    wait for 10 ns;
  end process clking;

  -- Internal Input Generation and Logging
  -- The gates have no delay, so a write is always ended by setting rd_wrn back to 1 on its own (read back),
  -- never in the same step that changes the write data or byte select. Otherwise the latch closes a delta
  -- after the new data reaches it and the old byte takes the new value.
  io_process: process
  begin
    -- Reset with block not selected: valid cell is enabled by rst and cleared to 0
    rst <= '1'; blk_sel <= '0'; byte_sel <= "0000";
    data_rd_wrn <= '1'; tag_rd_wrn <= '1'; valid_rd_wrn <= '0'; valid_in <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read valid after reset: Valid Out = 0
    rst <= '0'; blk_sel <= '1'; valid_rd_wrn <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Write byte 0 = 10101010, tag = 10, valid = 1
    byte_sel <= "0001"; wr_data <= "10101010"; data_rd_wrn <= '0';
    tag_in <= "10"; tag_rd_wrn <= '0';
    valid_in <= '1'; valid_rd_wrn <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read back byte 0, tag and valid: Read Data = 10101010, Tag Out = 10, Valid Out = 1
    data_rd_wrn <= '1'; tag_rd_wrn <= '1'; valid_rd_wrn <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Write byte 1 = 01010101
    byte_sel <= "0010"; wr_data <= "01010101"; data_rd_wrn <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read back byte 1: Read Data = 01010101
    data_rd_wrn <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Write byte 2 = 11110000
    byte_sel <= "0100"; wr_data <= "11110000"; data_rd_wrn <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read back byte 2: Read Data = 11110000
    data_rd_wrn <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Write byte 3 = 00001111
    byte_sel <= "1000"; wr_data <= "00001111"; data_rd_wrn <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read back byte 3: Read Data = 00001111
    data_rd_wrn <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read all 4 bytes again to check the later writes didn't change the earlier bytes
    -- Byte 0: Read Data = 10101010
    byte_sel <= "0001";
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Byte 1: Read Data = 01010101
    byte_sel <= "0010";
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Byte 2: Read Data = 11110000
    byte_sel <= "0100";
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Byte 3: Read Data = 00001111
    byte_sel <= "1000";
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Block not selected: outputs aren't driven, Read Data = ZZZZZZZZ, Tag Out = ZZ, Valid Out = Z
    blk_sel <= '0'; byte_sel <= "0001";
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Write byte 0 = 11111111 with block not selected (should be ignored)
    wr_data <= "11111111"; data_rd_wrn <= '0';
    tag_in <= "01"; tag_rd_wrn <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- End the write first, then select the block
    data_rd_wrn <= '1'; tag_rd_wrn <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read byte 0 with block selected: Read Data = 10101010, Tag Out = 10 (unchanged)
    blk_sel <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- No byte selected: Read Data = ZZZZZZZZ, Tag Out = 10, Valid Out = 1
    byte_sel <= "0000";
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Reset again: valid cleared, data and tag are kept
    blk_sel <= '0'; rst <= '1'; valid_in <= '0'; valid_rd_wrn <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Read after reset: Read Data = 10101010, Tag Out = 10, Valid Out = 0
    rst <= '0'; blk_sel <= '1'; byte_sel <= "0001"; valid_rd_wrn <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    wait;
  end process io_process;

end test;
