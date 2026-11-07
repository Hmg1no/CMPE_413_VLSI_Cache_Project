-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:35:01 2026


architecture structural of cache_tag is

    component cache_cell
        port(
            wr_data : in std_logic;
            rd_wrn : in std_logic;
            en : in std_logic;
            rd_data : out std_logic
        );
    end component;

    for all : cache_cell use entity work.cache_cell(structural);
begin

    cell0 : cache_cell port map(wr_data => tag_in(0), rd_wrn => rd_wrn, en => en, rd_data => tag_out(0));
    cell1 : cache_cell port map(wr_data => tag_in(1), rd_wrn => rd_wrn, en => en, rd_data => tag_out(1));
end structural;