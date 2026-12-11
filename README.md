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
| `Maquina_de_estados_Moore.vhd` | Mesma máquina convertida para **Moore** (mesma interface da versão Mealy) |
| `Projeto3_Comparacao.vhd` | Top-level que roda Mealy e Moore lado a lado na placa, com as mesmas entradas |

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

## Versão Moore

Em `Maquina_de_estados_Moore.vhd` a mesma máquina foi convertida para **Moore**: as saídas dependem apenas do estado. Cada evento de saída que na versão Mealy ficava numa transição virou um estado próprio, e a máquina passou de 7 para **16 estados**:

| Estados | Saída |
|---|---|
| `S0` … `S30` | Saldo (iguais à versão Mealy) |
| `S25T`, `S30T` | Moeda recusada → troco (saldo mantido) |
| `EF`, `EC`, `ES` | Entrega de Fanta / Coca-Cola / Sprite (vindo de S25) |
| `EFT`, `ECT`, `EST` | Entrega + troco (vindo de S30) |
| `DEV` | Devolução total |

Os estados de evento duram um ciclo: no clock seguinte, entregas e `DEV` se comportam como `S0`, e `S25T`/`S30T` como `S25`/`S30`. Consequência: a saída da Moore é a saída da Mealy **atrasada um clock**, mas não depende das entradas entre bordas (sem glitches vindos das chaves). Isso foi verificado em simulação no GHDL com 200 mil ciclos de entradas aleatórias.

### Comparação na placa (`Projeto3_Comparacao.vhd`)

As duas máquinas recebem as mesmas chaves e o mesmo clock (`KEY0`):

| Placa | Mealy | Moore |
|---|---|---|
| LEDs (Fanta, Coca, Sprite, Devolução, Troco) | `LEDR0`–`LEDR4` | `LEDR5`–`LEDR9` |
| Refrigerante escolhido | `HEX5` | `HEX4` |
| Saldo | `HEX1 HEX0` | `HEX3 HEX2` |

Exemplo: com saldo 25, ligar `SW2` acende `LEDR0` (Mealy) na hora; ao apertar `KEY0`, `LEDR0` apaga e `LEDR5` (Moore) acende. Para compilar, adicione os três `.vhd` ao projeto com `Projeto3_Comparacao` como top-level e use o mesmo `pinos_DE0_CV.tcl`.

## Como compilar (Quartus)

1. Crie um projeto para o dispositivo `5CEBA4F23C7`.
2. Adicione `Maquina_de_estados.vhd` e `Projeto2.vhd`, com `Projeto2` como top-level entity.
3. Em *Tools → Tcl Scripts*, execute `pinos_DE0_CV.tcl`.
4. Compile e grave na placa pelo *Programmer*.

## Autor

Luis Eduardo Aires Coimbra — ICMC/USP
