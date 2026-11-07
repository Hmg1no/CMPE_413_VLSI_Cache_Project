-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Tue Nov  3 11:05:36 2026


architecture structural of cache_cell is

    component Dlatch
        port(
            d : in std_logic;
            clk : in std_logic;
            q : out std_logic;
            qbar : out std_logic
        );
    end component;

    component tx
        port(
            sel : in std_logic;
            selnot : in std_logic;
            input : in std_logic;
            output : out std_logic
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

    for all : Dlatch use entity work.Dlatch(structural);
    for all : tx use entity work.tx(structural);
    for all : inv use entity work.inv(structural);
    for all : and_2 use entity work.and_2(structural);

    signal wr_bar, wr_data_en, latch_out, rd_data_en, rd_data_en_bar : std_logic;

begin

    inv1: inv port map (in1 => rd_wrn, out1 => wr_bar);
    and_wr: and_2 port map(in1 => wr_bar, in2 => en, out1 => wr_data_en);
    and_rd: and_2 port map(in1 => rd_wrn, in2 => en, out1 => rd_data_en);
    dlatch1: Dlatch port map(d => wr_data, clk => wr_data_en, q => latch_out, qbar => open);
    inv2: inv port map(in1 => rd_data_en, out1 => rd_data_en_bar);
    tx1: tx port map(sel => rd_data_en, selnot => rd_data_en_bar, input => latch_out, output => rd_data);

end structural;