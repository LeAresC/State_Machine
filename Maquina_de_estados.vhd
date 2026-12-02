LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY Maquina_de_estados IS
    PORT (Clock, Reset  : IN  std_logic;  
          Cinco, Dez    : IN  std_logic;
          Fanta, Coca, Sprite, Dev_Tot : IN std_logic;
          Fanta_ret, Coca_ret, Sprite_ret : OUT std_logic;
          Dev_Tot_ret, Troco : OUT std_logic;
          Saldo : OUT integer RANGE 0 TO 30); 
END Maquina_de_estados;

ARCHITECTURE behav OF Maquina_de_estados IS
    TYPE State_type IS (S0, S5, S10, S15, S20, S25, S30);
    SIGNAL Estado, Prox : State_type := S0;
BEGIN

    
    PROCESS (Clock, Reset)
    BEGIN
        IF Reset = '0' THEN
            Estado <= S0;
        ELSIF Clock'EVENT AND Clock = '1'	 THEN
            Estado <= Prox;
        END IF;
    END PROCESS;

    WITH Estado SELECT
        Saldo <= 0  WHEN S0,
                 5  WHEN S5,
                 10 WHEN S10,
                 15 WHEN S15,
                 20 WHEN S20,
                 25 WHEN S25,
                 30 WHEN S30;

    PROCESS (Estado, Cinco, Dez, Fanta, Coca, Sprite, Dev_Tot)
    BEGIN
       
        Prox        <= Estado;
        Fanta_ret   <= '0';
        Coca_ret    <= '0';
        Sprite_ret  <= '0';
        Dev_Tot_ret <= '0';
        Troco       <= '0';

        IF Dev_Tot = '1' THEN
            IF Estado /= S0 THEN
                Dev_Tot_ret <= '1';
            END IF;
            Prox <= S0;

        ELSIF Estado = S25 OR Estado = S30 THEN
            IF Fanta = '1' OR Coca = '1' OR Sprite = '1' THEN
                IF Fanta = '1' THEN
                    Fanta_ret <= '1';
                ELSIF Coca = '1' THEN
                    Coca_ret <= '1';
                ELSE
                    Sprite_ret <= '1';
                END IF;
                IF Estado = S30 THEN
                    Troco <= '1';         
                END IF;
                Prox <= S0;
            ELSIF Cinco = '1' OR Dez = '1' THEN
                Troco <= '1';             
            END IF;

        ELSIF Cinco = '1' THEN
            CASE Estado IS
                WHEN S0     => Prox <= S5;
                WHEN S5     => Prox <= S10;
                WHEN S10    => Prox <= S15;
                WHEN S15    => Prox <= S20;
                WHEN S20    => Prox <= S25;
                WHEN OTHERS => NULL;
            END CASE;

        ELSIF Dez = '1' THEN
            CASE Estado IS
                WHEN S0     => Prox <= S10;
                WHEN S5     => Prox <= S15;
                WHEN S10    => Prox <= S20;
                WHEN S15    => Prox <= S25;
                WHEN S20    => Prox <= S30;
                WHEN OTHERS => NULL;
            END CASE;
        END IF;
    END PROCESS;

END behav;			