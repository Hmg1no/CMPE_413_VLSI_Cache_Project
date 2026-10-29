-- Course: CMPE 413 
-- Author: Hazael Magino
-- Design: 2to4 Decoder
-- File : decoder_2to4
-- Description: 2-to-4 decoder with enable. Job is to convert the offset into then a 4 block selection mechanism 

library ieee;
use ieee.std_logic_1164.all; 

entity decoder_2to4 is 

    port(
        dec_sel : in std_logic_vector(1 downto 0); -- 2 bit input 
        enable : in std_logic; -- enable signal from FSM
        y_out : out std_logic_vector(3 downto 0); -- 4-bit output for selected block 

    );
end entity decoder_2to4; 

architecture behavioral of decoder_2to4 is
    
    begin
        process (sel, enable) is 
            begin
            
                --Default
                if (enable = '0') then
                    y_out <= "0000"; -- off state, no selection
                else
                    if(dec_sel = "00") then
                        y_out <= "0001";  -- Block 0 selection
                    elsif(dec_sel = "01") then
                        y_out <= "0010"; -- Block 1 selection
                    elsif(dec_sel = "10") then
                        y_out <= "0100" -- Block 2 selection
                    elsif(dec_sel = "11") then
                        y_out <= "1000"; 
                    else
                        y_out <= "0000" -- error state , unknown value 
                    end if;
                end if;
        end process
end architecture behavioral; 
        




