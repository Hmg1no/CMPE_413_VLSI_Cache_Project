-- Entity: cache_cell
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
library STD;
library IEEE;
use IEEE.std_logic_1164.all;


entity cache_cell is
    port(
        wr_data : in std_logic;
        rd_wrn : in std_logic;
        en : in std_logic;
        rd_data : out std_logic
    );
end cache_cell;

architecture structural of cache_cell is

    component Dlatch
        port(
            d : in std_logic;
            clk : in std_logic;
            q : out std_logic;
            qbar : out std_logic
        );
    end component;

    