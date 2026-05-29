# Fase 1 — Mais Longa e Mais Difícil

**Data:** 2026-05-29
**Engine:** Godot 4.6
**Base:** estende [2026-05-15-branca-de-neve-fase1-design.md](2026-05-15-branca-de-neve-fase1-design.md)
**Escopo:** expandir a Fase 1 atual (~30-40s de corrida, 5 segmentos) para uma fase completa de ~2 min com rampa de dificuldade progressiva e boss fight contra o Espelho.

---

## 1. Visão Geral

A Fase 1 atual cumpre o papel de tutorial — todas as mecânicas são apresentadas em ~3000px de mapa. O resultado é um nível que se zera em menos de 1 minuto sem desafio real.

Esta revisão estende a fase para ~9500px (~2 min de jogo) mantendo a estrutura segmentada didática, adicionando 3 segmentos novos de dificuldade crescente, um checkpoint no meio, e um boss fight contra 2 Espelhos no fim que aproveita a mecânica de reflexão de projétil já parcialmente implementada.

### Objetivos

- Triplicar o tempo de jogo da fase (~40s → ~2 min)
- Introduzir progressão de dificuldade real (rampa)
- Restaurar a mecânica de reflexão do Espelho (prevista no spec original, nunca completada)
- Adicionar checkpoint para tornar viável uma fase mais longa
- Reusar 100% dos inimigos existentes (esquilo, sapo, espelho) — sem novos tipos de inimigo

### Condições de sucesso

- Player consegue completar a fase em ~2 min em uma corrida limpa
- Cada segmento novo (D, E, G) sente diferente do anterior
- Os 2 Espelhos no boss morrem por projétil refletido (não por ataque direto)
- Morte recupera no checkpoint, não no começo
- Não há softlock possível (player sem flor no boss tem rota de recuperação)

### Fora de escopo

- Novos tipos de inimigo (esquilo/sapo/espelho são suficientes)
- Sprites finais (placeholders atuais ficam)
- Som, música, animação detalhada
- Fases 2-7
- Menu principal, save persistente, gamepad
- Mudança de tileset / background temático (mesmo background.jpg pelo mapa todo)

---

## 2. Estrutura de 7 Segmentos

Mapa total: ~9500px de largura. Player começa em x=50, Dunga em x=9450.

| Seg | x-range | Conteúdo | Novidade |
|---|---|---|---|
| **A** Tutorial | 0–1000 | Plataforma tutorial + 3 joias | (atual, sem mudança) |
| **B** 1º esquilo | 1000–1700 | Maçã alta, 2 esquilos, ilhas no buraco | (atual, sem mudança) |
| **C** Sapos + buraco | 1700–2900 | Ceiling pra agachar, 1 sapo, poção, pedestal | (atual, sem mudança) |
| **D** Espinhos 🆕 | 2900–4500 | 6 espinhos no chão entre 2 esquilos. Player precisa pular cada conjunto sem cair em cima. Sem power-up. | Espinhos como hazard passivo |
| **E** Plataformas que caem 🆕 | 4500–6500 | 5 plataformas suspensas sobre buraco mortal; caem 0.5s depois que player pisa. 2 sapos no fim. | Falling platforms |
| **F** Checkpoint + Flor 🆕 | 6500–7500 | Trecho calmo: checkpoint + flor + 2 joias. Respiro antes do boss. | Checkpoint |
| **G** Boss arena 🆕 | 7500–9500 | Flor de backup + 2 espelhos face-a-face + gate + Dunga | Boss fight |

**Quantidades novas vs atual:**

| Elemento | Atual | Novo |
|---|---|---|
| Joias | 10 | ~16 (10 atuais + ~6 nos segmentos novos) |
| Esquilos | 2 | 4 (2 atuais + 2 em D) |
| Sapos | 1 | 3 (1 atual + 2 em E) |
| Espelhos | 1 (invisível) | 2 (ambos ativos na arena G) |
| Power-ups | 3 | 5 (maçã, poção, flor F, flor backup G, e flor G respawna) |
| Checkpoint | 0 | 1 (em F) |
| Espinhos | 0 | ~6 (D) |
| Plataformas que caem | 0 | ~5 (E) |

---

## 3. Entidades Novas

### 3.1 Espinhos — `scenes/hazards/spikes.tscn`

- Nó raiz: `Area2D`
- Filhos: `Sprite2D` (placeholder cinza/branco triangular), `CollisionShape2D` (16×8, perfil baixo)
- Layer 3 (Enemies), Mask 2 (Player)
- `body_entered(body)` → se `body.is_in_group("player")` → `body.take_damage(1)`
- Persistente — não some após contato. Player com poção (invuln) passa por cima sem dano.

**Posicionamento em D:** ~6 instâncias agrupadas em 3 conjuntos de 2 espinhos, com gaps de ~80px entre conjuntos. Player precisa pular cada conjunto.

### 3.2 Plataforma que cai — `scenes/hazards/falling_platform.tscn`

- Nó raiz: `StaticBody2D`
- Filhos:
  - `Sprite2D` (placeholder marrom, igual outras plataformas)
  - `CollisionShape2D` (60×14, plataforma fina)
  - `Area2D` no topo com colliders ligeiramente maiores (60×8) — detecta player pisando
  - `Timer` (one-shot, wait_time=0.5)
- Lógica:
  ```gdscript
  var original_position: Vector2
  var has_triggered: bool = false

  func _ready():
      original_position = position
      detect_area.body_entered.connect(_on_player_stepped)
      timer.timeout.connect(_fall)

  func _on_player_stepped(body):
      if has_triggered or not body.is_in_group("player"): return
      has_triggered = true
      _start_shake()
      timer.start()

  func _fall():
      collision_shape.disabled = true
      var tween = create_tween()
      tween.tween_property(self, "position:y", original_position.y + 300, 0.6)
      tween.tween_interval(2.0)
      tween.tween_callback(_reset)

  func _reset():
      position = original_position
      collision_shape.disabled = false
      has_triggered = false
  ```
- Shake visual durante os 0.5s pra dar aviso (tween em sprite.position.x ±2px loop).

**Posicionamento em E:** 5 plataformas sobre buraco mortal (chão removido entre x=4500 e x=6500). Espaçamento ~250px — exige pulo entre cada, e player não pode parar em cima.

### 3.3 Checkpoint — `scenes/checkpoint.tscn`

- Nó raiz: `Area2D`
- Filhos: `Sprite2D` (placeholder: bandeira amarela vertical 16×32), `CollisionShape2D` (16×40)
- Layer 5 (Pickups), Mask 2 (Player)
- Lógica:
  ```gdscript
  var is_active: bool = false

  func _ready():
      body_entered.connect(_on_player)

  func _on_player(body):
      if is_active or not body.is_in_group("player"): return
      is_active = true
      GameManager.set_checkpoint(global_position)
      monitoring = false
      # tween muda cor: amarelo → verde
      var tween = create_tween()
      tween.tween_property(sprite, "modulate", Color(0.4, 1.0, 0.4), 0.3)
  ```

### 3.4 Boss Gate — `scenes/boss_gate.gd` (script anexado ao gate na arena G)

- Nó raiz: `StaticBody2D` (invisível ou semi-transparente)
- Filho: `CollisionShape2D` (40×200, parede vertical em x=9300)
- Layer 1 (World), Mask vazia
- Lógica:
  ```gdscript
  extends StaticBody2D
  var mirrors_alive: int = 2

  func _ready():
      add_to_group("boss_gate")

  func on_mirror_dead():
      mirrors_alive -= 1
      if mirrors_alive <= 0:
          queue_free()
  ```

---

## 4. Modificações em Entidades Existentes

### 4.1 `scenes/enemies/mirror.gd`

Atual: apenas dano por contato, invencível.

Novo: vira destrutível por projétil refletido.

```gdscript
extends StaticBody2D

const MAX_HP: int = 3

@onready var body_area: Area2D = $BodyArea
@onready var reflect_area: Area2D = $ReflectArea
@onready var sprite: Sprite2D = $Sprite2D

var current_hp: int = MAX_HP
var is_dead: bool = false

func _ready() -> void:
    body_area.body_entered.connect(_on_body_hit)
    reflect_area.add_to_group("mirror")

func _on_body_hit(body: Node2D) -> void:
    if is_dead: return
    if body.is_in_group("player"):
        body.take_damage(1)

func take_hit() -> void:
    if is_dead: return
    current_hp -= 1
    _flash()
    if current_hp <= 0:
        _die()

func _flash() -> void:
    var tween: Tween = create_tween()
    tween.tween_property(sprite, "modulate", Color.WHITE * 2.0, 0.05)
    tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)

func _die() -> void:
    is_dead = true
    body_area.monitoring = false
    reflect_area.monitoring = false
    var tween: Tween = create_tween()
    tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
    tween.tween_callback(_notify_gate)
    tween.tween_callback(queue_free)

func _notify_gate() -> void:
    get_tree().call_group("boss_gate", "on_mirror_dead")
```

### 4.2 `scenes/projectiles/projectile.gd`

Atual: linha 30-32 reflete projétil ao bater em `reflect_area` (group `"mirror"`), troca `damage_source` pra `"mirror"`. Mas não há código que CAUSA dano em outro espelho.

Novo: projétil já refletido (`damage_source == "mirror"`) que bate em outro reflect_area causa hit no espelho dono e morre.

```gdscript
func _on_area_entered(area: Area2D) -> void:
    if not area.is_in_group("mirror"):
        return
    if damage_source == "player":
        direction *= -1
        damage_source = "mirror"
    elif damage_source == "mirror":
        var mirror: Node = area.get_parent()
        if mirror.has_method("take_hit"):
            mirror.take_hit()
        queue_free()
```

### 4.3 `scripts/autoloads/game_manager.gd`

Adicionar checkpoint + `respawn()`:

```gdscript
var checkpoint_position: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false

func set_checkpoint(pos: Vector2) -> void:
    checkpoint_position = pos
    has_checkpoint = true

func respawn() -> void:
    # chamado pelo Retry após game_over quando há checkpoint
    current_health = MAX_HEALTH
    active_power_up = PowerUpType.NONE
    power_up_time_left = 0.0
    health_changed.emit(current_health)
    power_up_changed.emit(PowerUpType.NONE, 0.0)
    # NÃO zera score nem checkpoint
```

Ajustar `reset()` (full restart) pra também zerar checkpoint:

```gdscript
func reset() -> void:
    score = 0
    current_health = MAX_HEALTH
    active_power_up = PowerUpType.NONE
    power_up_time_left = 0.0
    has_checkpoint = false
    checkpoint_position = Vector2.ZERO
    score_changed.emit(score)
    health_changed.emit(current_health)
    power_up_changed.emit(PowerUpType.NONE, 0.0)
```

Ajustar constante de balance:
```gdscript
const POTION_DURATION: float = 5.0   # era 8.0
```

### 4.4 `scenes/ui/game_over.gd`

No clique do botão Retry: se `GameManager.has_checkpoint`, chama `respawn()` em vez de `reset()`. Em ambos os casos, recarrega a cena.

### 4.5 `scenes/main.tscn` — recarga com checkpoint

Player tem `position = Vector2(50, 280)` hardcoded como filho de Main. Na recarga, antes ou depois do `_ready` do player, verificar `GameManager.has_checkpoint` e mover.

Opção mais limpa: anexar script ao Main (atualmente não tem) que faz isso no `_ready`:

```gdscript
extends Node2D

@onready var player: CharacterBody2D = $Player

func _ready() -> void:
    if GameManager.has_checkpoint:
        player.global_position = GameManager.checkpoint_position
```

### 4.6 Camera

`player.tscn` precisa ter `Camera2D` (filha do player) com `limit_right` atualizado de ~3100 para ~9500. Se ainda não tem Camera2D, criar.

---

## 5. Flor Respawnante (anti-softlock)

A flor da arena G tem que respawnar pra evitar softlock: se player perde a flor de F (sapo em E), perde a flor backup de G, morre, vai pro checkpoint sem flor → não consegue matar boss → loop infinito de morte.

Opção escolhida: subclasse de `flower.gd` ou flag opcional `respawns: bool` na flor padrão.

Implementação mais simples (no `flower.gd`):

```gdscript
@export var respawn_time: float = 0.0  # 0 = não respawna

func _on_body_entered(body):
    if not body.is_in_group("player"): return
    GameManager.activate_power_up(GameManager.PowerUpType.FLOWER)
    GameManager.add_score(10)
    if respawn_time > 0.0:
        # esconde e respawna
        sprite.visible = false
        collision_shape.disabled = true
        await get_tree().create_timer(respawn_time).timeout
        sprite.visible = true
        collision_shape.disabled = false
    else:
        queue_free()
```

Flor de G recebe `respawn_time = 5.0` no inspector. Flor de F mantém 0 (consume uma vez).

---

## 6. Arena do Boss — Layout Detalhado

```
y=200  [Mirror_L]              [Mirror_R]
       face direita            face esquerda

y=290  [Flor_resp]    ←------ projétil ------→     [Gate]    [Dunga]
       ___________________________________________________________
       x=7600       x=8100              x=8900    x=9300   x=9450
```

- **Floor da arena:** x=7500 a x=9500, sem buracos
- **Mirror_L** em x=8100 y=200, sprite refletor virado pra direita
- **Mirror_R** em x=8900 y=200, sprite refletor virado pra esquerda
- **Reflect_area de cada espelho:** Y ≈ 290 (altura do projétil quando player atira em pé na floor)
- **Flor_resp** (flor respawnante 5s) em x=7600 y=290
- **Gate** invisível em x=9300, 40×200 vertical
- **Dunga** em x=9450 y=295

**Por que essa altura:** player atira de `global_position` (centro do sprite, ~y=290 quando em pé na floor). Projétil voa horizontalmente em y=290 e não tem gravidade — Y é fixa a partir do tiro. Mirrors com reflect_area centrado em y=290 garantem que o projétil bate.

O projétil refletido volta em y=290. Pra esquivar:
- **Agachar:** player.gd troca `CollisionStanding` por `CollisionCrouch` (menor, deslocado pra baixo). Se `CollisionCrouch` não chega em y=290, projétil passa por cima.
- **Pular:** player.position.y cai pra ~y=200 no pico do pulo — projétil em y=290 passa por baixo.

Geometria exata dos colliders (tamanho de CollisionCrouch, altura do projétil sprite) precisa ser confirmada/ajustada no playtest. Se agachar não funcionar pra esquivar, isso é um bug de balance, não de design — basta ajustar offset de CollisionCrouch ou aumentar reflect_area pra forçar o jump.

**Sequência (player entra pela esquerda, fica entre os 2 mirrors):**
1. Player entra, pega flor da arena se necessário.
2. Atira pra direita → projétil voa em y=290 → bate no reflect_area de Mirror_R (x≈8900) → `damage_source` vira `"mirror"`, direção inverte pra esquerda.
3. Projétil refletido atravessa a arena em y=290 → bate no reflect_area de Mirror_L (x≈8100) → como `damage_source == "mirror"`, chama `Mirror_L.take_hit()` + `queue_free()`.
4. Player tinha que ter agachado ou pulado em algum ponto do trânsito do projétil pra não comer hit.
5. Repete pro outro lado (atira pra esquerda → bate Mirror_L → reflete pra direita → mata Mirror_R). 3 hits cada → 6 ciclos no total.
6. Ambos morrem → gate `queue_free()` → caminho livre até Dunga.

**Tempo estimado de boss bem jogado:** ~30-45s.

---

## 7. Background e Floor Extras

Atual `main.tscn` tem `Background2`/`3`/`4`/`5` cobrindo até x≈3100. Adicionar:
- `Background6` em x=3700
- `Background7` em x=4300
- `Background8` em x=4900
- `Background9` em x=5500
- `Background10` em x=6100
- `Background11` em x=6700
- `Background12` em x=7300
- `Background13` em x=7900
- `Background14` em x=8500
- `Background15` em x=9100

(mesmo `15_bg` texture, mesma scale, mesmo z_index=-10)

**Floors:**
- `Floor3` (StaticBody2D + grass sprite repeating) em x=3500, largura 1000 — cobre segmento D
- Em E (x=4500-6500) NÃO há floor — buraco mortal sob plataformas que caem
- `Floor4` em x=6750, largura 500 — área F (checkpoint)
- `Floor5` em x=8500, largura 2000 — arena G

---

## 8. Riscos & Mitigações

| Risco | Mitigação |
|---|---|
| Softlock no boss sem flor | Flor respawnante na arena (5s) |
| Player camerlock antigo (limit_right hardcoded) | Passo 1 da implementação atualiza limit_right |
| Plataforma cai com player parado em cima → cai no buraco mortal | Esperado — é o desafio. Shake de 0.5s avisa. |
| Ping-pong infinito de projétil entre 2 espelhos | Coberto: 2ª batida em mirror dá hit + queue_free, não re-reflete |
| Espinho hit + invuln-frame muito curto = morte cascateada | `Player.invul_timer` já dá 1s pós-hit. Espinhos só causam dano se sair do invuln em cima. |
| Checkpoint não restaura flor em retry | Aceito — player pega flor de F de novo (ela é antes do checkpoint na verdade. Reordenar: flor DEPOIS do checkpoint em F pra evitar isso). |

**Decisão:** em F, ordem é `checkpoint` → `flor`. Assim retry no checkpoint ainda passa pela flor.

---

## 9. Ordem de Implementação

Cada passo é testável isoladamente:

1. **Camera + cenário base:** atualizar `limit_right` em player.tscn, adicionar Backgrounds 6-15 e Floor3/4/5 em main.tscn. Verificar que player anda da posição 50 até x=9500 sem cair (passa em cima de E sem plataformas ainda — usa noclip ou plataforma temporária).
2. **Spikes:** criar `scenes/hazards/spikes.tscn` + script. Instanciar 6 em D. Testar: contato dá dano e mantém after-invuln.
3. **Esquilos em D:** posicionar 2 esquilos na Floor3.
4. **FallingPlatform:** criar cena + script. Instanciar 5 em E sobre o buraco. Testar: pisa, shake, cai, retorna.
5. **Sapos em E:** posicionar 2 sapos em cima da última plataforma estável de E (a plataforma que conecta E à Floor4 de F, perto de x=6450).
6. **Checkpoint:** criar cena + script. Estender GameManager com `set_checkpoint`/`respawn`. Modificar `game_over.gd` retry. Anexar script a Main pra mover player no `_ready`. Testar: morrer depois do checkpoint reposiciona corretamente.
7. **Segmento F:** posicionar Floor4 + checkpoint + flor (ordem: chk antes da flor) + 2 joias.
8. **Mirror destrutível:** atualizar `mirror.gd` com HP + take_hit + _die. Atualizar `projectile.gd` com hit de 2ª batida. Teste manual: 2 espelhos lado a lado, dispara, reflete, mata segundo após 3 hits.
9. **BossGate:** criar gate em x=9300. Mirrors notificam.
10. **Arena G:** floor5 + 2 mirrors face-a-face + flor respawnante + gate + Dunga reposicionada. Testar full boss.
11. **Flor respawn:** adicionar `@export respawn_time` em `flower.gd`. Setar 5.0 na flor de G.
12. **Balance:** `POTION_DURATION` 8 → 5. Ajustar score/HUD se necessário.
13. **Playtest end-to-end:** medir tempo total. Ajustar espaçamentos de D e E se muito fácil/difícil.

---

## 10. Estrutura de Arquivos Final

Novos:
```
scenes/
├── hazards/                  🆕
│   ├── spikes.tscn / .gd
│   └── falling_platform.tscn / .gd
├── checkpoint.tscn / .gd     🆕
└── boss_gate.gd              🆕 (sem .tscn próprio — script anexado a node em main.tscn)
```

Modificados:
- `scenes/main.tscn` — segmentos D/E/F/G + backgrounds extras + arena boss
- `scenes/enemies/mirror.gd` — HP + take_hit + _die
- `scenes/projectiles/projectile.gd` — 2ª batida em mirror dá hit
- `scenes/player/player.tscn` — `Camera2D.limit_right` 3100 → 9500
- `scenes/items/flower.gd` — `respawn_time` opcional
- `scenes/ui/game_over.gd` — usa `respawn()` se há checkpoint
- `scripts/autoloads/game_manager.gd` — checkpoint state + métodos
- (novo) script anexado a `Main` em `main.tscn` pra reposicionar player no respawn

Não tocados:
- `scenes/enemies/squirrel.gd`, `scenes/enemies/frog.gd` (reusados como-são)
- `scenes/items/jewel.gd`, `apple.gd`, `potion.gd` (apple/potion duração ajustada em GameManager, não no script do item)
- `scenes/npcs/dunga.gd`, `scenes/ui/hud.gd`, `victory.gd`
- `scenes/player/player.gd` (só o .tscn pra camera)
