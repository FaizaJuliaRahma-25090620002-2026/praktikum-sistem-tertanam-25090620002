library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library work;
use work.bcd7seg_pkg.all;

entity seven_seg_driver is
    generic (
        DIGITS : integer := 4
    );
    port (
        clk     : in  STD_LOGIC;
        data_in : in  STD_LOGIC_VECTOR(15 downto 0);
        seg     : out STD_LOGIC_VECTOR(6 downto 0);
        dp      : out STD_LOGIC;
        an      : out STD_LOGIC_VECTOR(3 downto 0)
    );
end seven_seg_driver;

architecture Behavioral of seven_seg_driver is

    constant REFRESH_COUNT : integer := 100_000;

    signal refresh_counter : integer range 0 to REFRESH_COUNT - 1 := 0;
    signal digit_select    : unsigned(1 downto 0) := "00";
    signal current_digit   : unsigned(3 downto 0);

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if refresh_counter = REFRESH_COUNT - 1 then
                refresh_counter <= 0;
                digit_select <= digit_select + 1;
            else
                refresh_counter <= refresh_counter + 1;
            end if;
        end if;
    end process;

    process(data_in, digit_select)
    begin
        case digit_select is
            when "00" => current_digit <= unsigned(data_in(3 downto 0));
            when "01" => current_digit <= unsigned(data_in(7 downto 4));
            when "10" => current_digit <= unsigned(data_in(11 downto 8));
            when "11" => current_digit <= unsigned(data_in(15 downto 12));
            when others => current_digit <= "0000";
        end case;
    end process;

    seg <= bcd_to_seg(current_digit);
    dp  <= '1';

    process(digit_select)
    begin
        case digit_select is
            when "00" => an <= "1110";
            when "01" => an <= "1101";
            when "10" => an <= "1011";
            when "11" => an <= "0111";
            when others => an <= "1111";
        end case;
    end process;

end Behavioral;