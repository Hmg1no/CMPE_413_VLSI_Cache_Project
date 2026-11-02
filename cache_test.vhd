-- Entity: cache_test
-- Architecture : test 
-- Author: Cary Gerhardt
-- Created On: 10/30/2026
--
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;
use IEEE.std_logic_arith.all;
use STD.textio.all;
  
entity cache_test is
  
end cache_test;
  
architecture test of cache_test is

  component cache_array  
    port (
      wr_data : in std_logic_vector(7 downto 0);
      byte_sel : in std_logic_vector(1 downto 0);
      blk_sel : in std_logic_vector(1 downto 0);
      data_rd_wrn : in std_logic;
      tag_in : in std_logic_vector(1 downto 0);
      tag_rd_wrn : in std_logic;
      valid_in : in std_logic;
      valid_rd_wrn : in std_logic;
      rst : in std_logic;
      dec_en : in std_logic;
      r_data : out std_logic_vector(7 downto 0);
      tag_out : out std_logic_vector(1 downto 0);
      valid_out : out std_logic
    );
  end component;


  
  for c1 : cache_array use entity work.cache_array(structural);

  signal wr_data :  std_logic_vector(7 downto 0); --insert from file
  signal byte_sel :  std_logic_vector(1 downto 0); --insert from file
  signal blk_sel :  std_logic_vector(1 downto 0); --insert from file

  signal data_rd_wrn :  std_logic; --insert from file

  signal tag_in :  std_logic_vector(1 downto 0); --insert from file
  signal tag_rd_wrn :  std_logic; --insert from file

  signal valid_in :  std_logic; --insert from file
  signal valid_rd_wrn :  std_logic; --insert from file

  signal rst :  std_logic; --insert from file
  signal dec_en :  std_logic;

  signal r_data :  std_logic_vector(7 downto 0);
  signal tag_out :  std_logic_vector(1 downto 0);
  signal valid_out :  std_logic;

  signal clock : std_logic;
  signal clk : std_logic;

  signal clk_count: integer:=0;

procedure print_output is
   variable out_line: line;

   begin
   write (out_line, string' (" Clock: "));
   write (out_line, clk_count);
   write (out_line, string'(" RESET: "));
   write (out_line, rst);
   writeline(output, out_line);

   write (out_line, string'(" WR DATA: "));
   write (out_line, wr_data);
   write (out_line, string'(" BYTE SEL: "));
   write (out_line, byte_sel);
   write (out_line, string'(" BLK SEL: "));
   write (out_line, blk_sel);
   writeline(output, out_line);

   write (out_line, string' (" DATA RD WR: "));
   write (out_line, data_rd_wrn);
   writeline(output, out_line);

   write (out_line, string'(" TAG IN: "));
   write (out_line, tag_in);
   write (out_line, string'(" TAG RD WR: "));
   write (out_line, tag_rd_wrn);
   writeline(output, out_line);

   write (out_line, string'(" VALID IN: "));
   write (out_line, valid_in);
   write (out_line, string'(" VALID RD WR: "));
   write (out_line, valid_rd_wrn);
   writeline(output, out_line);
      
   write (out_line, string'(" R DATA: "));
   write (out_line, r_data);
   write (out_line, string'(" TAG OUT: "));
   write (out_line, tag_out);
   write (out_line, string'(" VALID: "));
   write (out_line, valid_out);
   writeline(output, out_line);  

   write (out_line, string'(" ----------------------------------------------"));
   writeline(output, out_line);

   
end print_output;



begin

  dec_en <= '1';
  clk <= clock;
  
  c1 : cache_array port map (wr_data => wr_data, byte_sel => byte_sel, blk_sel => blk_sel, data_rd_wrn => data_rd_wrn, tag_in => tag_in, 
                                tag_rd_wrn => tag_rd_wrn, valid_in => valid_in, valid_rd_wrn => valid_rd_wrn, rst => rst, dec_en => dec_en,
                                r_data => r_data, tag_out => tag_out, valid_out => valid_out);   

  clking : process
  begin
    clock<= '1', '0' after 5 ns;
    wait for 10 ns;
  end process clking;
  
  io_process: process

    file infile  : text is in "./cache_in.txt";
    variable out_line: line;
    variable buf: line;
    variable value: std_logic_vector(7 downto 0);
    variable value0: std_logic_vector(1 downto 0);
    variable value1: std_logic;
    
  begin

    while not (endfile(infile)) loop

      readline(infile, buf);
      read(buf, value);
      wr_data <= value;

      readline(infile, buf);
      read(buf, value0);
      byte_sel <= value0;

      readline(infile, buf);
      read(buf, value0);
      blk_sel <= value0;

      readline(infile, buf);
      read(buf, value1);
      data_rd_wrn <= value1;      

      readline(infile, buf);
      read(buf, value0);
      tag_in <= value0;

      readline(infile, buf);
      read(buf, value1);
      tag_rd_wrn <= value1;

      readline(infile, buf);
      read(buf, value1);
      valid_in <= value1;

      readline(infile, buf);
      read(buf, value1);
      valid_rd_wrn <= value1;

      readline(infile, buf);
      read(buf, value1);
      rst <= value1; 
      
      wait until falling_edge(clock);
      
      clk_count <= clk_count+1;

      print_output;

    end loop;
    wait;
      
  end process io_process;


end test;
