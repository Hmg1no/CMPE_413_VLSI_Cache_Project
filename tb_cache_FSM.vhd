-- File : tb_cache_FSM.vhd
-- Entity : tb_cache_FSM
-- Architecture : testbench
-- Author : Hazael Magino
-- Date : 10/30/2026

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio
use STD.textio.all;

entity tb_cache_FSM is
end entity tb_cache_FSM;


architecture testbench of tb_cache_FSM is

    component cache_FSM
        port(
            clk: in std_logic;
            reset: in std_logic;
            start: in std_logic;
            rd_wr: in std_logic;
            hit: in std_logic;
            wait_6: in std_logic;
            busy: out std_logic;
            in_latch: out std_logic;
            out_latch: out std_logic;
            out_en: out std_logic;
            mem_en: out std_logic;
            mux_sel: out std_logic;
            wr_next: out std_logic
        );
    end component;

    for uut : cache_FSM use entity work.cache_FSM(structural);

    -- Default signal values
    signal clk : std_logic := '0';
    signal reset : std_logic := '0';
    signal start : std_logic := '0';
    signal rd_wr : std_logic := '0';
    signal hit : std_logic := '0';
    signal wait_6 : std_logic := '0';

    signal busy : std_logic;
    signal in_latch : std_logic;
    signal out_latch : std_logic;
    signal out_en : std_logic;
    signal mem_en : std_logic;
    signal mux_sel : std_logic;
    signal wr_next : std_logic;

    constant clk_p : time