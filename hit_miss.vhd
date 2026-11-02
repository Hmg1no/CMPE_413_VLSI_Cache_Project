-- Entity: hit_miss
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created: 10/29/2026
--

library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity hit_miss is
    port(
        cpu_tag : in std_logic_vector(1 downto 0);
        cache_tag : in std_logic_vector(1 downto 0);
        valid : in std_logic;
        hit : out std_logic
    );
end hit_miss;

architecture structural of hit_miss is

    component and_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;

    component xnor_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;

    for all : and_2 use entity work.and_2(structural);
    for all : xnor_2 use entity work.xnor_2(structural);

    signal match_0, match_1, tag_match : std_logic;

begin

    xnor0: xnor_2 port map(in1 => cpu_tag(0), in2 => cache_tag(0), out1 => match_0);
    xnor1: xnor_2 port map(in1 => cpu_tag(1), in2 => cache_tag(1), out1 => match_1);
    t_match: and_2 port map(in1 => match_0, in2 => match_1, out1 => tag_match);
    and3: and_2 port map(in1 => valid, in2 => tag_match, out1 => hit);

end structural;