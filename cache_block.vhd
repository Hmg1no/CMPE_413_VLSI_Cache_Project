-- Entity: cache_block
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity cache_block is
    port(
        wr_data : in std_logic_vector(7 downto 0);
        rd_wrn : in std_logic;
        r_data : out std_logic_vector(7 downto 0);
        tag_out : out std_logic_vector(1 downto 0);
        valid : out std_logic;
    );
end cache_block;