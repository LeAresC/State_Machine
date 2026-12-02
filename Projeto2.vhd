LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY Projeto2 IS
    PORT (KEY  : IN  std_logic_vector(3 DOWNTO 0);
          SW   : IN  std_logic_vector(9 DOWNTO 0);
          LEDR : OUT std_logic_vector(9 DOWNTO 0);
          HEX0, HEX1, HEX2, HEX3, HEX4, HEX5 : OUT std_logic_vector(6 DOWNTO 0));
END Projeto2;

ARCHITECTURE estrutura OF Projeto2 IS
    CONSTANT D0     : std_logic_vector(6 DOWNTO 0) := "1000000";
    CONSTANT D1     : std_logic_vector(6 DOWNTO 0) := "1111001";
    CONSTANT D2     : std_logic_vector(6 DOWNTO 0) := "0100100";
    CONSTANT D3     : std_logic_vector(6 DOWNTO 0) := "0110000";
    CONSTANT D5     : std_logic_vector(6 DOWNTO 0) := "0010010";
    CONSTANT LETRA_F: std_logic_vector(6 DOWNTO 0) := "0001110";
    CONSTANT LETRA_C: std_logic_vector(6 DOWNTO 0) := "1000110";
    CONSTANT LETRA_S: std_logic_vector(6 DOWNTO 0) := "0010010";

    COMPONENT Maquina_de_estados IS
        PORT (Clock, Reset  : IN  std_logic;
              Cinco, Dez    : IN  std_logic;
              Fanta, Coca, Sprite, Dev_Tot : IN std_logic;
              Fanta_ret, Coca_ret, Sprite_ret : OUT std_logic;
              Dev_Tot_ret, Troco : OUT std_logic;
              Saldo : OUT integer RANGE 0 TO 30);
    END COMPONENT;

    SIGNAL clk : std_logic;
    SIGNAL f, c, s, dev, tr : std_logic;
    SIGNAL saldo : integer RANGE 0 TO 30;
BEGIN
    clk <= NOT KEY(0);

    maquina : Maquina_de_estados
        PORT MAP (Clock => clk,   Reset => KEY(1),
                  Cinco => SW(0), Dez => SW(1),
                  Fanta => SW(2), Coca => SW(3), Sprite => SW(4), Dev_Tot => SW(5),
                  Fanta_ret => f, Coca_ret => c, Sprite_ret => s,
                  Dev_Tot_ret => dev, Troco => tr,
                  Saldo => saldo);

    LEDR(0) <= f;
    LEDR(1) <= c;
    LEDR(2) <= s;
    LEDR(3) <= dev;
    LEDR(4) <= tr;
    LEDR(9 DOWNTO 5) <= (OTHERS => '0');

  
    WITH saldo SELECT
        HEX1 <= D0 WHEN 0 | 5,
                D1 WHEN 10 | 15,
                D2 WHEN 20 | 25,
                D3 WHEN 30,
                "1111111" WHEN OTHERS;

    WITH saldo SELECT
        HEX0 <= D5 WHEN 5 | 15 | 25,
                D0 WHEN OTHERS;

    
    HEX5 <= LETRA_F WHEN f = '1' ELSE
            LETRA_C WHEN c = '1' ELSE
            LETRA_S WHEN s = '1' ELSE
            "1111111";

    HEX2 <= "1111111";
    HEX3 <= "1111111";
    HEX4 <= "1111111";
END estrutura;