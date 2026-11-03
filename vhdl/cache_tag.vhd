-- Entity: cache_tag
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--

library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity cache_tag is
    port(
        tag_in : in std_logic_vector(1 downto 0);
        en : in std_logic;
        rd_wrn : in std_logic;
        tag_out : out std_logic_vector(1 downto 0)
    );
end cache_tag;

architecture structural of cache_tag is

    component cache_cell
        port(
            wr_data : in std_logic;
            rd_wrn : in std_logic;
            en : in std_logic;
            rd_data : out std_logic
        );
    end component;

    for all : cache_cell use entity work.cache_cell(structural);
begin

    cell0 : cache_cell port map(wr_data => tag_in(0), rd_wrn => rd_wrn, en => en, rd_data => tag_out(0));
    cell1 : cache_cell port map(wr_data => tag_in(1), rd_wrn => rd_wrn, en => en, rd_data => tag_out(1));
end structural;