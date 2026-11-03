-- Course: CMPE 413 
-- Author: Hazael Magino
-- Design: Data mux
-- File : data_mux.vhd
-- Description: This file contains the behavioral code for the mux that handles selection of either
-- CPU data or if it is memory refill data. The output will be 1 byte of data out of the 4 bytes accounting for the offset

use library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_mux is
    port(

    --Control signals
    mux_sel : in std_logic; -- This comes from the FSM: 0 = CPU , 1 = Mem data
    offset : in std_logic_vector(1 downto 0); -- CPU address [1:0]

    --Input data 
    cpu_data_in: in std_logic_vector(7 downto 0); -- Data from CPU for write hits 
    mem_data_in: in std_logic_vector(7 downto 0); -- Data from mem for read refill

    --Cache memory input 
    cache_data_in: in std_logic_vector(7 downto 0); -- Selected byte to write into cache

    block_data_in: in std_logic_vector(31 downto 0); --Full 4-byte block read from cache

    -- CPU data to read
    cpu_data_out: out std_logic_vector(7 downto 0); --Selected byte sent back to CPU
    );

end entity data_mux;

architecture behavioral of data_mux is
    
    -- Input Mux: Here we choose between wehther a (Write Hit - CPU) or a mem refill byte (read miss)

    begin
        if(mux_sel = '1') then
            cache_data_in <= mem_data_in;
        else
            cache_data_in <= cpu_data_in;
        end if;
    
    end process;

    -- Output Byte from Mux
    
    process (block_data_in, offset) is

        begin
            if(offset = "00") then
                cpu_data_out <= block_data_in(7 downto 0); --Byte 0 sent to output
            elsif (offset = "01") then
                cpu_data_out <= block_data_in(15 downto 8); --Byte 1 sent to output
            elsif (offset = "10") then
                cpu_data_out <= block_data_in(23 downto 16); --Byte 2 sent to output
            elsif (offset = "11") then
                cpu_data_out <= block_data_in(31 downto 24); -- Byte 3 sent to output 
            else
                cpu_data_out <= "00000000"; -- Error state (should never be the case) useful for debugging
            end if;
    end process; 
end architecture behavioral;  
                




