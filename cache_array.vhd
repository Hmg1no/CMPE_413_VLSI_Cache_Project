-- Entity: cache_array
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/30/2026
--

library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity cache_array is
    port(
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
end cache_array;

architecture structural of cache_array is

    component cache_block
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
    end component;

    component decoder_2_4
        port(
            dec_sel : in std_logic_vector(1 downto 0);
            enable : in std_logic;
            y_out : out std_logic_vector(3 downto 0)
        );
    end component;

    for all : cache_block use entity work.cache_block(structural);
    for all : decoder_2_4 use entity work.decoder_2_4(structural);

    signal byte_dec_out : std_logic_vector(3 downto 0);
    signal blk_dec_out : std_logic_vector(3 downto 0);

begin

    blk_dec: decoder_2_4 port map(dec_sel => blk_sel, enable => dec_en, y_out => blk_dec_out);
    byte_dec: decoder_2_4 port map(dec_sel => byte_sel, enable => dec_en, y_out => byte_dec_out);

    blk0: cache_block port map(wr_data => wr_data, byte_sel => byte_dec_out, blk_sel => blk_dec_out(0), data_rd_wrn => data_rd_wrn, tag_in => tag_in, 
                                tag_rd_wrn => tag_rd_wrn, valid_in => valid_in, valid_rd_wrn => valid_rd_wrn, rst => rst, rd_wrn => data_rd_wrn, 
                                r_data => r_data, tag_out => tag_out, valid_out => valid_out);

    blk1: cache_block port map(wr_data => wr_data, byte_sel => byte_dec_out, blk_sel => blk_dec_out(1), data_rd_wrn => data_rd_wrn, tag_in => tag_in, 
                                tag_rd_wrn => tag_rd_wrn, valid_in => valid_in, valid_rd_wrn => valid_rd_wrn, rst => rst, rd_wrn => data_rd_wrn, 
                                r_data => r_data, tag_out => tag_out, valid_out => valid_out);    

    blk2: cache_block port map(wr_data => wr_data, byte_sel => byte_dec_out, blk_sel => blk_dec_out(2), data_rd_wrn => data_rd_wrn, tag_in => tag_in, 
                                tag_rd_wrn => tag_rd_wrn, valid_in => valid_in, valid_rd_wrn => valid_rd_wrn, rst => rst, rd_wrn => data_rd_wrn, 
                                r_data => r_data, tag_out => tag_out, valid_out => valid_out);

    blk3: cache_block port map(wr_data => wr_data, byte_sel => byte_dec_out, blk_sel => blk_dec_out(3), data_rd_wrn => data_rd_wrn, tag_in => tag_in, 
                                tag_rd_wrn => tag_rd_wrn, valid_in => valid_in, valid_rd_wrn => valid_rd_wrn, rst => rst, rd_wrn => data_rd_wrn, 
                                r_data => r_data, tag_out => tag_out, valid_out => valid_out);


end structural;