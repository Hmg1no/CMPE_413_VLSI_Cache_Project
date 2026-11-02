library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;
use IEEE.std_logic_arith.all;
use STD.textio.all;

entity cache_cell_tb is
end cache_cell_tb;

architecture test of cache_cell_tb is

  component cache_cell
    port (
        wr_data : in std_logic;
        rd_wrn : in std_logic;
        en : in std_logic;
        rd_data : out std_logic
    );
  end component;

  for c1 : cache_cell use entity work.cache_cell(structural);

  signal wr_data, rd_wrn, en, rd_data: std_logic := '0';
  signal clock, clk: std_logic := '0';
 

  signal clk_count: integer := 0;

  procedure print_output is
    variable out_line: line;
  begin
    write(out_line, string'(" Enabled: "));
    write(out_line, en);
    write(out_line, string'(" Read/Write: "));
    write(out_line, rd_wrn);
    writeline(output, out_line);

    write(out_line, string'(" Write Data: "));
    write(out_line, wr_data);
    write(out_line, string'(" Read Data: "));
    write(out_line, rd_data);
    writeline(output, out_line);

    write(out_line, string'(" ----------------------------------------------"));
    writeline(output, out_line);
  end print_output;

begin
  clk <= clock;
  c1 : cache_cell port map (wr_data, rd_wrn, en, rd_data);

  -- Clock Generation
  clking: process
  begin
    clock <= '1', '0' after 5 ns;
    wait for 10 ns;
  end process clking;

  -- Internal Input Generation and Logging
  io_process: process
  begin
    -- Simulating input values from `chip_in.txt`
    -- Replace each sequence below with patterns derived from the file
    -- CPU signals change on the rising edge. mem_data changes 5 ns later, on the falling edge,
    -- as the spec says memory provides data (and as chip_test.vhd does).
    -- Test 1: Enable 0 outputs should be 0
    en <= '0'; rd_wrn <= '0'; wr_data <= '0';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;
    
    -- Enable 1 write data 1 outputs should be 1
    en <= '1'; rd_wrn <= '0'; wr_data <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

    -- Enable 1 read data outputs should be 1
    en <= '1'; rd_wrn <= '1'; wr_data <= '1';
    clk_count <= clk_count + 1;
    wait for 10 ns;
    print_output;

  end process io_process;

end test;


