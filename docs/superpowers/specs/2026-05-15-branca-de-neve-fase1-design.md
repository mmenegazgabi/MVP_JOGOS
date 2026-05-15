# Branca de Neve & As Sete Missões — Design da Fase 1 (MVP)

**Data:** 2026-05-15
**Engine:** Godot 4.x
**Escopo:** MVP completo do primeiro nível (todas as mecânicas do PDF aplicadas a uma única fase jogável)

---

## 1. Visão Geral

Plataformer 2D inspirado em Super Mario Bros., onde Branca de Neve precisa atravessar uma fase de floresta para resgatar **Dunga**, o primeiro anão desaparecido. A fase introduz progressivamente todas as mecânicas previstas no PDF original.

### Objetivos do MVP

- Demonstrar o loop de gameplay completo (movimentação, combate, coleta, vitória)
- Validar arquitetura modular reutilizável para futuras fases
- Funcionar com placeholders visuais (arte definitiva é fase posterior)
- Servir de base para os outros 6 níveis previstos

### Condições de sucesso

- Jogador consegue completar a fase do início ao fim
- Todos os 3 tipos de inimigos funcionam conforme especificado
- Todos os 3 power-ups funcionam conforme especificado
- Sistema de pontuação e vida funcional
- Tela de vitória ao tocar Dunga; Game Over ao perder

---

## 2. Stack & Decisões

- **Godot 4.x** (versão estável mais recente)
- **GDScript** (linguagem nativa, mais simples para iniciante)
- **Arquitetura modular:** cada entidade é uma cena reutilizável; o nível é montado via TileMap + instâncias
- **Placeholders visuais:** ColorRect e formas simples em vez de sprites finais
- **Sem áudio no MVP** (pode ser adicionado depois)

---

## 3. Estrutura de Pastas

```
res://
├── scenes/
│   ├── player/
│   │   ├── player.tscn
│   │   └── player.gd
│   ├── enemies/
│   │   ├── squirrel.tscn / .gd
│   │   ├── frog.tscn / .gd
│   │   └── mirror.tscn / .gd
│   ├── items/
│   │   ├── jewel.tscn / .gd
│   │   ├── apple.tscn / .gd
│   │   ├── potion.tscn / .gd
│   │   └── flower.tscn / .gd
│   ├── projectiles/
│   │   └── projectile.tscn / .gd
│   ├── npcs/
│   │   └── dunga.tscn / .gd
│   ├── levels/
│   │   └── level_1.tscn
│   ├── ui/
│   │   ├── hud.tscn / .gd
│   │   ├── game_over.tscn / .gd
│   │   └── victory.tscn / .gd
│   └── main.tscn
├── scripts/
│   └── autoloads/
│       └── game_manager.gd
├── assets/
│   └── placeholders/   (tiles e sprites temporários)
└── project.godot
```

---

## 4. Componentes

### 4.1 Player (Branca de Neve)

- **Nó raiz:** `CharacterBody2D`
- **Filhos:** `Sprite2D` (placeholder), `CollisionShape2D`, `Area2D` (hitbox de ataque), `Timer` (invulnerabilidade)

**Atributos:**
| Parâmetro | Valor |
|---|---|
| `max_health` | 3 |
| `speed` | 200 |
| `jump_velocity` | -400 |
| `gravity` | 980 |
| `invulnerability_time` | 1.0s |

**Estados:** `idle`, `walking`, `jumping`, `falling`, `crouching`, `attacking`, `hurt`, `dead`

**Inputs:**
- `move_left` / `move_right`: movimento horizontal
- `jump`: pulo (apenas se `is_on_floor()`)
- `crouch`: reduz hitbox vertical, impede movimento
- `attack`: ataque corpo-a-corpo (sem flor) ou projétil (com flor)

**Signals emitidos:**
- `health_changed(new_health)`
- `died`
- `power_up_changed(type, time_left)`

### 4.2 Inimigos

#### Esquilo
- Nó raiz: `CharacterBody2D`
- Anda horizontalmente em velocidade constante (~80)
- Vira de direção ao bater em parede OU detectar borda de platô (via RayCast2D apontando pra baixo na frente)
- Derrotado quando player aterrissa em cima (detecta via Area2D no topo)
- Causa dano se tocado por qualquer outro lado

#### Sapo
- Nó raiz: `CharacterBody2D`
- Loop de estados: `idle` (1.5s) → `jump` (impulso parabólico) → pousa → `idle`
- Derrotado quando player aterrissa em cima **enquanto está no chão**
- Pular em cima durante o pulo não funciona

#### Espelho Encantado
- Nó raiz: `StaticBody2D`
- Estático, não anda
- Filho: `Area2D` detector de projéteis
- Ao detectar projétil entrando, instancia um novo projétil em direção oposta e destrói o original
- **Não pode ser derrotado** — apenas evitado
- Causa dano se player tocar

### 4.3 Coletáveis

Cada coletável é um `Area2D` com `Sprite2D` e `CollisionShape2D`. Detecta o player via signal `body_entered`.

| Item | Efeito | Pontuação |
|---|---|---|
| **Joia** | Aumenta score | +1 |
| **Maçã** | Cura 1 coração. Se já estiver no máximo, apenas pontua. | +10 |
| **Poção** | Invulnerabilidade por 8s | +10 |
| **Flor** | Habilita ataque à distância (15s ou até dano) | +10 |

### 4.4 Projétil

- Nó raiz: `Area2D`
- Move em linha reta horizontal (velocidade 400)
- Self-destrói ao colidir com parede ou após 2s
- Causa 1 de dano em inimigo derrotável (Esquilo, Sapo)
- Refletido por Espelho (vira direção, pode acertar player)

### 4.5 Dunga (NPC)

- Nó raiz: `Area2D`
- Estático no final da fase
- Ao detectar player, emite signal `rescued` → ativa tela de vitória

### 4.6 HUD

- Nó raiz: `CanvasLayer`
- Componentes:
  - **HealthBar:** 3 ícones de coração (cheio/vazio)
  - **ScoreLabel:** "Joias: X"
  - **PowerUpIcon:** ícone do power-up ativo + tempo restante

### 4.7 GameManager (Autoload)

Singleton global acessível como `GameManager` em qualquer script.

**Estado:**
- `score: int`
- `current_health: int`
- `active_power_up: PowerUpType` (NONE, POTION, FLOWER)
- `power_up_time_left: float`

**Métodos:**
- `add_score(amount)`
- `take_damage(amount)`
- `heal(amount)`
- `activate_power_up(type, duration)`
- `reset()`
- `game_over()`
- `victory()`

---

## 5. Layout do Nível 1 — Floresta

Estrutura linear esquerda → direita, ~5 segmentos.

| Segmento | Conteúdo | Ensina |
|---|---|---|
| **A — Tutorial** | Chão plano, 2 joias baixas, 1 plataforma de pulo | Andar, pular, coletar |
| **B — 1º inimigo** | 1 Esquilo no chão, plataforma elevada com Maçã, 2 joias | Pular em inimigo |
| **C — Buraco + agachar** | Buraco com plataformas pequenas, passagem baixa (agachar), 1 Esquilo, 3 joias | Perigo, agachar |
| **D — Sapos + Poção** | 2 Sapos, plataformas variadas, Poção, 4 joias | Inimigo que pula, invencibilidade |
| **E — Espelho + Flor + Boss** | Flor visível, 1-2 Espelhos, 1 Esquilo + 1 Sapo, Dunga no fim, 3 joias | Projétil, evitar reflexo, culminância |

**Totais:** ~14 joias, 4 Esquilos, 2 Sapos, 2 Espelhos, 3 power-ups.

**Câmera:** `Camera2D` filha do Player, com limits para não passar do início/fim e smoothing ativado.

---

## 6. Camadas de Colisão

| Layer # | Nome | Quem está nela |
|---|---|---|
| 1 | World | TileMap (chão, plataformas) |
| 2 | Player | Branca de Neve |
| 3 | Enemies | Esquilo, Sapo, Espelho |
| 4 | PlayerHitbox | Hitbox do ataque corpo-a-corpo |
| 5 | Pickups | Joia, Maçã, Poção, Flor, Dunga |
| 6 | Projectiles | Projéteis (ambas direções) |

**Masks (o que cada um detecta):**
- Player: World (anda em cima), Enemies (toma dano), Pickups (coleta), Projectiles (toma dano de refletidos)
- Enemies: World (gravidade/movimento), PlayerHitbox (toma dano), Projectiles (toma dano)
- Projectiles: World (destrói), Enemies, Player

---

## 7. Comunicação entre Nós (Signals)

| Emissor | Signal | Receptor | Efeito |
|---|---|---|---|
| Player | `health_changed` | HUD | Atualiza corações |
| Player | `died` | GameManager | Mostra Game Over |
| Pickup | `collected(type, value)` | GameManager | Soma pontos / ativa power-up |
| Enemy | `defeated` | GameManager | Soma pontos |
| Dunga | `rescued` | GameManager | Mostra Vitória |
| GameManager | `power_up_changed` | HUD | Atualiza ícone |
| GameManager | `score_changed` | HUD | Atualiza label |

---

## 8. Fluxo do Jogo

```
[main.tscn] → [Level 1]
    ├── pegar joia → score++, HUD atualiza
    ├── pegar power-up → ativa efeito, HUD mostra ícone
    ├── pular inimigo derrotável → defeated, score +=5
    ├── tomar dano → vida--, invulnerabilidade 1s, se vida=0 → Game Over
    ├── cair em buraco → morte instantânea → Game Over
    └── tocar Dunga → Vitória

[Game Over] → botão Retry → [Level 1] (reset completo)
[Vitória] → botão Continuar → [Main Menu] (futuro)
```

---

## 9. Input Map

| Ação | Tecla |
|---|---|
| `move_right` | → |
| `move_left` | ← |
| `jump` | Espaço |
| `crouch` | ↓ |
| `attack` | Z |

Definidas no Project Settings → Input Map para permitir rebind futuro.

---

## 10. Placeholders Visuais

| Entidade | Forma / Cor | Tamanho |
|---|---|---|
| Branca de Neve | Retângulo amarelo (saia) + azul (corpete) | 32×48 |
| Esquilo | Retângulo marrom | 24×24 |
| Sapo | Retângulo verde escuro | 28×28 |
| Espelho | Retângulo cinza claro | 24×40 |
| Joia | Losango azul claro | 16×16 |
| Maçã | Círculo vermelho | 20×20 |
| Poção | Retângulo verde claro | 20×20 |
| Flor | Círculo rosa | 20×20 |
| Dunga | Retângulo roxo | 32×40 |
| Projétil | Círculo rosa pequeno | 8×8 |
| Tiles (chão) | Marrom | 32×32 |
| Tiles (plataforma) | Verde | 32×32 |
| Fundo | Azul-esverdeado liso | — |

---

## 11. Ordem de Implementação Sugerida

1. Criar projeto Godot 4.x + configurar Input Map + estrutura de pastas
2. Player: movimentação básica (andar, pular, gravidade)
3. TileMap: chão simples para teste
4. Camera2D anexada ao player (com limits)
5. Player: agachar + ataque corpo-a-corpo
6. GameManager (autoload) + HUD (vida + score)
7. Joia coletável
8. Inimigo Esquilo (movimento + derrotar pulando + dano por contato)
9. Inimigo Sapo (idle/jump cycle + derrotar quando no chão)
10. Power-up Maçã (cura)
11. Power-up Poção (invulnerabilidade temporária)
12. Power-up Flor (habilita projétil) + Projétil
13. Inimigo Espelho (reflete projétil)
14. Nível 1 completo (TileMap montado, todas entidades posicionadas)
15. Dunga + tela de Vitória
16. Tela de Game Over + retry
17. Polimento (transições, ajustes de balanceamento)

---

## 12. Fora do Escopo (MVP)

- Sons e música
- Sprites finais (pixel art)
- Animações detalhadas
- Outros níveis (2-7)
- Menu principal completo (apenas botão "Iniciar")
- Save/load de progresso
- Configurações (volume, controles customizados)
- Suporte a gamepad

Estes itens serão tratados em fases posteriores do projeto.
