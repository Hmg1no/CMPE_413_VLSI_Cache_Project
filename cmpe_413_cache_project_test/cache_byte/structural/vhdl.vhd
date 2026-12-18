-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:33:18 2026


architecture structural of cache_byte is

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
    cell0: cache_cell port map(wr_data => data_in(0), rd_wrn => rd_wrn, en => en, rd_data => data_out(0));
    cell1: cache_cell port map(wr_data => data_in(1), rd_wrn => rd_wrn, en => en, rd_data => data_out(1));
    cell2: cache_cell port map(wr_data => data_in(2), rd_wrn => rd_wrn, en => en, rd_data => data_out(2));
    cell3: cache_cell port map(wr_data => data_in(3), rd_wrn => rd_wrn, en => en, rd_data => data_out(3));
    cell4: cache_cell port map(wr_data => data_in(4), rd_wrn => rd_wrn, en => en, rd_data => data_out(4));
    cell5: cache_cell port map(wr_data => data_in(5), rd_wrn => rd_wrn, en => en, rd_data => data_out(5));  
    cell6: cache_cell port map(wr_data => data_in(6), rd_wrn => rd_wrn, en => en, rd_data => data_out(6));
    cell7: cache_cell port map(wr_data => data_in(7), rd_wrn => rd_wrn, en => en, rd_data => data_out(7));
end structural;
