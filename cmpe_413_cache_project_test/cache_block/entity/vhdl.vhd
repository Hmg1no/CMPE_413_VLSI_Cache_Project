-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Sun Nov 15 19:25:28 2026


library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity cache_block is
    port(
        wr_data : in std_logic_vector(7 downto 0);
        byte_sel : in std_logic_vector(3 downto 0);
        blk_sel : in std_logic;
        data_rd_wrn : in std_logic;
        tag_in : in std_logic_vector(1 downto 0);
        tag_rd_wrn : in std_logic;
        valid_in : in std_logic;
        valid_rd_wrn : in std_logic;
        rst : in std_logic;
        -- rd_wrn : in std_logic; (input not used)
        r_data : out std_logic_vector(7 downto 0);
        tag_out : out std_logic_vector(1 downto 0);
        valid_out : out std_logic
    );
end cache_block;
