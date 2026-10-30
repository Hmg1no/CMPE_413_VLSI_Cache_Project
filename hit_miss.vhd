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

    component and2
        port(
            in0 : in std_logic;
            in1 : in std_logic;
            out1 : out std_logic
        );
    end component;

    for all : and2 use entity work.and2(structural);

    signal match_0, match_1, tag_match : std_logic;

begin

    and0: and2 port map(in0 => cpu_tag(0), in1 => cache_tag(0), out1 => match_0);
    and1: and2 port map(in0 => cpu_tag(1), in1 => cache_tag(1), out1 => match_1);
    t_match: and2 port map(in0 => match_0, in1 => match_1, out1 => tag_match);
    and3: and2 port map(in0 => valid, in1 => tag_match, out1 => hit);

end structural;