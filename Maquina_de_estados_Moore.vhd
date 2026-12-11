-- Maquina de refrigerante como maquina de MOORE.
-- Mesma interface da versao Mealy (Maquina_de_estados.vhd).
-- Diferenca: as saidas dependem SO do estado. Cada evento de saida
-- (entregar refrigerante, dar troco, devolver tudo) virou um estado proprio.
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY Maquina_de_estados_Moore IS
    PORT (Clock, Reset  : IN  std_logic;
          Cinco, Dez    : IN  std_logic;
          Fanta, Coca, Sprite, Dev_Tot : IN std_logic;
          Fanta_ret, Coca_ret, Sprite_ret : OUT std_logic;
          Dev_Tot_ret, Troco : OUT std_logic;
          Saldo : OUT integer RANGE 0 TO 30);
END Maquina_de_estados_Moore;

ARCHITECTURE behav OF Maquina_de_estados_Moore IS
    -- 7 estados de saldo (iguais ao Mealy)
    -- + S25T, S30T : moeda recusada (troco), saldo mantido
    -- + EF, EC, ES : entrega sem troco (veio de S25)
    -- + EFT, ECT, EST : entrega com troco (veio de S30)
    -- + DEV : devolucao total
    TYPE State_type IS (S0, S5, S10, S15, S20, S25, S30,
                        S25T, S30T,
                        EF, EC, ES, EFT, ECT, EST,
                        DEV);
    SIGNAL Estado, Prox : State_type := S0;
BEGIN

    -- 1) Registrador de estado (identico ao Mealy)
    PROCESS (Clock, Reset)
    BEGIN
        IF Reset = '0' THEN
            Estado <= S0;
        ELSIF Clock'EVENT AND Clock = '1' THEN
            Estado <= Prox;
        END IF;
    END PROCESS;

    -- 2) Logica de proximo estado: depende do estado E das entradas
    PROCESS (Estado, Cinco, Dez, Fanta, Coca, Sprite, Dev_Tot)
        VARIABLE base : State_type;  -- estado de saldo equivalente
    BEGIN
        -- Estados de "evento" se comportam como o estado de saldo correspondente
        CASE Estado IS
            WHEN S25T   => base := S25;
            WHEN S30T   => base := S30;
            WHEN EF | EC | ES | EFT | ECT | EST | DEV => base := S0;
            WHEN OTHERS => base := Estado;
        END CASE;

        Prox <= base;

        IF Dev_Tot = '1' THEN
            IF base /= S0 THEN
                Prox <= DEV;
            ELSE
                Prox <= S0;
            END IF;

        ELSIF base = S25 OR base = S30 THEN
            IF Fanta = '1' THEN
                IF base = S30 THEN Prox <= EFT; ELSE Prox <= EF; END IF;
            ELSIF Coca = '1' THEN
                IF base = S30 THEN Prox <= ECT; ELSE Prox <= EC; END IF;
            ELSIF Sprite = '1' THEN
                IF base = S30 THEN Prox <= EST; ELSE Prox <= ES; END IF;
            ELSIF Cinco = '1' OR Dez = '1' THEN
                IF base = S30 THEN Prox <= S30T; ELSE Prox <= S25T; END IF;
            END IF;

        ELSIF Cinco = '1' THEN
            CASE base IS
                WHEN S0     => Prox <= S5;
                WHEN S5     => Prox <= S10;
                WHEN S10    => Prox <= S15;
                WHEN S15    => Prox <= S20;
                WHEN S20    => Prox <= S25;
                WHEN OTHERS => NULL;
            END CASE;

        ELSIF Dez = '1' THEN
            CASE base IS
                WHEN S0     => Prox <= S10;
                WHEN S5     => Prox <= S15;
                WHEN S10    => Prox <= S20;
                WHEN S15    => Prox <= S25;
                WHEN S20    => Prox <= S30;
                WHEN OTHERS => NULL;
            END CASE;
        END IF;
    END PROCESS;

    -- 3) Logica de saida: depende SO do estado (isso e o que define Moore)
    WITH Estado SELECT
        Saldo <= 5  WHEN S5,
                 10 WHEN S10,
                 15 WHEN S15,
                 20 WHEN S20,
                 25 WHEN S25 | S25T,
                 30 WHEN S30 | S30T,
                 0  WHEN OTHERS;

    Fanta_ret   <= '1' WHEN Estado = EF  OR Estado = EFT ELSE '0';
    Coca_ret    <= '1' WHEN Estado = EC  OR Estado = ECT ELSE '0';
    Sprite_ret  <= '1' WHEN Estado = ES  OR Estado = EST ELSE '0';
    Dev_Tot_ret <= '1' WHEN Estado = DEV ELSE '0';
    Troco       <= '1' WHEN Estado = S25T OR Estado = S30T
                        OR Estado = EFT  OR Estado = ECT OR Estado = EST
                   ELSE '0';
END behav;
