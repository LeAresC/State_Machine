# Máquina de Refrigerante — Máquina de Mealy em VHDL

Projeto 2 da disciplina **SSC0108 – Práticas em Sistemas Digitais** (ICMC/USP), implementado na placa **Terasic DE0-CV** (Cyclone V).

Máquina de venda de refrigerantes modelada como **máquina de Mealy**: o saldo é representado apenas por estados, e as saídas são combinacionais, calculadas a partir do estado atual e das entradas. Nenhum registrador guarda dados além do próprio estado.

## Funcionamento

- Aceita moedas de **R$5** e **R$10**.
- Com saldo de **R$25** ou mais, o usuário escolhe **Fanta**, **Coca-Cola** ou **Sprite**.
- Saldo de R$30 → o refrigerante sai junto com **R$5 de troco**.
- Moeda inserida com saldo já suficiente é devolvida (troco).
- **Devolução total** disponível a qualquer momento.
- Prioridade das entradas: devolução > compra > moeda.

Estados: `S0, S5, S10, S15, S20, S25, S30` (saldo em reais).

## Arquivos

| Arquivo | Descrição |
|---|---|
| `Maquina_de_estados.vhd` | Máquina de Mealy (registrador de estado + lógica combinacional de próximo estado e saídas) |
| `Projeto2.vhd` | Top-level: liga a máquina (como `COMPONENT`) aos pinos da placa e decodifica os displays |
| `pinos_DE0_CV.tcl` | Atribuição de pinos da DE0-CV |

## Mapeamento na placa

| Placa | Função |
|---|---|
| `KEY0` | Clock (cada aperto executa uma transição) |
| `KEY1` | Reset |
| `SW0` / `SW1` | Moeda R$5 / R$10 |
| `SW2` / `SW3` / `SW4` | Fanta / Coca-Cola / Sprite |
| `SW5` | Devolução total |
| `HEX1 HEX0` | Saldo (00 a 30) |
| `HEX5` | Refrigerante escolhido (`F`, `C`, `S`) |
| `LEDR0`–`LEDR2` | Fanta / Coca-Cola / Sprite liberado |
| `LEDR3` | Devolução total |
| `LEDR4` | Troco |

Como as saídas são de Mealy, o refrigerante escolhido aparece no display e no LED **assim que a chave é acionada**, antes do clock. Depois de apertar `KEY0`, a máquina volta a `S0`.

## Como compilar (Quartus)

1. Crie um projeto para o dispositivo `5CEBA4F23C7`.
2. Adicione `Maquina_de_estados.vhd` e `Projeto2.vhd`, com `Projeto2` como top-level entity.
3. Em *Tools → Tcl Scripts*, execute `pinos_DE0_CV.tcl`.
4. Compile e grave na placa pelo *Programmer*.

## Autor

Luis Eduardo Aires Coimbra — ICMC/USP
