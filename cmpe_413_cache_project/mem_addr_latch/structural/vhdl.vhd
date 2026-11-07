-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:26:02 2026


architecture structural of mem_addr_latch is

    component inv
        port(
            in1: in std_logic;
            out1: out std_logic
        );
    end component;

    component tx
        port(
            sel: in std_logic;
            selnot: in std_logic;
            input: in std_logic;
            output: out std_logic
        );
    end component;

    for all : inv use entity work.inv(structural);
    for all : tx use entity work.tx(structural);

    signal mem_en_not : std_logic;

begin

    inv0: inv port map(in1 => mem_en, out1 => mem_en_not);
        
    tx0: tx port map(sel => mem_en, selnot => mem_en_not, input => gnd, output => addr_q(0));
    tx1: tx port map(sel => mem_en, selnot => mem_en_not, input => gnd, output => addr_q(1));
    tx2: tx port map(sel => mem_en, selnot => mem_en_not, input => addr_d(0), output => addr_q(2));
    tx3: tx port map(sel => mem_en, selnot => mem_en_not, input => addr_d(1), output => addr_q(3));
    tx4: tx port map(sel => mem_en, selnot => mem_en_not, input => addr_d(2), output => addr_q(4));
    tx5: tx port map(sel => mem_en, selnot => mem_en_not, input => addr_d(3), output => addr_q(5));

end structural;