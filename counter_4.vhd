--
-- Entity: counter_4
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/30/2026
--
-- 4-bit up counter for read miss timing, built from negative edge dffs.
-- Counts on every falling edge while cnt_en = 1, and clears to 0 on the next
-- falling edge whenever cnt_en = 0 or reset = 1.
--
-- The FSM clears it in RD (the edge before RD_MISS), so during a read miss:
--   cnt 1..7  : waiting on memory (RD_MISS, RD_WAIT)
--   cnt 8..15 : 4 bytes, 2 counts per byte (RD_FILL, RD_GAP), byte offset = cnt(2 downto 1)
--   wait_6 = 1 when cnt = 7  (last RD_WAIT, first byte valid on the next falling edge)
--            and when cnt = 15 (last RD_GAP, 4th byte written)
--

library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity counter_4 is
    port(
        clk : in std_logic;
        reset : in std_logic;
        cnt_en : in std_logic;
        cnt : out std_logic_vector(3 downto 0);
        wait_6 : out std_logic
    );
end counter_4;

architecture structural of counter_4 is

    component dff
        port(
            d : in std_logic;
            clk : in std_logic;
            q : out std_logic;
            qbar : out std_logic
        );
    end component;

    component inv
        port(
            in1 : in std_logic;
            out1 : out std_logic
        );
    end component;

    component and_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;

    component and_3
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            in3 : in std_logic;
            out1 : out std_logic
        );
    end component;

    component xor_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;

    for all : dff use entity work.dff(structural);
    for all : inv use entity work.inv(structural);
    for all : and_2 use entity work.and_2(structural);
    for all : and_3 use entity work.and_3(structural);
    for all : xor_2 use entity work.xor_2(structural);

    signal q, sum, d : std_logic_vector(3 downto 0);
    signal carry2, carry3 : std_logic;
    signal rst_n, run : std_logic;

begin

    -- run = cnt_en & ~reset, every next bit is ANDed with run so the counter clears when not running
    inv_rst: inv port map(in1 => reset, out1 => rst_n);
    and_run: and_2 port map(in1 => cnt_en, in2 => rst_n, out1 => run);

    -- Incrementer: bit 0 toggles every count, bit i toggles when all lower bits are 1
    inv_s0: inv port map(in1 => q(0), out1 => sum(0));
    xor_s1: xor_2 port map(in1 => q(1), in2 => q(0), out1 => sum(1));
    and_c2: and_2 port map(in1 => q(0), in2 => q(1), out1 => carry2);
    xor_s2: xor_2 port map(in1 => q(2), in2 => carry2, out1 => sum(2));
    and_c3: and_2 port map(in1 => carry2, in2 => q(2), out1 => carry3);
    xor_s3: xor_2 port map(in1 => q(3), in2 => carry3, out1 => sum(3));

    and_d0: and_2 port map(in1 => sum(0), in2 => run, out1 => d(0));
    and_d1: and_2 port map(in1 => sum(1), in2 => run, out1 => d(1));
    and_d2: and_2 port map(in1 => sum(2), in2 => run, out1 => d(2));
    and_d3: and_2 port map(in1 => sum(3), in2 => run, out1 => d(3));

    ff0: dff port map(d => d(0), clk => clk, q => q(0), qbar => open);
    ff1: dff port map(d => d(1), clk => clk, q => q(1), qbar => open);
    ff2: dff port map(d => d(2), clk => clk, q => q(2), qbar => open);
    ff3: dff port map(d => d(3), clk => clk, q => q(3), qbar => open);

    cnt <= q;

    -- wait_6 = cnt(2) & cnt(1) & cnt(0), so cnt = 7 or 15 (the FSM state tells which one it is)
    and_wait: and_3 port map(in1 => q(2), in2 => q(1), in3 => q(0), out1 => wait_6);

end structural;
