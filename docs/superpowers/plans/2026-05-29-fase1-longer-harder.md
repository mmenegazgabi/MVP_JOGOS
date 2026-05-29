# Fase 1 Mais Longa e Difícil — Plano de Implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Estender a Fase 1 atual de ~3000px / ~40s pra ~9500px / ~2 min com rampa progressiva de dificuldade, checkpoint, e boss fight contra 2 espelhos.

**Architecture:** Reusa entidades existentes (esquilo, sapo, espelho) + adiciona 3 hazards passivos (espinhos, plataforma que cai, checkpoint) + restaura mecânica de reflexão de projétil pro boss. Mudanças cirúrgicas em `main.tscn`, `mirror.gd/tscn`, `projectile.gd`, `game_manager.gd`. Nada novo em arte/som.

**Tech Stack:** Godot 4.6, GDScript, GL Compatibility renderer. Sem framework de testes — "test" significa rodar `main.tscn` no editor e verificar manualmente.

**Spec base:** [2026-05-29-fase1-longer-harder-design.md](../specs/2026-05-29-fase1-longer-harder-design.md)

---

## Estrutura de Arquivos

**Criar:**
- `scenes/hazards/spikes.tscn` + `scenes/hazards/spikes.gd`
- `scenes/hazards/falling_platform.tscn` + `scenes/hazards/falling_platform.gd`
- `scenes/checkpoint.tscn` + `scenes/checkpoint.gd`
- `scenes/boss_gate.gd` (script anexado a um StaticBody2D em main.tscn — sem .tscn próprio)
- `scripts/main.gd` (script anexado ao node Main em main.tscn)
- `assets/placeholders/spikes.png` (placeholder visual — pode reusar um tile existente; se preferir, usar ColorRect sem textura)
- `assets/placeholders/checkpoint.png` (idem)

**Modificar:**
- `scenes/main.tscn` — adicionar backgrounds 6-15, Floor3/4/5, segmentos D/E/F/G, reposicionar Dunga
- `scenes/enemies/mirror.gd` — HP + `take_hit()` + `_die()`
- `scenes/projectiles/projectile.gd` — 2ª batida em mirror dá dano
- `scenes/player/player.tscn` — `Camera2D.limit_right` 3200 → 9500
- `scenes/items/flower.gd` — `@export respawn_time`
- `scenes/ui/game_over.gd` — usa `respawn()` se há checkpoint
- `scripts/autoloads/game_manager.gd` — checkpoint state + métodos + `POTION_DURATION` 8 → 5

**Não tocar:**
- `scenes/enemies/squirrel.gd`, `frog.gd`, `mirror.tscn` (ReflectArea já existe)
- `scenes/items/jewel.gd`, `apple.gd`, `potion.gd`
- `scenes/npcs/dunga.gd`, `scenes/ui/hud.gd`, `victory.gd`
- `scenes/player/player.gd` (só o .tscn)

---

## Convenções

**Testes:** sem framework. Cada task tem um passo de "Verificação manual no editor" — abrir `scenes/main.tscn` no Godot 4.6, F5 (rodar), seguir as instruções, confirmar o resultado esperado. Se algo falhar, voltar ao código antes de seguir.

**Commits:** um commit por task, com mensagem no formato `feat(fase1): <descrição curta>` ou `fix(fase1): ...`. Não usar `--no-verify`.

**Coordenadas:** os números (x, y) usam o sistema do Godot — origem no topo-esquerdo, Y cresce pra baixo. Os Floors usam Y=340 como chão padrão (igual ao Floor1 atual). Player em pé tem centro em Y≈290.

**Layers de física (do project.godot):** 1=World, 2=Player, 3=Enemies, 4=PlayerHitbox, 5=Pickups, 6=Projectiles.

---

## Task 1: Estender camera + base do mapa novo

**Files:**
- Modify: `scenes/player/player.tscn:56`
- Modify: `scenes/main.tscn` (adicionar Backgrounds 6-15 + Floor3/4/5)

- [ ] **Step 1: Atualizar limit_right da câmera**

Editar `scenes/player/player.tscn` linha 56:

```
limit_right = 9500
```

Era `limit_right = 3200`. Não mexer em mais nada.

- [ ] **Step 2: Adicionar Backgrounds 6 a 15 em main.tscn**

Append no final de `scenes/main.tscn` (depois do bloco `Background2`, antes do EOF):

```
[node name="Background6" type="Sprite2D" parent="." unique_id=2000000006]
z_index = -10
position = Vector2(3700, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background7" type="Sprite2D" parent="." unique_id=2000000007]
z_index = -10
position = Vector2(4300, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background8" type="Sprite2D" parent="." unique_id=2000000008]
z_index = -10
position = Vector2(4900, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background9" type="Sprite2D" parent="." unique_id=2000000009]
z_index = -10
position = Vector2(5500, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background10" type="Sprite2D" parent="." unique_id=2000000010]
z_index = -10
position = Vector2(6100, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background11" type="Sprite2D" parent="." unique_id=2000000011]
z_index = -10
position = Vector2(6700, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background12" type="Sprite2D" parent="." unique_id=2000000012]
z_index = -10
position = Vector2(7300, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background13" type="Sprite2D" parent="." unique_id=2000000013]
z_index = -10
position = Vector2(7900, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background14" type="Sprite2D" parent="." unique_id=2000000014]
z_index = -10
position = Vector2(8500, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")

[node name="Background15" type="Sprite2D" parent="." unique_id=2000000015]
z_index = -10
position = Vector2(9100, 145)
scale = Vector2(0.41133338, 0.6407407)
texture = ExtResource("15_bg")
```

- [ ] **Step 3: Adicionar Floor3 (segmento D), Floor4 (F), Floor5 (G)**

Primeiro, adicionar 3 sub_resources de RectangleShape2D no topo do `main.tscn` (logo após `shape_pedestal`):

```
[sub_resource type="RectangleShape2D" id="shape_floor3"]
size = Vector2(1600, 40)

[sub_resource type="RectangleShape2D" id="shape_floor4"]
size = Vector2(500, 40)

[sub_resource type="RectangleShape2D" id="shape_floor5"]
size = Vector2(2000, 40)
```

Depois, dentro do node `Level1`, adicionar os 3 floors (pode ser logo após o `Pedestal`):

```
[node name="Floor3" type="StaticBody2D" parent="Level1" unique_id=657348521]
position = Vector2(3700, 340)
collision_mask = 0

[node name="Sprite2D" type="Sprite2D" parent="Level1/Floor3" unique_id=212217280]
texture_repeat = 2
texture = ExtResource("13_grass")
region_enabled = true
region_rect = Rect2(-800, -20, 1600, 40)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Level1/Floor3" unique_id=875994103]
shape = SubResource("shape_floor3")

[node name="Floor4" type="StaticBody2D" parent="Level1" unique_id=657348522]
position = Vector2(7000, 340)
collision_mask = 0

[node name="Sprite2D" type="Sprite2D" parent="Level1/Floor4" unique_id=212217281]
texture_repeat = 2
texture = ExtResource("13_grass")
region_enabled = true
region_rect = Rect2(-250, -20, 500, 40)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Level1/Floor4" unique_id=875994104]
shape = SubResource("shape_floor4")

[node name="Floor5" type="StaticBody2D" parent="Level1" unique_id=657348523]
position = Vector2(8500, 340)
collision_mask = 0

[node name="Sprite2D" type="Sprite2D" parent="Level1/Floor5" unique_id=212217282]
texture_repeat = 2
texture = ExtResource("13_grass")
region_enabled = true
region_rect = Rect2(-1000, -20, 2000, 40)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Level1/Floor5" unique_id=875994105]
shape = SubResource("shape_floor5")
```

Cobertura:
- Floor3: x=2900 → x=4500 (segmento D)
- Buraco mortal: x=4500 → x=6500 (segmento E)
- Floor4: x=6750 → x=7250 (segmento F)
- Buraco curto: x=7250 → x=7500 (transição F→G; player precisa pular)
- Floor5: x=7500 → x=9500 (arena G)

- [ ] **Step 4: Reposicionar Dunga pro fim do mapa novo**

No `main.tscn`, achar o node Dunga (atualmente em `position = Vector2(3050, 295)`) e mudar pra:

```
position = Vector2(9450, 295)
```

- [ ] **Step 5: Verificação manual**

Abrir `scenes/main.tscn` no Godot, F5. Andar pra direita (seta direita). Esperado:
- Player anda até atravessar o segmento C (atual), cai no buraco a partir de x≈3100, morre (cai abaixo y=600)
- Voltar ao editor, mover o player temporariamente pra x=3700 y=280 com a aba de inspector ou Remote tree → confirmar que ele anda em cima de Floor3 sem cair
- Em x≈4500 cai (esperado, é o buraco de E)
- Mover pra x=7000 y=280 → anda em cima de Floor4
- Mover pra x=8500 y=280 → anda em cima de Floor5 até o fim
- Tocar Dunga em x=9450 → tela de vitória aparece

Se OK, voltar player pra Vector2(50, 280).

- [ ] **Step 6: Commit**

```bash
git add scenes/player/player.tscn scenes/main.tscn
git commit -m "feat(fase1): estende camera+mapa de 3200 para 9500px"
```

---

## Task 2: Criar Spikes (entidade)

**Files:**
- Create: `scenes/hazards/spikes.gd`
- Create: `scenes/hazards/spikes.tscn`

- [ ] **Step 1: Criar diretório**

```bash
mkdir -p /Users/gabrielamenegaz/Desktop/MVP_JOGO/scenes/hazards
```

- [ ] **Step 2: Criar script spikes.gd**

`scenes/hazards/spikes.gd`:

```gdscript
extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
```

- [ ] **Step 3: Criar cena spikes.tscn**

`scenes/hazards/spikes.tscn`:

```
[gd_scene load_steps=3 format=3 uid="uid://bspikes000001"]

[ext_resource type="Script" path="res://scenes/hazards/spikes.gd" id="1_spikes"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_spikes"]
size = Vector2(24, 12)

[node name="Spikes" type="Area2D"]
collision_layer = 4
collision_mask = 2
script = ExtResource("1_spikes")

[node name="Sprite2D" type="ColorRect" parent="."]
offset_left = -12.0
offset_top = -6.0
offset_right = 12.0
offset_bottom = 6.0
color = Color(0.85, 0.85, 0.85, 1)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_spikes")
```

Nota: usei `ColorRect` cinza como placeholder visual (24×12). Substituir por sprite de espinho depois se quiser. Os offsets centralizam o ColorRect no node.

- [ ] **Step 4: Verificação manual**

Abrir `scenes/hazards/spikes.tscn` no Godot. Garantir que o editor abre sem erro e mostra um retângulo cinza centralizado. Não precisa rodar.

- [ ] **Step 5: Commit**

```bash
git add scenes/hazards/spikes.gd scenes/hazards/spikes.tscn
git commit -m "feat(fase1): adiciona entidade Spikes (hazard passivo)"
```

---

## Task 3: Popular segmento D (espinhos + esquilos)

**Files:**
- Modify: `scenes/main.tscn` (adicionar 6 spikes + 2 squirrels em D)

- [ ] **Step 1: Adicionar ExtResource pro Spikes**

No topo de `main.tscn`, junto aos outros `ext_resource`, adicionar:

```
[ext_resource type="PackedScene" uid="uid://bspikes000001" path="res://scenes/hazards/spikes.tscn" id="16_spikes"]
```

- [ ] **Step 2: Adicionar grupo Hazards em Level1 com 6 espinhos**

Dentro do node `Level1`, depois de `Enemies`, adicionar:

```
[node name="Hazards" type="Node2D" parent="Level1" unique_id=300000001]

[node name="Spike1" parent="Level1/Hazards" unique_id=300000010 instance=ExtResource("16_spikes")]
position = Vector2(3200, 314)

[node name="Spike2" parent="Level1/Hazards" unique_id=300000011 instance=ExtResource("16_spikes")]
position = Vector2(3224, 314)

[node name="Spike3" parent="Level1/Hazards" unique_id=300000012 instance=ExtResource("16_spikes")]
position = Vector2(3700, 314)

[node name="Spike4" parent="Level1/Hazards" unique_id=300000013 instance=ExtResource("16_spikes")]
position = Vector2(3724, 314)

[node name="Spike5" parent="Level1/Hazards" unique_id=300000014 instance=ExtResource("16_spikes")]
position = Vector2(4200, 314)

[node name="Spike6" parent="Level1/Hazards" unique_id=300000015 instance=ExtResource("16_spikes")]
position = Vector2(4224, 314)
```

3 conjuntos de 2 espinhos, gap de ~470px entre conjuntos. Y=314 coloca os espinhos sentados no chão (top do Floor3 está em y=320; espinho centro em y=314 deixa o ColorRect entre y=308 e y=320).

- [ ] **Step 3: Adicionar 2 esquilos em D**

Dentro do node `Level1/Enemies` (já existe), adicionar:

```
[node name="Squirrel3" parent="Level1/Enemies" unique_id=797635117 instance=ExtResource("9_squirrel")]
position = Vector2(3450, 320)

[node name="Squirrel4" parent="Level1/Enemies" unique_id=797635118 instance=ExtResource("9_squirrel")]
position = Vector2(3950, 320)
```

Posicionados ENTRE os conjuntos de espinhos pra forçar o player a derrotá-los antes de passar.

- [ ] **Step 4: Verificação manual**

F5. Andar pra direita até atravessar C, pular para Floor3 (em x=2900-4500 com cuidado pra não cair no gap entre Floor2 e Floor3 — ainda há um buraco pequeno entre x=3100 e x=2900). Confirmar:
- Espinhos visíveis (3 pares cinzas no chão)
- Tocar espinho = perde 1 HP (HUD mostra)
- Esquilos patrulham e podem ser stompados normalmente
- HP regenera após 1s de invuln (não toma dano em cascata se ficar parado em cima de espinho)

Nota sobre o gap entre Floor2 (termina x=3100) e Floor3 (começa x=2900): há sobreposição, então não tem buraco. Bom.

- [ ] **Step 5: Commit**

```bash
git add scenes/main.tscn
git commit -m "feat(fase1): popula segmento D com 6 espinhos + 2 esquilos"
```

---

## Task 4: Criar FallingPlatform (entidade)

**Files:**
- Create: `scenes/hazards/falling_platform.gd`
- Create: `scenes/hazards/falling_platform.tscn`

- [ ] **Step 1: Criar script falling_platform.gd**

`scenes/hazards/falling_platform.gd`:

```gdscript
extends StaticBody2D

const FALL_DELAY: float = 0.5
const FALL_DURATION: float = 0.6
const RESPAWN_DELAY: float = 2.0
const FALL_DISTANCE: float = 400.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var detect_area: Area2D = $DetectArea
@onready var fall_timer: Timer = $FallTimer

var original_position: Vector2
var has_triggered: bool = false

func _ready() -> void:
	original_position = position
	detect_area.body_entered.connect(_on_player_stepped)
	fall_timer.timeout.connect(_fall)

func _on_player_stepped(body: Node2D) -> void:
	if has_triggered or not body.is_in_group("player"):
		return
	has_triggered = true
	_start_shake()
	fall_timer.start(FALL_DELAY)

func _start_shake() -> void:
	var tween: Tween = create_tween().set_loops(int(FALL_DELAY / 0.1))
	tween.tween_property(sprite, "position:x", 2.0, 0.05)
	tween.tween_property(sprite, "position:x", -2.0, 0.05)

func _fall() -> void:
	collision_shape.set_deferred("disabled", true)
	var tween: Tween = create_tween()
	tween.tween_property(self, "position:y", original_position.y + FALL_DISTANCE, FALL_DURATION)
	tween.tween_interval(RESPAWN_DELAY)
	tween.tween_callback(_reset)

func _reset() -> void:
	position = original_position
	sprite.position.x = 0.0
	collision_shape.set_deferred("disabled", false)
	has_triggered = false
```

- [ ] **Step 2: Criar cena falling_platform.tscn**

`scenes/hazards/falling_platform.tscn`:

```
[gd_scene load_steps=5 format=3 uid="uid://bfallplat0001"]

[ext_resource type="Script" path="res://scenes/hazards/falling_platform.gd" id="1_fall"]
[ext_resource type="Texture2D" uid="uid://c2pgu532wn5s8" path="res://assets/tiles/dirt.png" id="2_dirt"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_fall"]
size = Vector2(80, 14)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_detect"]
size = Vector2(80, 8)

[node name="FallingPlatform" type="StaticBody2D"]
collision_layer = 1
collision_mask = 0
script = ExtResource("1_fall")

[node name="Sprite2D" type="Sprite2D" parent="."]
texture_repeat = 2
texture = ExtResource("2_dirt")
region_enabled = true
region_rect = Rect2(-40, -7, 80, 14)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_fall")

[node name="DetectArea" type="Area2D" parent="."]
collision_layer = 0
collision_mask = 2
position = Vector2(0, -11)

[node name="CollisionShape2D" type="CollisionShape2D" parent="DetectArea"]
shape = SubResource("RectangleShape2D_detect")

[node name="FallTimer" type="Timer" parent="."]
one_shot = true
```

- [ ] **Step 3: Verificação manual**

Abrir `scenes/hazards/falling_platform.tscn` no Godot. Esperado:
- Editor abre sem erro
- Vê uma plataforma marrom (textura dirt) 80×14
- Tem nó filho `DetectArea` acima da plataforma
- Nó `FallTimer` aparece com configuração one_shot

- [ ] **Step 4: Commit**

```bash
git add scenes/hazards/falling_platform.gd scenes/hazards/falling_platform.tscn
git commit -m "feat(fase1): adiciona FallingPlatform com tremor+queda+respawn"
```

---

## Task 5: Popular segmento E (5 plataformas que caem + 2 sapos)

**Files:**
- Modify: `scenes/main.tscn` (adicionar ext_resource + 5 falling platforms + 2 frogs)

- [ ] **Step 1: Adicionar ExtResource**

No topo de `main.tscn`, junto aos outros `ext_resource`:

```
[ext_resource type="PackedScene" uid="uid://bfallplat0001" path="res://scenes/hazards/falling_platform.tscn" id="17_fall"]
```

- [ ] **Step 2: Adicionar 5 plataformas que caem no grupo Hazards**

Dentro de `Level1/Hazards` (criado na Task 3):

```
[node name="FallPlat1" parent="Level1/Hazards" unique_id=300000020 instance=ExtResource("17_fall")]
position = Vector2(4650, 290)

[node name="FallPlat2" parent="Level1/Hazards" unique_id=300000021 instance=ExtResource("17_fall")]
position = Vector2(4950, 270)

[node name="FallPlat3" parent="Level1/Hazards" unique_id=300000022 instance=ExtResource("17_fall")]
position = Vector2(5300, 280)

[node name="FallPlat4" parent="Level1/Hazards" unique_id=300000023 instance=ExtResource("17_fall")]
position = Vector2(5700, 260)

[node name="FallPlat5" parent="Level1/Hazards" unique_id=300000024 instance=ExtResource("17_fall")]
position = Vector2(6100, 280)
```

Y variado pra forçar pulos variados. Espaçamento ~250-400px (dentro do alcance do player).

- [ ] **Step 3: Adicionar 2 sapos no fim de E (em Floor4)**

Em `Level1/Enemies`:

```
[node name="Frog2" parent="Level1/Enemies" unique_id=1643801229 instance=ExtResource("10_frog")]
position = Vector2(6800, 321)

[node name="Frog3" parent="Level1/Enemies" unique_id=1643801230 instance=ExtResource("10_frog")]
position = Vector2(7100, 321)
```

Y=321 = altura do top do Floor4 (Floor4 está em y=340, top y=320). Sapos ficam parados em cima.

- [ ] **Step 4: Verificação manual**

F5. Mover player diretamente pra x=4500 (via editor antes de rodar, ou trapacear). Esperado:
- Player pula entre 5 plataformas — cada uma treme 0.5s depois que pisa, então cai
- Se ficar parado, cai e morre (y>600)
- Cada plataforma respawna após ~3s na posição original
- Após FallPlat5, aterrissa em Floor4 e enfrenta 2 sapos
- Sapos pulam toward player

- [ ] **Step 5: Commit**

```bash
git add scenes/main.tscn
git commit -m "feat(fase1): popula segmento E com 5 plataformas que caem + 2 sapos"
```

---

## Task 6: Estender GameManager com checkpoint + respawn

**Files:**
- Modify: `scripts/autoloads/game_manager.gd`

- [ ] **Step 1: Adicionar state + métodos**

Editar `scripts/autoloads/game_manager.gd`. Logo após `var power_up_time_left: float = 0.0` (linha 18), adicionar:

```gdscript
var checkpoint_position: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false
```

Logo após o método `trigger_victory()` (linha 67-68), adicionar:

```gdscript
func set_checkpoint(pos: Vector2) -> void:
	checkpoint_position = pos
	has_checkpoint = true

func respawn() -> void:
	current_health = MAX_HEALTH
	active_power_up = PowerUpType.NONE
	power_up_time_left = 0.0
	health_changed.emit(current_health)
	power_up_changed.emit(PowerUpType.NONE, 0.0)
```

- [ ] **Step 2: Ajustar reset() pra zerar checkpoint**

Editar o método `reset()` existente (linhas 58-65) — adicionar 2 linhas:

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

- [ ] **Step 3: Ajustar POTION_DURATION**

Editar linha 12 — mudar de `8.0` pra `5.0`:

```gdscript
const POTION_DURATION: float = 5.0
```

- [ ] **Step 4: Verificação manual**

Abrir Godot. Project → Reload. Confirmar que não há erro de parsing no Output. Não precisa rodar ainda — sem checkpoint na cena, esses métodos não são chamados.

- [ ] **Step 5: Commit**

```bash
git add scripts/autoloads/game_manager.gd
git commit -m "feat(fase1): GameManager ganha checkpoint state, respawn(), POTION_DURATION 5s"
```

---

## Task 7: Criar Checkpoint (entidade)

**Files:**
- Create: `scenes/checkpoint.gd`
- Create: `scenes/checkpoint.tscn`

- [ ] **Step 1: Criar script checkpoint.gd**

`scenes/checkpoint.gd`:

```gdscript
extends Area2D

@onready var sprite: ColorRect = $Sprite

var is_active: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if is_active or not body.is_in_group("player"):
		return
	is_active = true
	GameManager.set_checkpoint(global_position)
	monitoring = false
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "color", Color(0.4, 1.0, 0.4, 1.0), 0.3)
```

- [ ] **Step 2: Criar cena checkpoint.tscn**

`scenes/checkpoint.tscn`:

```
[gd_scene load_steps=3 format=3 uid="uid://bcheckpnt0001"]

[ext_resource type="Script" path="res://scenes/checkpoint.gd" id="1_chk"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_chk"]
size = Vector2(16, 40)

[node name="Checkpoint" type="Area2D"]
collision_layer = 16
collision_mask = 2
script = ExtResource("1_chk")

[node name="Sprite" type="ColorRect" parent="."]
offset_left = -8.0
offset_top = -20.0
offset_right = 8.0
offset_bottom = 20.0
color = Color(1.0, 0.9, 0.2, 1.0)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_chk")
```

Visual: bandeira amarela vertical 16×40. Vira verde ao ser ativado.

- [ ] **Step 3: Verificação manual**

Abrir `scenes/checkpoint.tscn` no Godot. Esperado: editor mostra retângulo amarelo 16×40 sem erros.

- [ ] **Step 4: Commit**

```bash
git add scenes/checkpoint.gd scenes/checkpoint.tscn
git commit -m "feat(fase1): adiciona Checkpoint (Area2D que salva posicao)"
```

---

## Task 8: Criar script Main pra reposicionar player no respawn

**Files:**
- Create: `scripts/main.gd`
- Modify: `scenes/main.tscn` (anexar script ao node Main)

- [ ] **Step 1: Criar scripts/main.gd**

```gdscript
extends Node2D

@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	if GameManager.has_checkpoint:
		player.global_position = GameManager.checkpoint_position
```

- [ ] **Step 2: Anexar script ao node Main em main.tscn**

Editar `scenes/main.tscn`. Primeiro adicionar o ExtResource (no topo):

```
[ext_resource type="Script" path="res://scripts/main.gd" id="18_main"]
```

Depois, modificar a linha do node Main (linha 40):

De:
```
[node name="Main" type="Node2D" unique_id=1758194219]
```

Para:
```
[node name="Main" type="Node2D" unique_id=1758194219]
script = ExtResource("18_main")
```

- [ ] **Step 3: Verificação manual**

F5. Andar normalmente — sem checkpoint, player começa em (50, 280) como antes. Não muda nada visível.

Pra testar checkpoint via debugger (avançado): abrir console do Godot, executar:
```gdscript
GameManager.set_checkpoint(Vector2(5000, 280))
GameManager.has_checkpoint  # deve retornar true
```
Depois recarregar a cena (F6 ou reload via menu). Player deve aparecer em (5000, 280).

Ou pular esse teste manual aqui e validar via task 9+10 que conectam tudo.

- [ ] **Step 4: Commit**

```bash
git add scripts/main.gd scenes/main.tscn
git commit -m "feat(fase1): script de Main reposiciona player em checkpoint no _ready"
```

---

## Task 9: GameOver usa respawn() se há checkpoint

**Files:**
- Modify: `scenes/ui/game_over.gd:17-20`

- [ ] **Step 1: Editar _on_retry**

Substituir o método `_on_retry()` (linhas 17-20) por:

```gdscript
func _on_retry() -> void:
	get_tree().paused = false
	if GameManager.has_checkpoint:
		GameManager.respawn()
	else:
		GameManager.reset()
	get_tree().reload_current_scene()
```

- [ ] **Step 2: Verificação manual**

F5. Sem chegar em checkpoint algum, morrer (cair em buraco, tomar 3 hits, etc). Apertar Retry. Esperado:
- Player volta pra x=50 y=280 (sem checkpoint)
- HP cheia, score zerado
- Tudo igual ao comportamento anterior

- [ ] **Step 3: Commit**

```bash
git add scenes/ui/game_over.gd
git commit -m "feat(fase1): game over usa respawn() quando ha checkpoint"
```

---

## Task 10: Popular segmento F (Floor4 + checkpoint + flor + joias)

**Files:**
- Modify: `scenes/main.tscn`

- [ ] **Step 1: Adicionar ExtResource pro Checkpoint**

No topo de `main.tscn`:

```
[ext_resource type="PackedScene" uid="uid://bcheckpnt0001" path="res://scenes/checkpoint.tscn" id="19_chk"]
```

- [ ] **Step 2: Adicionar nodes em Level1**

Criar um grupo Checkpoints e popular F. Dentro de `Level1` (junto aos outros grupos):

```
[node name="Checkpoints" type="Node2D" parent="Level1" unique_id=400000001]

[node name="Checkpoint1" parent="Level1/Checkpoints" unique_id=400000002 instance=ExtResource("19_chk")]
position = Vector2(6800, 300)
```

Adicionar uma segunda flor em F dentro de `Level1/PowerUps`:

```
[node name="Flower2" parent="Level1/PowerUps" unique_id=181528867 instance=ExtResource("8_flower")]
position = Vector2(7100, 300)
```

(Checkpoint ANTES da flor no caminho — assim retry pega flor de novo.)

Adicionar 2 joias em F dentro de `Level1/Jewels`:

```
[node name="Jewel11" parent="Level1/Jewels" unique_id=2043403078 instance=ExtResource("5_jewel")]
position = Vector2(6900, 280)

[node name="Jewel12" parent="Level1/Jewels" unique_id=2043403079 instance=ExtResource("5_jewel")]
position = Vector2(7200, 280)
```

- [ ] **Step 3: Verificação manual**

F5. Trapacear posição do player pra x=6700 y=280. Esperado:
- Player aterrissa em Floor4
- Encontra checkpoint amarelo em x=6800 — ao tocar, vira verde
- Pega flor em x=7100 — ativa power-up (HUD mostra)
- Pega 2 joias
- Continua andando, cai no buraco pequeno em x=7250-7500 (vai precisar pular pra Floor5)

Teste de checkpoint: pegar checkpoint, andar adiante, cair no buraco em x=7250 (morre). Apertar Retry. Esperado:
- Player respawna em (6800, 300) — na posição do checkpoint
- HP cheia
- Score MANTIDO (não zera)
- Flor desativada (respawn zera power-up)

- [ ] **Step 4: Commit**

```bash
git add scenes/main.tscn
git commit -m "feat(fase1): popula segmento F com checkpoint+flor+2 joias"
```

---

## Task 11: Mirror destrutível (HP + take_hit + _die)

**Files:**
- Modify: `scenes/enemies/mirror.gd`

- [ ] **Step 1: Reescrever mirror.gd**

Substituir o conteúdo inteiro de `scenes/enemies/mirror.gd` por:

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
	if is_dead:
		return
	if body.is_in_group("player"):
		body.take_damage(1)

func take_hit() -> void:
	if is_dead:
		return
	current_hp -= 1
	_flash()
	if current_hp <= 0:
		_die()

func _flash() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(2.0, 2.0, 2.0, 1.0), 0.05)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)

func _die() -> void:
	is_dead = true
	body_area.set_deferred("monitoring", false)
	reflect_area.set_deferred("monitoring", false)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	tween.tween_callback(_notify_gate)
	tween.tween_callback(queue_free)

func _notify_gate() -> void:
	get_tree().call_group("boss_gate", "on_mirror_dead")
```

- [ ] **Step 2: Verificação manual**

Project → Reload no Godot. Confirma que parsing OK. Mirror1 em main.tscn está com `visible = false` então não dá pra testar visualmente ainda. Validação real vem na Task 14.

- [ ] **Step 3: Commit**

```bash
git add scenes/enemies/mirror.gd
git commit -m "feat(fase1): Mirror vira destrutivel (HP 3, take_hit, _die, notifica gate)"
```

---

## Task 12: Projétil dá hit em mirror na 2ª batida

**Files:**
- Modify: `scenes/projectiles/projectile.gd:29-32`

- [ ] **Step 1: Reescrever _on_area_entered**

Substituir o método `_on_area_entered()` (linhas 29-32) por:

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

- [ ] **Step 2: Verificação manual**

Project → Reload. Parsing OK. Sem 2 espelhos na cena ainda — teste real vem na Task 14.

- [ ] **Step 3: Commit**

```bash
git add scenes/projectiles/projectile.gd
git commit -m "feat(fase1): projetil refletido causa dano em 2o espelho"
```

---

## Task 13: Criar BossGate

**Files:**
- Create: `scenes/boss_gate.gd`

- [ ] **Step 1: Criar script**

`scenes/boss_gate.gd`:

```gdscript
extends StaticBody2D

var mirrors_alive: int = 2

func _ready() -> void:
	add_to_group("boss_gate")

func on_mirror_dead() -> void:
	mirrors_alive -= 1
	if mirrors_alive <= 0:
		queue_free()
```

Sem .tscn — vamos anexar esse script direto a um StaticBody2D na arena de main.tscn (próxima task).

- [ ] **Step 2: Commit**

```bash
git add scenes/boss_gate.gd
git commit -m "feat(fase1): adiciona BossGate (libera passagem apos 2 mirrors mortos)"
```

---

## Task 14: Montar arena boss G (2 espelhos + flor + gate)

**Files:**
- Modify: `scenes/main.tscn`

- [ ] **Step 1: Adicionar ExtResource pro BossGate script**

No topo de `main.tscn`:

```
[ext_resource type="Script" path="res://scenes/boss_gate.gd" id="20_gate"]
```

- [ ] **Step 2: Adicionar sub_resource pro shape do gate**

Adicionar junto aos outros sub_resources:

```
[sub_resource type="RectangleShape2D" id="shape_gate"]
size = Vector2(40, 200)
```

- [ ] **Step 3: Remover Mirror1 antigo (que está com visible=false em x=2813)**

No main.tscn, achar o node `Mirror1` em `Level1/Enemies` (atualmente em `position = Vector2(2813, 136)` com `visible = false`) e deletar. Ele não é mais necessário — ficava num lugar errado.

- [ ] **Step 4: Adicionar arena G em Level1**

Criar um grupo `BossArena` em `Level1`:

```
[node name="BossArena" type="Node2D" parent="Level1" unique_id=500000001]

[node name="MirrorL" parent="Level1/BossArena" unique_id=500000010 instance=ExtResource("11_mirror")]
position = Vector2(8100, 290)

[node name="MirrorR" parent="Level1/BossArena" unique_id=500000011 instance=ExtResource("11_mirror")]
position = Vector2(8900, 290)

[node name="FlowerRespawn" parent="Level1/BossArena" unique_id=500000020 instance=ExtResource("8_flower")]
position = Vector2(7600, 300)

[node name="Gate" type="StaticBody2D" parent="Level1/BossArena" unique_id=500000030]
position = Vector2(9300, 220)
collision_layer = 1
collision_mask = 0
script = ExtResource("20_gate")

[node name="Sprite" type="ColorRect" parent="Level1/BossArena/Gate" unique_id=500000031]
offset_left = -20.0
offset_top = -100.0
offset_right = 20.0
offset_bottom = 100.0
color = Color(0.6, 0.3, 0.8, 0.5)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Level1/BossArena/Gate" unique_id=500000032]
shape = SubResource("shape_gate")
```

Mirrors a Y=290 — altura do projétil quando player atira em pé. Gate roxo semi-transparente, 40×200 vertical em x=9300.

- [ ] **Step 5: Verificação manual**

F5. Trapacear posição pra x=7500 y=280. Esperado:
- Aterrissa em Floor5
- Vê flor em x=7600 — pega
- Vê 2 espelhos face-a-face em x=8100 e x=8900 (deveriam parecer iguais)
- Vê gate roxo em x=9300

Boss test:
- Apertar Z (atacar) → projétil voa pra direita (direction depende do flip_h do sprite — pode precisar mover pra esquerda primeiro e depois pra direita pra setar direction=+1, OU atacar virado pra cada lado)
- Projétil bate em MirrorR → reflete pra esquerda → bate em MirrorL → flash branco em MirrorL + projétil somem
- Repetir 3x pra matar MirrorL (vai fade out)
- Vai pro outro lado: virar player pra esquerda, atacar → bate MirrorL... mas MirrorL já tá morto. **Bug:** se um espelho morre antes do outro, projétil refletido voa até o fim e não acerta nada.

Solução simples: atirar pros dois lados alternadamente até ambos morrerem. Já que cada par de projéteis (um pra cada direção) machuca o "lado oposto", o player precisa balancear.

Atirar 6x ao todo (3 pra cada lado) → ambos morrem → gate `queue_free()` → passa pra direita → toca Dunga (em x=9450) → vitória.

Se ficar capenga (um espelho morto, outro fica), considerar respawnar o gate até ambos morrerem. Por ora, o player gerencia isso.

- [ ] **Step 6: Commit**

```bash
git add scenes/main.tscn
git commit -m "feat(fase1): monta arena boss G (2 mirrors + flor respawn + gate + Dunga)"
```

---

## Task 15: Flor respawnante via @export

**Files:**
- Modify: `scenes/items/flower.gd`
- Modify: `scenes/main.tscn` (setar respawn_time na FlowerRespawn)

- [ ] **Step 1: Estender flower.gd**

Substituir conteúdo inteiro de `scenes/items/flower.gd` por:

```gdscript
extends Area2D

const SCORE_VALUE: int = 10

@export var respawn_time: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	GameManager.activate_power_up(GameManager.PowerUpType.FLOWER)
	GameManager.add_score(SCORE_VALUE)
	if respawn_time > 0.0:
		sprite.visible = false
		collision_shape.set_deferred("disabled", true)
		await get_tree().create_timer(respawn_time).timeout
		sprite.visible = true
		collision_shape.set_deferred("disabled", false)
	else:
		queue_free()
```

- [ ] **Step 2: Setar respawn_time=5.0 na FlowerRespawn da arena**

No `main.tscn`, achar o node `FlowerRespawn` (criado na Task 14) e adicionar a propriedade:

De:
```
[node name="FlowerRespawn" parent="Level1/BossArena" unique_id=500000020 instance=ExtResource("8_flower")]
position = Vector2(7600, 300)
```

Para:
```
[node name="FlowerRespawn" parent="Level1/BossArena" unique_id=500000020 instance=ExtResource("8_flower")]
position = Vector2(7600, 300)
respawn_time = 5.0
```

- [ ] **Step 3: Verificação manual**

F5. Ir até a arena (trapacear posição pra x=7600). Esperado:
- Pegar a FlowerRespawn → power-up ativa + flor some
- Esperar 5s → flor reaparece no mesmo lugar
- Pegar de novo → ativa de novo

A flor de F (x=7100) NÃO respawna (respawn_time=0 por default). Confirmar isso também.

- [ ] **Step 4: Commit**

```bash
git add scenes/items/flower.gd scenes/main.tscn
git commit -m "feat(fase1): flor da arena respawna 5s (anti-softlock)"
```

---

## Task 16: Playtest end-to-end + ajustes finais

**Files:** ajustes em `scenes/main.tscn` conforme necessário.

- [ ] **Step 1: Playtest do começo ao fim**

F5. Player começa em x=50. Sem trapaças, jogar do começo ao fim. Anotar:
- Tempo total até vitória (alvo: ~2 min)
- Onde morreu (se morreu) — qual segmento parece fácil demais? Difícil demais?
- Boss arena funciona? Conseguiu matar os 2 espelhos?
- Checkpoint funcionou após uma morte intencional?

- [ ] **Step 2: Ajustes prováveis**

Possíveis problemas e fixes:

**Segmento D fácil demais:** aumentar conjuntos de espinhos de 3 pra 4-5, ou esquilos pra 3.

**Segmento E impossível:** diminuir distância entre plataformas (de 250-400px pra 200-300px) ou aumentar Y delta (atualmente 260-290 — manter perto).

**Buraco entre F e G mata player muito rápido:** mover Floor5 left edge pra x=7400 (ao invés de 7500), encurtando o buraco.

**Boss arena impossível:** se a mecânica de "esquivar projétil refletido" estiver muito apertada, considerar:
- Aumentar Y do projétil quando player atira em pé (no `_shoot_projectile()` do player.gd — fora de escopo, deixa pra depois)
- OU reduzir HP dos espelhos de 3 pra 2 (alterar `MAX_HP` em mirror.gd)

**Softlock confirmado (player sem flor, flor respawn nunca chega):** verificar `_on_body_entered` da flor — `await` pode ter race condition. Se sim, trocar `await` por Timer node + signal.

- [ ] **Step 3: Commit ajustes (se houver)**

```bash
git add scenes/main.tscn  # ou outros arquivos ajustados
git commit -m "fix(fase1): ajustes de balance pos-playtest"
```

Se nenhum ajuste foi necessário, pular esse commit.

- [ ] **Step 4: Commit final do trabalho**

```bash
git status  # confirmar working tree limpo
```

---

## Resumo

**Tasks:** 16 (~80 steps no total)

**Arquivos criados:** 6 novos (.gd) + 4 novos (.tscn)

**Arquivos modificados:** 6 (main.tscn é o maior — recebe ~15 nodes novos)

**Tempo estimado:** 3-5 horas de trabalho linear, dependendo de quanto playtest precisa.

**Riscos:** todos listados na seção 8 do spec. O mais provável de manifestar é o boss arena precisar de tuning de Y (projétil/mirror reflect_area) — Task 16 cobre.
