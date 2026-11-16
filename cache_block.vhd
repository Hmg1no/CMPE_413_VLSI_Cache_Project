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

architecture structural of cache_block is

    component cache_byte
        port(
            data_in : in std_logic_vector(7 downto 0);
            en : in std_logic;
            rd_wrn : in std_logic;
            data_out : out std_logic_vector(7 downto 0)
        );
    end component;

    component cache_tag
        port(
            tag_in : in std_logic_vector(1 downto 0);
            en : in std_logic;
            rd_wrn : in std_logic;
            tag_out : out std_logic_vector(1 downto 0)
        );
    end component;

    component cache_cell
        port(
            wr_data : in std_logic;
            rd_wrn : in std_logic;
            en : in std_logic;
            rd_data : out std_logic
        );
    end component;

    component and_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;

    component or_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;

    for all : cache_byte use entity work.cache_byte(structural);
    for all : cache_tag use entity work.cache_tag(structural);
    for all : cache_cell use entity work.cache_cell(structural);
    for all : and_2 use entity work.and_2(structural);
    for all : or_2 use entity work.or_2(structural);

    signal byte_en : std_logic_vector(3 downto 0);
    signal valid_en : std_logic;

begin

    en_byte_0: and_2 port map(in1 => blk_sel, in2 => byte_sel(0), out1 => byte_en(0));
    en_byte_1: and_2 port map(in1 => blk_sel, in2 => byte_sel(1), out1 => byte_en(1));
    en_byte_2: and_2 port map(in1 => blk_sel, in2 => byte_sel(2), out1 => byte_en(2));
    en_byte_3: and_2 port map(in1 => blk_sel, in2 => byte_sel(3), out1 => byte_en(3));

    byte0: cache_byte port map(data_in => wr_data, en => byte_en(0), rd_wrn => data_rd_wrn, data_out => r_data(7 downto 0));
    byte1: cache_byte port map(data_in => wr_data, en => byte_en(1), rd_wrn => data_rd_wrn, data_out => r_data(7 downto 0));
    byte2: cache_byte port map(data_in => wr_data, en => byte_en(2), rd_wrn => data_rd_wrn, data_out => r_data(7 downto 0));
    byte3: cache_byte port map(data_in => wr_data, en => byte_en(3), rd_wrn => data_rd_wrn, data_out => r_data(7 downto 0));

    tag_blk: cache_tag port map(tag_in => tag_in, en => blk_sel, rd_wrn => tag_rd_wrn, tag_out => tag_out);

    or1: or_2 port map(in1 => blk_sel, in2 => rst, out1 => valid_en); --Enable valid cell when block is selected or reset is high
    valid_blk: cache_cell port map(wr_data => valid_in, rd_wrn => valid_rd_wrn, en => valid_en, rd_data => valid_out);


end structural;