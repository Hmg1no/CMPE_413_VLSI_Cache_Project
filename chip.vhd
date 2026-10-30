-- Entity: chip
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--

library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity chip is
    port(
        cpu_add : in std_logic_vector(5 downto 0);
        cpu_data : inout std_logic_vector(7 downto 0);
        cpu_rd_wrn : in std_logic;
        start : in std_logic;
        clk : in std_logic;
        reset : in std_logic;
        mem_data : in std_logic_vector(7 downto 0);
        Vdd : in std_logic;
        Gnd : in std_logic;
        busy : out std_logic;
        mem_en : out std_logic;
        mem_add : out std_logic_vector(5 downto 0)
    );
end chip;

architecture structural of chip is

    component reg
        port(
            d : in std_logic;
            load : in std_logic;
            clk : in std_logic;
            rst_n : in std_logic;
            q : out std_logic
        );
    end component;

    component add_reg
        port(
            addr_d : in std_logic_vector(5 downto 0);
            load : in std_logic;
            clk : in std_logic;
            reset : in std_logic;
            addr_q : out std_logic_vector(5 downto 0)
        );
    end component;

    component data_reg
        port(
            data_d : in std_logic_vector(7 downto 0);
            load : in std_logic;
            clk : in std_logic;
            reset : in std_logic;
            data_q : out std_logic_vector(7 downto 0)
        );
    end component;

    component cache_array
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
    end component;

    component mem_addr_latch
        port(
            addr_d : in std_logic_vector(3 downto 0);
            mem_en : in std_logic;
            gnd : in std_logic;
            addr_q : out std_logic_vector(5 downto 0)
        );
    end component;

    component mux2_8
        port(
            in0 : in std_logic_vector(7 downto 0);
            in1 : in std_logic_vector(7 downto 0);
            sel : in std_logic;
            out1 : out std_logic_vector(7 downto 0)
        );
    end component;

    component cache_FSM
        port(
            clk : in std_logic;
            reset : in std_logic;
            start : in std_logic;
            rd_wr : in std_logic;
            hit : in std_logic;
            wait_6 : in std_logic;
            busy : out std_logic;
            in_latch : out std_logic;
            out_latch : out std_logic;
            out_en : out std_logic;
            mem_en : out std_logic;
            mux_sel : out std_logic;
            wr_next : out std_logic;
            cnt_en : out std_logic
        );
    end component;

    component counter_4
        port(
            clk : in std_logic;
            reset : in std_logic;
            cnt_en : in std_logic;
            cnt : out std_logic_vector(3 downto 0);
            wait_6 : out std_logic
        );
    end component;

    component decoder_2_4
        port(
            dec_sel : in std_logic_vector(1 downto 0);
            enable : in std_logic;
            y_out : out std_logic_vector(3 downto 0)
        );
    end component;

    component hit_miss
        port(
            cpu_tag : in std_logic_vector(1 downto 0);
            cache_tag : in std_logic_vector(1 downto 0);
            valid : in std_logic;
            hit : out std_logic
        );
    end component;

    for all : reg use entity work.reg(structural);
    for all : add_reg use entity work.add_reg(structural);
    for all : data_reg use entity work.data_reg(structural);
    for all : cache_array use entity work.cache_array(structural);
    for all : counter_4 use entity work.counter_4(structural);
    for all : mem_addr_latch use entity work.mem_addr_latch(structural);
    for all : mux2_8 use entity work.mux2_8(structural);
    for all : cache_FSM use entity work.cache_FSM(structural);
    for all : decoder_2_4 use entity work.decoder_2_4(structural);
    for all : hit_miss use entity work.hit_miss(structural);


begin


end structural;