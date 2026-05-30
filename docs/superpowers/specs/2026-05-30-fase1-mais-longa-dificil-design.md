# Fase 1 — Mais longa e mais difícil

**Data:** 2026-05-30
**Jogo:** Branca de Neve - As Sete Missões (Godot 4.6)
**Cena alvo:** `scenes/main.tscn` + entidades existentes

## Objetivo

Esticar a Fase 1 de ~9.500px para ~14.300px (+50%) e aumentar a dificuldade,
inserindo 3 segmentos novos entre o checkpoint atual e a arena do boss, que é
empurrada para o novo final. A dificuldade vem de **layout** (vãos maiores,
densidade de inimigos/hazards, combinação de perigos) e de **economia de
recursos** (checkpoints espaçados, menos itens de cura), sem criar scripts
novos de entidade.

## Princípios de design

- **Reusar entidades existentes:** esquilo, sapo, espinho (Spikes), falling
  platform, mirror. Nenhum script novo de inimigo/hazard.
- **Dificuldade por layout, não por constantes globais:** evitar alterar
  `SPEED`/`GRAVITY`/timers compartilhados (afetariam o tutorial inicial).
  A intensidade vem de posicionamento e densidade.
- **Tutorial inicial permanece leve** de propósito; a curva sobe ao longo da fase.

## Estado atual (referência)

Mapa atual ~9.500px, `Camera2D.limit_right = 9500` (em `scenes/player/player.tscn`).
Backgrounds repetem a cada 600px (escala 0.41133338 x 0.6407407, textura `15_bg`).

Segmentos atuais:
- Tutorial (0–1.000): chão, plataformas, maçã, joias
- Ilhas (1.000–2.600): plataformas flutuantes, poção, esquilos, sapo
- Espinhos (3.200–4.224): 6 espinhos em pares + esquilos
- Plataformas que caem (4.650–6.100): 5 falling platforms
- Checkpoint + flor (6.800–7.200): checkpoint, joias, 2 sapos, Flower2
- Arena do Boss (7.600–9.300): 2 espelhos, flor-respawn, gate → Dunga (9.450)

Floors atuais (StaticBody2D, `position` / `size`):
- Floor1: x=700, size 1500 (≈ -50..1450)
- Floor2: x=2400, size 1400 (≈ 1700..3100)
- Floor3: x=3700, size 1600 (≈ 2900..4500)
- Floor4: x=7000, size 500 (≈ 6750..7250)
- Floor5: x=8500, size 2000 (≈ 7500..9500) — chão da arena do boss

## Novos segmentos (7.500 → 12.200)

Posições são alvos aproximados; o tuning fino acontece na implementação.

### G — Corredor dos Espinhos (7.500–9.000)
- Chão corrido (estender/novo StaticBody) cobrindo ~7.400–8.600.
- 4 clusters de espinhos (Spikes) intercalados ao longo do corredor.
- 2 esquilos patrulhando.
- Termina num vão (~8.600–9.000) que exige pulo para o segmento H.
- Eixos de dificuldade: hazards + inimigos.

### H — Abismo das Quedas (9.000–10.700)
- 5 falling platforms sobre um abismo (sem chão embaixo).
- Espinhos nas bordas de pouso entre as plataformas.
- 2 sapos atrapalhando o timing dos pulos.
- Eixos de dificuldade: plataforma apertada + hazards.

### I — Gauntlet (10.700–12.200)
- Plataformas pequenas e espaçadas (StaticBody pequenos) sobre vão.
- 2 sapos + 1 esquilo, sem chão de segurança contínuo.
- Termina numa borda com **Checkpoint 2** logo antes do boss.
- Eixos de dificuldade: plataforma apertada + inimigos.

## Arena do Boss e final (12.200–14.300)

Mover o conjunto da arena para o novo final:
- Floor da arena (atual Floor5) reposicionado para ~12.200–14.200.
- MirrorL e MirrorR reposicionados (~12.800 / ~13.600).
- FlowerRespawn reposicionada (~12.400).
- Gate reposicionado (~14.000).
- Dunga em ~14.150.

## Intensificar segmentos existentes

- Ilhas: +2 esquilos e +1 sapo.
- Corredor de espinhos existente: +1 par de espinhos.

## Economia de recursos (margem de erro)

- **Checkpoints:** manter o de ~6.800 e adicionar Checkpoint 2 em ~12.000
  (logo antes do boss). Total = 2, bem espaçados (~5.000px entre eles).
- **Itens:** remover Flower2 (atual em 7.100) para reduzir cura na metade
  final. Manter poção/flor iniciais e a FlowerRespawn da arena.

## Mudanças técnicas de suporte

- `scenes/player/player.tscn`: `Camera2D.limit_right` 9.500 → ~14.300.
- Estender/duplicar chão e plataformas para cobrir 7.500–14.200.
- Adicionar ~8 backgrounds (Sprite2D, espaçados 600px) de ~9.700 a ~14.300,
  seguindo o padrão existente (mesma textura/escala).

## Fora de escopo

- Novos tipos de inimigo ou hazard.
- Alteração de constantes globais de movimento/física das entidades.
- Mudanças no boss/mirrors além de reposicionamento.
- Refatorações não relacionadas.

## Critérios de sucesso

- Fase jogável do início (x=50) ao fim (Dunga em ~14.150) sem travar a câmera
  antes do fim nem softlocks.
- Comprimento ~14.300px (+50%).
- 3 segmentos novos presentes e atravessáveis com os 4 eixos de dificuldade
  aplicados (mais inimigos, mais hazards, plataforma apertada, menos margem).
- 2 checkpoints funcionais; respawn correto em cada um.
- Boss arena e Dunga funcionam no novo final como antes.
