-- Top-level para o video: Mealy e Moore rodando LADO A LADO na DE0-CV,
-- com as mesmas entradas e o mesmo clock (KEY0).
--
--   Entradas (iguais ao Projeto 2):
--     KEY0 = clock, KEY1 = reset
--     SW0/SW1 = moeda R$5/R$10, SW2/SW3/SW4 = Fanta/Coca/Sprite, SW5 = devolucao
--
--   Saidas:
--     MEALY: LEDR0..4 (Fanta, Coca, Sprite, Devolucao, Troco), HEX5 = refri, HEX1 HEX0 = saldo
--     MOORE: LEDR5..9 (Fanta, Coca, Sprite, Devolucao, Troco), HEX4 = refri, HEX3 HEX2 = saldo
--
-- O que mostrar: ligue SW2 com saldo 25 -> LEDR0 (Mealy) acende NA HORA;
-- aperte KEY0 -> LEDR0 apaga e LEDR5 (Moore) acende, um clock depois.
-- Usa o mesmo pinos_DE0_CV.tcl.
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY Projeto3_Comparacao IS
    PORT (KEY  : IN  std_logic_vector(3 DOWNTO 0);
          SW   : IN  std_logic_vector(9 DOWNTO 0);
          LEDR : OUT std_logic_vector(9 DOWNTO 0);
          HEX0, HEX1, HEX2, HEX3, HEX4, HEX5 : OUT std_logic_vector(6 DOWNTO 0));
END Projeto3_Comparacao;

ARCHITECTURE estrutura OF Projeto3_Comparacao IS
    CONSTANT D0      : std_logic_vector(6 DOWNTO 0) := "1000000";
    CONSTANT D1      : std_logic_vector(6 DOWNTO 0) := "1111001";
    CONSTANT D2      : std_logic_vector(6 DOWNTO 0) := "0100100";
    CONSTANT D3      : std_logic_vector(6 DOWNTO 0) := "0110000";
    CONSTANT D5      : std_logic_vector(6 DOWNTO 0) := "0010010";
    CONSTANT LETRA_F : std_logic_vector(6 DOWNTO 0) := "0001110";
    CONSTANT LETRA_C : std_logic_vector(6 DOWNTO 0) := "1000110";
    CONSTANT LETRA_S : std_logic_vector(6 DOWNTO 0) := "0010010";
    CONSTANT APAGADO : std_logic_vector(6 DOWNTO 0) := "1111111";

    COMPONENT Maquina_de_estados IS
        PORT (Clock, Reset  : IN  std_logic;
              Cinco, Dez    : IN  std_logic;
              Fanta, Coca, Sprite, Dev_Tot : IN std_logic;
              Fanta_ret, Coca_ret, Sprite_ret : OUT std_logic;
              Dev_Tot_ret, Troco : OUT std_logic;
              Saldo : OUT integer RANGE 0 TO 30);
    END COMPONENT;

    COMPONENT Maquina_de_estados_Moore IS
        PORT (Clock, Reset  : IN  std_logic;
              Cinco, Dez    : IN  std_logic;
              Fanta, Coca, Sprite, Dev_Tot : IN std_logic;
              Fanta_ret, Coca_ret, Sprite_ret : OUT std_logic;
              Dev_Tot_ret, Troco : OUT std_logic;
              Saldo : OUT integer RANGE 0 TO 30);
    END COMPONENT;

    FUNCTION dezena (v : integer) RETURN std_logic_vector IS
    BEGIN
        CASE v IS
            WHEN 0 | 5   => RETURN D0;
            WHEN 10 | 15 => RETURN D1;
            WHEN 20 | 25 => RETURN D2;
            WHEN 30      => RETURN D3;
            WHEN OTHERS  => RETURN APAGADO;
        END CASE;
    END FUNCTION;

    FUNCTION unidade (v : integer) RETURN std_logic_vector IS
    BEGIN
        CASE v IS
            WHEN 5 | 15 | 25 => RETURN D5;
            WHEN OTHERS      => RETURN D0;
        END CASE;
    END FUNCTION;

    FUNCTION letra (f, c, s : std_logic) RETURN std_logic_vector IS
    BEGIN
        IF f = '1' THEN RETURN LETRA_F;
        ELSIF c = '1' THEN RETURN LETRA_C;
        ELSIF s = '1' THEN RETURN LETRA_S;
        ELSE RETURN APAGADO;
        END IF;
    END FUNCTION;

    SIGNAL clk : std_logic;
    SIGNAL f1, c1, s1, dev1, tr1 : std_logic;  -- Mealy
    SIGNAL f2, c2, s2, dev2, tr2 : std_logic;  -- Moore
    SIGNAL saldo1, saldo2 : integer RANGE 0 TO 30;
BEGIN
    clk <= NOT KEY(0);

    mealy : Maquina_de_estados
        PORT MAP (Clock => clk, Reset => KEY(1),
                  Cinco => SW(0), Dez => SW(1),
                  Fanta => SW(2), Coca => SW(3), Sprite => SW(4), Dev_Tot => SW(5),
                  Fanta_ret => f1, Coca_ret => c1, Sprite_ret => s1,
                  Dev_Tot_ret => dev1, Troco => tr1, Saldo => saldo1);

    moore : Maquina_de_estados_Moore
        PORT MAP (Clock => clk, Reset => KEY(1),
                  Cinco => SW(0), Dez => SW(1),
                  Fanta => SW(2), Coca => SW(3), Sprite => SW(4), Dev_Tot => SW(5),
                  Fanta_ret => f2, Coca_ret => c2, Sprite_ret => s2,
                  Dev_Tot_ret => dev2, Troco => tr2, Saldo => saldo2);

    LEDR(4 DOWNTO 0) <= tr1 & dev1 & s1 & c1 & f1;
    LEDR(9 DOWNTO 5) <= tr2 & dev2 & s2 & c2 & f2;

    HEX1 <= dezena(saldo1);
    HEX0 <= unidade(saldo1);
    HEX3 <= dezena(saldo2);
    HEX2 <= unidade(saldo2);
    HEX5 <= letra(f1, c1, s1);
    HEX4 <= letra(f2, c2, s2);
END estrutura;
