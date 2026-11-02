--
-- Entity: reg
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
--

library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity reg is
    port(

        d : in std_logic;
        load : in std_logic;
        clk : in std_logic;
        rst_n : in std_logic;
        q : out std_logic

    );

end reg;

architecture structural of reg is

    component dff
        port(
            d: in std_logic;
            clk: in std_logic;
            q: out std_logic;
            qbar: out std_logic
        );
    end component;

    component mux_2_1
        port(
            in0: in std_logic;
            in1: in std_logic;
            sel: in std_logic;
            out1: out std_logic
        );
    end component;

    component inv
        port(
            in1: in std_logic;
            out1: out std_logic
        );
    end component;

    component and_2
        port(
            in1: in std_logic;
            in2: in std_logic;
            out1: out std_logic
        );
    end component;

    for all: dff use entity work.dff(structural);
    for all: mux_2_1 use entity work.mux_2_1(structural);
    for all: inv use entity work.inv(structural);
    for all: and_2 use entity work.and_2(structural);

signal mux_out, and_out ,q_int : std_logic;

begin

    mux1: mux_2_1 port map(in0 => q_int, in1 => d, sel => load, out1 => mux_out);
    and1: and_2 port map(in1 => mux_out, in2 => rst_n, out1 => and_out);
    dff1: dff port map(d => and_out, clk => clk, q => q_int, qbar => open);
    q <= q_int;

end structural;