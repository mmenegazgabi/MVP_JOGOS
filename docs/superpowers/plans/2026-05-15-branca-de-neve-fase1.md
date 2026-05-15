# Branca de Neve & As Sete Missões — Plano de Implementação Fase 1

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar MVP completo do primeiro nível ("Floresta — resgate de Dunga") em Godot 4.x, com movimentação, todos os inimigos (Esquilo, Sapo, Espelho), todos os power-ups (Maçã, Poção, Flor), coletáveis, HUD, telas de vitória e derrota.

**Architecture:** Arquitetura modular baseada em cenas reutilizáveis. Cada entidade (player, inimigos, items, NPC) é uma cena `.tscn` separada com seu script `.gd`. O nível é montado num TileMap com instâncias dessas cenas posicionadas no editor. Estado global em um Autoload `GameManager`.

**Tech Stack:** Godot 4.x + GDScript 2.0.

**Nota sobre verificação:** Como é um projeto de jogo, "testes" são feitos rodando o jogo no Godot (F5) e observando o comportamento. Cada task tem uma seção "Como verificar" que descreve exatamente o que você deve ver na tela.

---

## Task 0: Instalação do Godot e setup inicial

**Files:** N/A (instalação de ferramentas)

- [ ] **Step 1: Baixar e instalar Godot 4.x**

Acesse https://godotengine.org/download/macos/ e baixe a versão **Godot 4 (Standard)** para macOS. Não baixe a versão `.NET`/`C#` — vamos usar GDScript.

Extraia o arquivo `.zip`. Mova `Godot.app` para `/Applications`.

- [ ] **Step 2: Abrir Godot pela primeira vez**

Dê duplo clique em `Godot.app`. Se macOS bloquear ("aplicativo não verificado"), vá em **Preferências do Sistema → Privacidade e Segurança → Abrir Mesmo Assim**.

- [ ] **Step 3: Inicializar git no diretório do projeto**

```bash
cd /Users/gabrielamenegaz/Desktop/MVP_JOGO
git init
```

- [ ] **Step 4: Criar `.gitignore` para Godot**

Crie o arquivo `/Users/gabrielamenegaz/Desktop/MVP_JOGO/.gitignore`:

```
# Godot 4+ specific ignores
.godot/
.import/

# macOS
.DS_Store

# Editor backups
*.tmp
*.bak
```

- [ ] **Step 5: Commit inicial**

```bash
git add .gitignore docs/
git commit -m "chore: inicializa projeto com spec, plano e gitignore"
```

**Como verificar:** Godot abre na tela "Project Manager". `git status` mostra working tree clean.

---

## Task 1: Criar projeto Godot e estrutura de pastas

**Files:**
- Create: `project.godot` (gerado pelo Godot)
- Create: estrutura de pastas em `res://`

- [ ] **Step 1: Criar novo projeto no Godot**

Na tela "Project Manager" do Godot, clique em **+ New Project**:
- **Project Name:** `Branca de Neve - As Sete Missoes`
- **Project Path:** `/Users/gabrielamenegaz/Desktop/MVP_JOGO`
- **Renderer:** `Compatibility` (mais leve para 2D)
- Clique **Create & Edit**

- [ ] **Step 2: Criar estrutura de pastas**

Dentro do Godot, no painel **FileSystem** (canto inferior esquerdo), clique com botão direito em `res://` → **New Folder**. Crie estas pastas (uma por uma):

```
res://scenes
res://scenes/player
res://scenes/enemies
res://scenes/items
res://scenes/projectiles
res://scenes/npcs
res://scenes/levels
res://scenes/ui
res://scripts
res://scripts/autoloads
res://assets
res://assets/placeholders
```

- [ ] **Step 3: Configurar resolução base do jogo**

Vá em **Project → Project Settings → Display → Window**:
- **Viewport Width:** `640`
- **Viewport Height:** `360`
- **Stretch Mode:** `viewport`
- **Stretch Aspect:** `keep`

Isso dá uma resolução pixel-art-friendly que escala bem.

- [ ] **Step 4: Configurar Input Map**

Em **Project → Project Settings → Input Map** (tab), adicione estas ações (campo "Add New Action"):

- `move_right` → tecla `Right Arrow` (clique + → Key → seta direita)
- `move_left` → tecla `Left Arrow`
- `jump` → tecla `Space`
- `crouch` → tecla `Down Arrow`
- `attack` → tecla `Z`

Clique **Save** e feche.

- [ ] **Step 5: Commit**

```bash
git add project.godot icon.svg
git commit -m "chore: cria projeto Godot e estrutura de pastas"
```

**Como verificar:** No painel FileSystem você vê todas as pastas criadas. Em Project Settings → Input Map você vê as 5 ações listadas.

---

## Task 2: Player com movimentação básica (andar + pular)

**Files:**
- Create: `res://scenes/player/player.tscn`
- Create: `res://scenes/player/player.gd`

- [ ] **Step 1: Criar cena do Player**

Clique em **Scene → New Scene**. No painel **Scene** (esquerda), clique em **Other Node** → busque `CharacterBody2D` → **Create**.

Renomeie o nó para `Player` (duplo clique no nome).

- [ ] **Step 2: Adicionar Sprite2D (placeholder visual)**

Clique direito em `Player` → **Add Child Node** → busque `Sprite2D` → **Create**.

Selecione o `Sprite2D`. No painel **Inspector** (direita):
- **Texture:** clique no campo → **New PlaceholderTexture2D**.
- Expanda **PlaceholderTexture2D** → **Size:** `Vector2(32, 48)`.
- Em **CanvasItem → Modulate:** clique no campo de cor → escolha amarelo (`#FFD700`).

- [ ] **Step 3: Adicionar CollisionShape2D**

Clique direito em `Player` → **Add Child Node** → `CollisionShape2D` → **Create**.

No Inspector:
- **Shape:** clique em campo → **New RectangleShape2D**.
- Expanda → **Size:** `Vector2(32, 48)`.

- [ ] **Step 4: Salvar a cena**

`Cmd+S`. Salve como `res://scenes/player/player.tscn`.

- [ ] **Step 5: Criar script do Player**

Selecione o nó `Player` na cena. No topo do painel Scene, clique no ícone de **Attach Script** (papel com clip).

- **Path:** `res://scenes/player/player.gd`
- **Template:** Empty
- Clique **Create**.

Substitua o conteúdo do script por:

```gdscript
extends CharacterBody2D

const SPEED: float = 200.0
const JUMP_VELOCITY: float = -400.0
const GRAVITY: float = 980.0

func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Pulo
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movimento horizontal
	var direction: float = Input.get_axis("move_left", "move_right")
	if direction != 0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
```

- [ ] **Step 6: Criar cena Main com chão de teste**

**Scene → New Scene**. Adicione **Node2D** raiz, renomeie para `Main`.

Adicione filho `StaticBody2D` (chão temporário). No `StaticBody2D`:
- Adicione filho `ColorRect`: **Color = marrom**, **Size = (1280, 50)**, **Position = (0, 0)**
- Adicione filho `CollisionShape2D`: **Shape = New RectangleShape2D**, **Size = (1280, 50)**, **Position = (640, 25)**

Mova o `StaticBody2D` para Y=310 (Position).

Agora instancie o player: clique direito em `Main` → **Instantiate Child Scene** → selecione `player.tscn`. Posicione o player em (300, 200).

Salve a cena como `res://scenes/main.tscn`.

- [ ] **Step 7: Definir main.tscn como cena principal**

**Project → Project Settings → Application → Run → Main Scene** → selecione `res://scenes/main.tscn`.

- [ ] **Step 8: Rodar e verificar**

Pressione **F5** (ou botão Play). O jogo abre numa janela.

**Como verificar:**
- Retângulo amarelo aparece no chão marrom
- ←/→ movem o personagem
- Espaço faz pular
- Personagem cai por gravidade e fica no chão

- [ ] **Step 9: Commit**

```bash
git add scenes/ project.godot
git commit -m "feat: player com movimentação básica (andar e pular)"
```

---

## Task 3: TileMap para o nível e câmera

**Files:**
- Create: `res://scenes/levels/level_1.tscn`
- Modify: `res://scenes/main.tscn`

- [ ] **Step 1: Criar TileSet (conjunto de tiles)**

Você precisa de uma imagem de tiles primeiro. Crie um placeholder:

Abra o **Preview de imagens** do macOS, crie uma imagem 64×64 pixels (ou use qualquer software). Pinte:
- Pixels 0-31 (primeiros 32 horizontais), 0-31 verticais: **marrom** (chão)
- Pixels 32-63 horizontais, 0-31 verticais: **verde** (plataforma)

Salve como `res://assets/placeholders/tiles.png`.

(Se preferir, baixe qualquer placeholder gratuito de tileset 32px e renomeie para `tiles.png`.)

- [ ] **Step 2: Criar cena Level1**

**Scene → New Scene** → adicione `Node2D` raiz, renomeie `Level1`.

Adicione filho `TileMap`. Selecione o TileMap.

No Inspector → **Tile Set** → **New TileSet**. Clique no TileSet criado para expandir.

- [ ] **Step 3: Configurar TileSet**

No painel inferior, abrirá o editor de TileSet. Na aba **TileSet**:

- Clique **+** → **Atlas** → selecione `tiles.png`.
- Texture Region Size: `32 x 32`.
- Confirme criando atlas.

Mude para aba **TileMap** (painel inferior). Adicione um **Physics Layer** (canto inferior direito → Add Element).

Volte na aba **TileSet** → selecione cada tile → na seção **Physics → Layer 0**, desenhe o polígono de colisão clicando nos 4 cantos do tile.

- [ ] **Step 4: Pintar chão básico**

Na aba TileMap (painel inferior), selecione o atlas → escolha o tile marrom → pinte uma linha horizontal de tiles na altura Y=10 (do tile 0 ao 40 aproximadamente).

Faça pequenos saltos de plataformas adicionais para testar.

- [ ] **Step 5: Substituir chão temporário do Main**

Abra `scenes/main.tscn`. Delete o `StaticBody2D` temporário.

Instancie `Level1` em `Main`: clique direito em `Main` → **Instantiate Child Scene** → `level_1.tscn`.

Reposicione o player se necessário (acima do chão do TileMap).

- [ ] **Step 6: Adicionar Camera2D ao Player**

Abra `scenes/player/player.tscn`. Adicione filho `Camera2D` ao nó `Player`.

No Inspector da Camera2D:
- **Position Smoothing → Enabled:** true
- **Position Smoothing → Speed:** 5.0
- **Limit → Left:** 0
- **Limit → Top:** -200
- **Limit → Right:** 5000  *(ajustar quando o nível tiver tamanho final)*
- **Limit → Bottom:** 400

- [ ] **Step 7: Testar**

F5. **Como verificar:**
- Player anda sobre o TileMap
- A câmera segue o player suavemente
- Câmera para nos limites definidos

- [ ] **Step 8: Commit**

```bash
git add .
git commit -m "feat: TileMap básico e câmera seguindo o player"
```

---

## Task 4: Player — Agachar

**Files:**
- Modify: `res://scenes/player/player.tscn`
- Modify: `res://scenes/player/player.gd`

- [ ] **Step 1: Adicionar segunda CollisionShape para agachado**

Abra `player.tscn`. Selecione `Player`. Adicione novo `CollisionShape2D` filho, renomeie `CollisionCrouch`.

- **Shape:** New RectangleShape2D, Size = `(32, 24)`
- **Position:** `(0, 12)` (alinhado embaixo)
- **Disabled:** true (inicia desativado)

Renomeie o `CollisionShape2D` original para `CollisionStanding`.

- [ ] **Step 2: Atualizar script para agachar**

Substitua o conteúdo de `player.gd`:

```gdscript
extends CharacterBody2D

const SPEED: float = 200.0
const CROUCH_SPEED: float = 80.0
const JUMP_VELOCITY: float = -400.0
const GRAVITY: float = 980.0

@onready var collision_standing: CollisionShape2D = $CollisionStanding
@onready var collision_crouch: CollisionShape2D = $CollisionCrouch
@onready var sprite: Sprite2D = $Sprite2D

var is_crouching: bool = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Agachar (apenas no chão)
	is_crouching = Input.is_action_pressed("crouch") and is_on_floor()
	_update_crouch_state()

	# Pulo (não pode pular agachado)
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		velocity.y = JUMP_VELOCITY

	# Movimento horizontal
	var direction: float = Input.get_axis("move_left", "move_right")
	var current_speed: float = CROUCH_SPEED if is_crouching else SPEED
	if direction != 0:
		velocity.x = direction * current_speed
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	move_and_slide()

func _update_crouch_state() -> void:
	collision_standing.disabled = is_crouching
	collision_crouch.disabled = not is_crouching
	# Encolhe o sprite visualmente
	sprite.scale.y = 0.5 if is_crouching else 1.0
	sprite.position.y = 12 if is_crouching else 0
```

- [ ] **Step 3: Testar**

F5. **Como verificar:**
- ↓ agacha o personagem (sprite achata visualmente)
- Não pula enquanto agachado
- Anda mais devagar agachado
- Solta ↓ → volta a ficar em pé
- Sprite vira ao mover para esquerda/direita

- [ ] **Step 4: Commit**

```bash
git add scenes/player/
git commit -m "feat: player agacha e vira ao mudar direção"
```

---

## Task 5: GameManager autoload

**Files:**
- Create: `res://scripts/autoloads/game_manager.gd`
- Modify: `project.godot` (via Project Settings)

- [ ] **Step 1: Criar script GameManager**

Crie `res://scripts/autoloads/game_manager.gd`:

```gdscript
extends Node

signal score_changed(new_score: int)
signal health_changed(new_health: int)
signal power_up_changed(type: int, time_left: float)
signal game_over_triggered
signal victory_triggered

enum PowerUpType { NONE, POTION, FLOWER }

const MAX_HEALTH: int = 3
const POTION_DURATION: float = 8.0
const FLOWER_DURATION: float = 15.0

var score: int = 0
var current_health: int = MAX_HEALTH
var active_power_up: PowerUpType = PowerUpType.NONE
var power_up_time_left: float = 0.0

func _process(delta: float) -> void:
	if active_power_up != PowerUpType.NONE:
		power_up_time_left -= delta
		power_up_changed.emit(active_power_up, power_up_time_left)
		if power_up_time_left <= 0:
			deactivate_power_up()

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func take_damage(amount: int) -> void:
	if active_power_up == PowerUpType.POTION:
		return  # Invulnerável
	current_health -= amount
	health_changed.emit(current_health)
	if current_health <= 0:
		game_over_triggered.emit()

func heal(amount: int) -> void:
	current_health = min(current_health + amount, MAX_HEALTH)
	health_changed.emit(current_health)

func activate_power_up(type: PowerUpType) -> void:
	active_power_up = type
	power_up_time_left = POTION_DURATION if type == PowerUpType.POTION else FLOWER_DURATION
	power_up_changed.emit(active_power_up, power_up_time_left)

func deactivate_power_up() -> void:
	active_power_up = PowerUpType.NONE
	power_up_time_left = 0.0
	power_up_changed.emit(PowerUpType.NONE, 0.0)

func has_flower() -> bool:
	return active_power_up == PowerUpType.FLOWER

func reset() -> void:
	score = 0
	current_health = MAX_HEALTH
	active_power_up = PowerUpType.NONE
	power_up_time_left = 0.0
	score_changed.emit(score)
	health_changed.emit(current_health)
	power_up_changed.emit(PowerUpType.NONE, 0.0)

func trigger_victory() -> void:
	victory_triggered.emit()
```

- [ ] **Step 2: Registrar como Autoload**

**Project → Project Settings → Autoload (tab)**:
- **Path:** `res://scripts/autoloads/game_manager.gd`
- **Node Name:** `GameManager`
- Clique **Add**
- Confirme que `Enable` está marcado

- [ ] **Step 3: Testar acesso**

Abra `player.gd`, adicione temporariamente no final do `_physics_process`:

```gdscript
	if Input.is_action_just_pressed("attack"):
		GameManager.add_score(1)
		print("Score:", GameManager.score)
```

F5 e pressione Z. **Como verificar:** No painel Output do Godot, aparece "Score: 1", "Score: 2"...

Depois remova essas 3 linhas de teste.

- [ ] **Step 4: Commit**

```bash
git add scripts/ project.godot
git commit -m "feat: GameManager autoload com estado global"
```

---

## Task 6: HUD (vida + pontuação + power-up)

**Files:**
- Create: `res://scenes/ui/hud.tscn`
- Create: `res://scenes/ui/hud.gd`
- Modify: `res://scenes/main.tscn`

- [ ] **Step 1: Criar cena HUD**

Nova cena. Nó raiz: `CanvasLayer`. Renomeie `HUD`.

Estrutura:
```
HUD (CanvasLayer)
└── MarginContainer
    └── HBoxContainer
        ├── HealthLabel (Label) - texto "Vida: 3"
        ├── ScoreLabel (Label) - texto "Joias: 0"
        └── PowerUpLabel (Label) - texto "" (vazio)
```

Adicione `MarginContainer`. No Inspector → **Theme Overrides → Constants → Margin Top:** 10, **Margin Left:** 10.

Adicione `HBoxContainer` filho. No Inspector → **Theme Overrides → Constants → Separation:** 40.

Adicione 3 `Label` filhos do HBoxContainer:
- `HealthLabel`: text = "Vida: 3"
- `ScoreLabel`: text = "Joias: 0"
- `PowerUpLabel`: text = ""

Salve como `res://scenes/ui/hud.tscn`.

- [ ] **Step 2: Criar script HUD**

Attach script no nó raiz `HUD`. Path: `res://scenes/ui/hud.gd`.

```gdscript
extends CanvasLayer

@onready var health_label: Label = $MarginContainer/HBoxContainer/HealthLabel
@onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var power_up_label: Label = $MarginContainer/HBoxContainer/PowerUpLabel

func _ready() -> void:
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.power_up_changed.connect(_on_power_up_changed)
	_on_health_changed(GameManager.current_health)
	_on_score_changed(GameManager.score)

func _on_health_changed(new_health: int) -> void:
	health_label.text = "Vida: %d" % new_health

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Joias: %d" % new_score

func _on_power_up_changed(type: int, time_left: float) -> void:
	match type:
		GameManager.PowerUpType.NONE:
			power_up_label.text = ""
		GameManager.PowerUpType.POTION:
			power_up_label.text = "Poção: %.1fs" % time_left
		GameManager.PowerUpType.FLOWER:
			power_up_label.text = "Flor: %.1fs" % time_left
```

- [ ] **Step 3: Instanciar HUD no Main**

Abra `main.tscn`. Clique direito em `Main` → **Instantiate Child Scene** → `hud.tscn`.

- [ ] **Step 4: Testar**

F5. **Como verificar:**
- Topo da tela mostra "Vida: 3" e "Joias: 0"
- Power-up vazio (ainda não temos)

- [ ] **Step 5: Commit**

```bash
git add scenes/ui/ scenes/main.tscn
git commit -m "feat: HUD com vida, pontuação e power-up ativo"
```

---

## Task 7: Joia coletável

**Files:**
- Create: `res://scenes/items/jewel.tscn`
- Create: `res://scenes/items/jewel.gd`
- Modify: `res://scenes/main.tscn`

- [ ] **Step 1: Criar cena Jewel**

Nova cena. Raiz: `Area2D`. Renomeie `Jewel`.

Filhos:
- `Sprite2D`: Texture = New PlaceholderTexture2D, Size = (16, 16), Modulate = azul claro (`#00BFFF`)
- `CollisionShape2D`: New RectangleShape2D, Size = (16, 16)

- [ ] **Step 2: Configurar layer de colisão**

Selecione `Jewel` (raiz Area2D). Inspector → **Collision → Layer:** desmarque layer 1, marque layer 5 (Pickups). **Mask:** desmarque tudo, marque layer 2 (Player).

(Layers no Godot 4 são desmarcadas/marcadas em uma grade de bits. Use o ícone "..." ao lado de Layer/Mask se quiser nomeá-las.)

- [ ] **Step 3: Configurar layer do Player**

Abra `player.tscn`. Selecione `Player`. Inspector → **Collision → Layer:** desmarque layer 1, marque layer 2. **Mask:** marque layer 1 (World) e layer 5 (Pickups).

- [ ] **Step 4: Criar script jewel.gd**

```gdscript
extends Area2D

const SCORE_VALUE: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.add_score(SCORE_VALUE)
		queue_free()
```

Salve como `res://scenes/items/jewel.tscn`.

- [ ] **Step 5: Adicionar player ao group "player"**

Abra `player.tscn`. Selecione `Player`. No painel **Node** (direita, ao lado do Inspector) → tab **Groups** → digite `player` → **Add**.

- [ ] **Step 6: Instanciar Joias no nível**

Abra `main.tscn`. Instancie 3 joias em posições visíveis acima do chão (clique direito em Main → Instantiate Child Scene → jewel.tscn). Espalhe.

- [ ] **Step 7: Testar**

F5. **Como verificar:**
- Joias azuis visíveis no nível
- Andar por cima → joia desaparece, HUD "Joias: X" incrementa

- [ ] **Step 8: Commit**

```bash
git add scenes/items/ scenes/player/ scenes/main.tscn
git commit -m "feat: joia coletável com pontuação"
```

---

## Task 8: Player toma dano

**Files:**
- Modify: `res://scenes/player/player.gd`
- Modify: `res://scenes/player/player.tscn`

- [ ] **Step 1: Adicionar Timer de invulnerabilidade**

Abra `player.tscn`. Adicione filho `Timer` ao `Player`, renomeie `InvulTimer`:
- **Wait Time:** 1.0
- **One Shot:** true

- [ ] **Step 2: Atualizar player.gd com sistema de dano**

Substitua `player.gd`:

```gdscript
extends CharacterBody2D

const SPEED: float = 200.0
const CROUCH_SPEED: float = 80.0
const JUMP_VELOCITY: float = -400.0
const GRAVITY: float = 980.0

@onready var collision_standing: CollisionShape2D = $CollisionStanding
@onready var collision_crouch: CollisionShape2D = $CollisionCrouch
@onready var sprite: Sprite2D = $Sprite2D
@onready var invul_timer: Timer = $InvulTimer

var is_crouching: bool = false
var is_invulnerable: bool = false

func _ready() -> void:
	invul_timer.timeout.connect(_on_invul_timeout)
	GameManager.game_over_triggered.connect(_on_game_over)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	is_crouching = Input.is_action_pressed("crouch") and is_on_floor()
	_update_crouch_state()

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		velocity.y = JUMP_VELOCITY

	var direction: float = Input.get_axis("move_left", "move_right")
	var current_speed: float = CROUCH_SPEED if is_crouching else SPEED
	if direction != 0:
		velocity.x = direction * current_speed
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	move_and_slide()

	# Morte por queda
	if global_position.y > 600:
		GameManager.take_damage(GameManager.current_health)  # mata

func _update_crouch_state() -> void:
	collision_standing.disabled = is_crouching
	collision_crouch.disabled = not is_crouching
	sprite.scale.y = 0.5 if is_crouching else 1.0
	sprite.position.y = 12 if is_crouching else 0

func take_damage(amount: int = 1) -> void:
	if is_invulnerable:
		return
	GameManager.take_damage(amount)
	is_invulnerable = true
	invul_timer.start()
	_start_blink()

func _start_blink() -> void:
	var tween: Tween = create_tween().set_loops(5)
	tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.1)

func _on_invul_timeout() -> void:
	is_invulnerable = false
	sprite.modulate.a = 1.0

func _on_game_over() -> void:
	set_physics_process(false)
	# Próxima task: mostrar tela Game Over
```

- [ ] **Step 3: Testar manualmente o sistema de dano**

Adicione temporariamente em `_physics_process` antes do `move_and_slide`:

```gdscript
	if Input.is_action_just_pressed("attack"):
		take_damage(1)
```

F5. Pressione Z. **Como verificar:**
- Sprite pisca por 1 segundo
- HUD "Vida: 2", "Vida: 1", "Vida: 0"
- Apertar Z quando invulnerável não tira vida
- Vida = 0: player para de se mover

Remova essas linhas de teste.

- [ ] **Step 4: Commit**

```bash
git add scenes/player/
git commit -m "feat: player toma dano com invulnerabilidade e pisca"
```

---

## Task 9: Inimigo Esquilo

**Files:**
- Create: `res://scenes/enemies/squirrel.tscn`
- Create: `res://scenes/enemies/squirrel.gd`

- [ ] **Step 1: Criar cena Squirrel**

Nova cena. Raiz: `CharacterBody2D`. Renomeie `Squirrel`.

Estrutura:
```
Squirrel (CharacterBody2D)
├── Sprite2D (placeholder marrom 24×24)
├── CollisionShape2D (RectangleShape2D, 24×24)
├── StompArea (Area2D) - detector de "pulou em cima"
│   └── CollisionShape2D (RectangleShape2D, Size = 20×6, Position = 0,-12)
├── BodyArea (Area2D) - detector de "encostou de lado"
│   └── CollisionShape2D (RectangleShape2D, 24×18, Position = 0,3)
└── EdgeRay (RayCast2D) - detecta borda do platô
```

Configurações:
- **EdgeRay:** Position = (12, 0), Target Position = (0, 30). Marque **Enabled**.
- **Sprite2D:** Modulate = marrom (`#8B4513`).

**Collision Layers:**
- `Squirrel` (raiz): Layer 3 (Enemies), Mask 1 (World)
- `StompArea`: Layer 3, Mask 2 (Player)
- `BodyArea`: Layer 3, Mask 2 (Player)

- [ ] **Step 2: Criar squirrel.gd**

Attach script. Path: `res://scenes/enemies/squirrel.gd`.

```gdscript
extends CharacterBody2D

const SPEED: float = 80.0
const GRAVITY: float = 980.0
const SCORE_VALUE: int = 5

@onready var sprite: Sprite2D = $Sprite2D
@onready var stomp_area: Area2D = $StompArea
@onready var body_area: Area2D = $BodyArea
@onready var edge_ray: RayCast2D = $EdgeRay

var direction: int = 1  # 1 = direita, -1 = esquerda
var is_dead: bool = false

func _ready() -> void:
	stomp_area.body_entered.connect(_on_stomp)
	body_area.body_entered.connect(_on_body_hit)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Vira se bater em parede ou ver borda
	if is_on_wall() or (is_on_floor() and not edge_ray.is_colliding()):
		_flip_direction()

	velocity.x = direction * SPEED
	move_and_slide()

func _flip_direction() -> void:
	direction *= -1
	sprite.flip_h = direction < 0
	edge_ray.position.x *= -1

func _on_stomp(body: Node2D) -> void:
	if is_dead:
		return
	if body.is_in_group("player"):
		# Confirma que veio de cima
		var player_velocity: Vector2 = body.velocity
		if player_velocity.y > 0:
			_die()
			# Faz o player quicar
			body.velocity.y = -300

func _on_body_hit(body: Node2D) -> void:
	if is_dead:
		return
	if body.is_in_group("player"):
		body.take_damage(1)

func _die() -> void:
	is_dead = true
	GameManager.add_score(SCORE_VALUE)
	# Animação simples de morte
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)
```

- [ ] **Step 3: Instanciar Esquilo no nível**

Abra `main.tscn`. Instancie `squirrel.tscn` em algum lugar do chão.

- [ ] **Step 4: Testar**

F5. **Como verificar:**
- Esquilo anda em linha reta
- Vira ao bater em parede
- Vira ao chegar na borda de uma plataforma (não cai)
- Player encosta de lado → toma dano (pisca)
- Player pula em cima → esquilo desaparece, player quica, score +5

- [ ] **Step 5: Commit**

```bash
git add scenes/enemies/squirrel.tscn scenes/enemies/squirrel.gd scenes/main.tscn
git commit -m "feat: inimigo esquilo com IA básica e derrota por stomp"
```

---

## Task 10: Inimigo Sapo

**Files:**
- Create: `res://scenes/enemies/frog.tscn`
- Create: `res://scenes/enemies/frog.gd`

- [ ] **Step 1: Criar cena Frog**

Nova cena. Raiz: `CharacterBody2D`. Renomeie `Frog`.

Estrutura idêntica ao Squirrel:
```
Frog (CharacterBody2D)
├── Sprite2D (28×28, modulate verde escuro #228B22)
├── CollisionShape2D (28×28)
├── StompArea (Area2D)
│   └── CollisionShape2D (24×6, Position = 0,-14)
├── BodyArea (Area2D)
│   └── CollisionShape2D (28×22, Position = 0,3)
└── IdleTimer (Timer) - 1.5s, One Shot
```

**Collision Layers** iguais ao Squirrel.

- [ ] **Step 2: Criar frog.gd**

```gdscript
extends CharacterBody2D

const JUMP_VELOCITY: float = -300.0
const JUMP_HORIZONTAL: float = 60.0
const GRAVITY: float = 980.0
const SCORE_VALUE: int = 5
const IDLE_DURATION: float = 1.5

@onready var sprite: Sprite2D = $Sprite2D
@onready var stomp_area: Area2D = $StompArea
@onready var body_area: Area2D = $BodyArea
@onready var idle_timer: Timer = $IdleTimer

var direction: int = 1
var is_dead: bool = false
var is_jumping: bool = false

func _ready() -> void:
	stomp_area.body_entered.connect(_on_stomp)
	body_area.body_entered.connect(_on_body_hit)
	idle_timer.timeout.connect(_on_idle_timeout)
	idle_timer.start(IDLE_DURATION)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		if is_jumping:
			is_jumping = false
			velocity.x = 0
			idle_timer.start(IDLE_DURATION)

	move_and_slide()

func _on_idle_timeout() -> void:
	if is_dead or not is_on_floor():
		return
	# Decide direção (segue o player se próximo, senão alterna)
	var player: Node2D = get_tree().get_first_node_in_group("player")
	if player:
		direction = 1 if player.global_position.x > global_position.x else -1
		sprite.flip_h = direction < 0
	velocity.y = JUMP_VELOCITY
	velocity.x = direction * JUMP_HORIZONTAL
	is_jumping = true

func _on_stomp(body: Node2D) -> void:
	if is_dead or is_jumping:
		return  # Só pode ser stompado no chão
	if body.is_in_group("player") and body.velocity.y > 0:
		_die()
		body.velocity.y = -300

func _on_body_hit(body: Node2D) -> void:
	if is_dead:
		return
	if body.is_in_group("player"):
		body.take_damage(1)

func _die() -> void:
	is_dead = true
	GameManager.add_score(SCORE_VALUE)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)
```

- [ ] **Step 3: Instanciar Sapo no nível e testar**

Instancie em `main.tscn`. F5.

**Como verificar:**
- Sapo fica parado, depois pula em direção ao player
- Pular nele durante o pulo NÃO o derrota
- Pular nele quando está no chão → derrotado, score +5
- Encostar de lado → dano

- [ ] **Step 4: Commit**

```bash
git add scenes/enemies/frog.tscn scenes/enemies/frog.gd scenes/main.tscn
git commit -m "feat: inimigo sapo com ciclo idle/jump e derrota condicional"
```

---

## Task 11: Power-up Maçã (cura)

**Files:**
- Create: `res://scenes/items/apple.tscn`
- Create: `res://scenes/items/apple.gd`

- [ ] **Step 1: Criar cena Apple**

Nova cena. Raiz: `Area2D`. Renomeie `Apple`.

Filhos:
- `Sprite2D` (20×20, modulate vermelho `#FF0000`)
- `CollisionShape2D` (RectangleShape2D, 20×20)

**Layer/Mask** iguais à Jewel (Layer 5, Mask 2).

- [ ] **Step 2: Criar apple.gd**

```gdscript
extends Area2D

const SCORE_VALUE: int = 10

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.heal(1)
		GameManager.add_score(SCORE_VALUE)
		queue_free()
```

- [ ] **Step 3: Testar**

Instancie Apple em `main.tscn`. Coloque dois inimigos pra perder vida primeiro.

F5. **Como verificar:**
- Perca 1 vida tocando inimigo
- Pegue maçã → "Vida: 3", score sobe 10

- [ ] **Step 4: Commit**

```bash
git add scenes/items/apple.tscn scenes/items/apple.gd scenes/main.tscn
git commit -m "feat: power-up Maçã (cura)"
```

---

## Task 12: Power-up Poção (invulnerabilidade)

**Files:**
- Create: `res://scenes/items/potion.tscn`
- Create: `res://scenes/items/potion.gd`

- [ ] **Step 1: Criar cena Potion**

Igual à Apple, mas:
- Sprite Modulate = verde claro (`#7CFC00`)

- [ ] **Step 2: Criar potion.gd**

```gdscript
extends Area2D

const SCORE_VALUE: int = 10

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.activate_power_up(GameManager.PowerUpType.POTION)
		GameManager.add_score(SCORE_VALUE)
		queue_free()
```

- [ ] **Step 3: Indicar invulnerabilidade visualmente no player**

Abra `player.gd`. Adicione no final do `_physics_process`:

```gdscript
	# Visual de invencibilidade da poção
	if GameManager.active_power_up == GameManager.PowerUpType.POTION:
		sprite.modulate = Color(0.7, 1.0, 0.7)
	elif not is_invulnerable:
		sprite.modulate = Color.WHITE
```

- [ ] **Step 4: Testar**

Instancie Potion em `main.tscn`. F5.

**Como verificar:**
- Pegar poção → player fica esverdeado, HUD mostra "Poção: 8.0s" decrescendo
- Tocar inimigo → não toma dano
- Após 8s → volta cor normal, HUD limpa

- [ ] **Step 5: Commit**

```bash
git add scenes/items/potion.tscn scenes/items/potion.gd scenes/player/player.gd scenes/main.tscn
git commit -m "feat: power-up Poção (invulnerabilidade temporária)"
```

---

## Task 13: Player — Ataque corpo-a-corpo

**Files:**
- Modify: `res://scenes/player/player.tscn`
- Modify: `res://scenes/player/player.gd`

- [ ] **Step 1: Adicionar AttackHitbox**

Abra `player.tscn`. Adicione filho `Area2D` ao `Player`, renomeie `AttackHitbox`.

Filho do AttackHitbox: `CollisionShape2D`:
- Shape = New RectangleShape2D
- Size = (28, 32)
- Position = (24, 0)

Configure AttackHitbox:
- **Monitoring:** true
- **Monitorable:** true
- **Layer:** 4 (PlayerHitbox), **Mask:** 3 (Enemies)
- Adicione filho `CollisionShape2D` (já feito acima)
- **No Inspector:** desmarque "Monitoring" inicialmente — vamos ativar via código

Adicione também `Timer` filho do `Player`, renomeie `AttackTimer`:
- **Wait Time:** 0.2
- **One Shot:** true

- [ ] **Step 2: Atualizar player.gd**

Adicione no topo (após outros `@onready`):

```gdscript
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_timer: Timer = $AttackTimer

var is_attacking: bool = false
```

No `_ready`, adicione:

```gdscript
	attack_timer.timeout.connect(_on_attack_finished)
	attack_hitbox.monitoring = false
	attack_hitbox.body_entered.connect(_on_attack_hit)
```

No `_physics_process`, adicione antes de `move_and_slide()`:

```gdscript
	if Input.is_action_just_pressed("attack") and not is_attacking:
		_perform_attack()
```

Adicione métodos novos:

```gdscript
func _perform_attack() -> void:
	if GameManager.has_flower():
		_shoot_projectile()  # implementado em task 14
		return
	is_attacking = true
	attack_hitbox.monitoring = true
	# Posicionar hitbox de acordo com direção
	attack_hitbox.position.x = -24 if sprite.flip_h else 24
	attack_timer.start()

func _on_attack_finished() -> void:
	is_attacking = false
	attack_hitbox.monitoring = false

func _on_attack_hit(body: Node2D) -> void:
	if body.has_method("_die"):
		body._die()

func _shoot_projectile() -> void:
	pass  # implementado em task 14
```

- [ ] **Step 3: Testar com Esquilo**

F5. **Como verificar:**
- Z faz a hitbox aparecer por 0.2s na frente
- Encostar Z perto de Esquilo → esquilo morre

- [ ] **Step 4: Commit**

```bash
git add scenes/player/
git commit -m "feat: player faz ataque corpo-a-corpo com tecla Z"
```

---

## Task 14: Projétil e Power-up Flor

**Files:**
- Create: `res://scenes/projectiles/projectile.tscn`
- Create: `res://scenes/projectiles/projectile.gd`
- Create: `res://scenes/items/flower.tscn`
- Create: `res://scenes/items/flower.gd`
- Modify: `res://scenes/player/player.gd`

- [ ] **Step 1: Criar cena Projectile**

Nova cena. Raiz: `Area2D`. Renomeie `Projectile`.

Filhos:
- `Sprite2D` (8×8, modulate rosa `#FF69B4`)
- `CollisionShape2D` (CircleShape2D, radius 4)

**Layer/Mask:** Layer 6 (Projectiles), Mask 1 (World) + 3 (Enemies) + 2 (Player).

- [ ] **Step 2: Criar projectile.gd**

```gdscript
extends Area2D

const SPEED: float = 400.0
const LIFETIME: float = 2.0

var direction: int = 1  # 1 ou -1
var damage_source: String = "player"  # "player" ou "mirror"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	# Auto-destrói após LIFETIME
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	# Player só toma dano de projétil refletido
	if body.is_in_group("player") and damage_source == "mirror":
		body.take_damage(1)
		queue_free()
		return
	# Inimigos que têm _die (Squirrel, Frog)
	if body.has_method("_die") and damage_source == "player":
		body._die()
		queue_free()
		return
	# Bateu em parede/TileMap
	if body is TileMap or body is StaticBody2D:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	# Espelho reflete (implementado na task 15)
	if area.is_in_group("mirror") and damage_source == "player":
		direction *= -1
		damage_source = "mirror"
```

Salve como `res://scenes/projectiles/projectile.tscn`.

- [ ] **Step 3: Criar cena Flower**

Igual ao Potion, mas:
- Sprite Modulate = rosa (`#FF69B4`)

Salve como `res://scenes/items/flower.tscn`.

- [ ] **Step 4: Criar flower.gd**

```gdscript
extends Area2D

const SCORE_VALUE: int = 10

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.activate_power_up(GameManager.PowerUpType.FLOWER)
		GameManager.add_score(SCORE_VALUE)
		queue_free()
```

- [ ] **Step 5: Implementar `_shoot_projectile` no player**

Em `player.gd`, no topo adicione:

```gdscript
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/projectile.tscn")
```

Substitua o método vazio `_shoot_projectile`:

```gdscript
func _shoot_projectile() -> void:
	var p: Area2D = PROJECTILE_SCENE.instantiate()
	p.global_position = global_position
	p.direction = -1 if sprite.flip_h else 1
	get_parent().add_child(p)
	# Flor consome ao tomar dano também — vamos lidar disso na próxima task
```

- [ ] **Step 6: Flor é consumida ao tomar dano**

Em `game_manager.gd`, no método `take_damage`, adicione antes do `current_health -= amount`:

```gdscript
	if active_power_up == PowerUpType.FLOWER:
		deactivate_power_up()
```

Espere — isso conflita com a regra "Poção previne dano". Vamos manter a ordem certa. Substitua o método `take_damage` inteiro:

```gdscript
func take_damage(amount: int) -> void:
	if active_power_up == PowerUpType.POTION:
		return
	if active_power_up == PowerUpType.FLOWER:
		deactivate_power_up()
	current_health -= amount
	health_changed.emit(current_health)
	if current_health <= 0:
		game_over_triggered.emit()
```

- [ ] **Step 7: Testar**

Instancie Flower em `main.tscn`. F5.

**Como verificar:**
- Pegar flor → HUD mostra "Flor: 15s"
- Z dispara projétil rosa
- Projétil acerta inimigo → mata
- Projétil acerta parede → some
- Tomar dano de inimigo → Flor some, vida -1

- [ ] **Step 8: Commit**

```bash
git add scenes/projectiles/ scenes/items/flower.tscn scenes/items/flower.gd scenes/player/player.gd scripts/autoloads/game_manager.gd
git commit -m "feat: power-up Flor e projétil"
```

---

## Task 15: Inimigo Espelho

**Files:**
- Create: `res://scenes/enemies/mirror.tscn`
- Create: `res://scenes/enemies/mirror.gd`

- [ ] **Step 1: Criar cena Mirror**

Nova cena. Raiz: `StaticBody2D`. Renomeie `Mirror`.

Filhos:
- `Sprite2D` (24×40, modulate cinza claro `#C0C0C0`)
- `CollisionShape2D` (RectangleShape2D, 24×40)
- `BodyArea` (Area2D, layer 3, mask 2) — para detectar player encostando
  - filho `CollisionShape2D` (24×40)
- `ReflectArea` (Area2D, layer 3, mask 6) — para detectar projéteis
  - filho `CollisionShape2D` (28×44)

**Importante:** No nó `ReflectArea`, no painel **Node → Groups**, adicione ao group `mirror`.

- [ ] **Step 2: Criar mirror.gd**

Attach ao `Mirror`:

```gdscript
extends StaticBody2D

@onready var body_area: Area2D = $BodyArea

func _ready() -> void:
	body_area.body_entered.connect(_on_body_hit)

func _on_body_hit(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)

# Não tem _die — não pode ser derrotado
```

- [ ] **Step 3: Testar**

Instancie Mirror em `main.tscn`. Pegue Flor antes. F5.

**Como verificar:**
- Z dispara projétil → bate em espelho → vira direção
- Projétil refletido pode acertar Branca de Neve → toma dano
- Encostar no espelho de lado → dano
- Pular em cima do espelho → fica em cima, mas continua tomando dano (esperado: espelho é mortal)

- [ ] **Step 4: Commit**

```bash
git add scenes/enemies/mirror.tscn scenes/enemies/mirror.gd scenes/main.tscn
git commit -m "feat: inimigo espelho que reflete projéteis"
```

---

## Task 16: Dunga e Tela de Vitória

**Files:**
- Create: `res://scenes/npcs/dunga.tscn`
- Create: `res://scenes/npcs/dunga.gd`
- Create: `res://scenes/ui/victory.tscn`
- Create: `res://scenes/ui/victory.gd`
- Modify: `res://scenes/main.tscn`

- [ ] **Step 1: Criar cena Dunga**

Nova cena. Raiz: `Area2D`. Renomeie `Dunga`.

Filhos:
- `Sprite2D` (32×40, modulate roxo `#9370DB`)
- `CollisionShape2D` (32×40)

**Layer:** 5 (Pickups), **Mask:** 2 (Player).

- [ ] **Step 2: Criar dunga.gd**

```gdscript
extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.trigger_victory()
```

- [ ] **Step 3: Criar cena Victory**

Nova cena. Raiz: `CanvasLayer`. Renomeie `Victory`.

Filhos:
- `ColorRect` (cor preta semi-transparente, full rect): Anchor presets → **Full Rect**. Color = (0,0,0,0.7).
- `CenterContainer` (full rect)
  - `VBoxContainer`
    - `Label` text = "Você Venceu!" (font size grande, alignment center)
    - `Label` text = "Joias: 0" (atualiza via script, name = `ScoreLabel`)
    - `Button` text = "Continuar" (name = `ContinueButton`)

Inicialmente, o `Victory` tem **Visible: false**.

- [ ] **Step 4: Criar victory.gd**

```gdscript
extends CanvasLayer

@onready var score_label: Label = $CenterContainer/VBoxContainer/ScoreLabel
@onready var continue_button: Button = $CenterContainer/VBoxContainer/ContinueButton

func _ready() -> void:
	visible = false
	GameManager.victory_triggered.connect(_on_victory)
	continue_button.pressed.connect(_on_continue)

func _on_victory() -> void:
	visible = true
	score_label.text = "Joias coletadas: %d" % GameManager.score
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS  # funciona mesmo com pausa

func _on_continue() -> void:
	get_tree().paused = false
	GameManager.reset()
	get_tree().reload_current_scene()
```

- [ ] **Step 5: Instanciar Dunga e Victory no Main**

Abra `main.tscn`. Instancie `dunga.tscn` no final do nível (longe do spawn). Instancie `victory.tscn` como filho de `Main`.

- [ ] **Step 6: Testar**

F5. Atravesse até o Dunga.

**Como verificar:**
- Tocar Dunga → tela escurece, "Você Venceu!" aparece
- Mostra contagem de joias
- Botão Continuar → reinicia a fase

- [ ] **Step 7: Commit**

```bash
git add scenes/npcs/ scenes/ui/victory.tscn scenes/ui/victory.gd scenes/main.tscn
git commit -m "feat: Dunga (objetivo final) e tela de vitória"
```

---

## Task 17: Tela de Game Over

**Files:**
- Create: `res://scenes/ui/game_over.tscn`
- Create: `res://scenes/ui/game_over.gd`
- Modify: `res://scenes/main.tscn`

- [ ] **Step 1: Criar cena GameOver**

Estrutura idêntica à Victory:
```
GameOver (CanvasLayer)
├── ColorRect (full rect, preto semi-transparente)
└── CenterContainer
    └── VBoxContainer
        ├── Label ("Game Over")
        ├── Label (vazio, name = MessageLabel)
        └── Button ("Tentar de Novo", name = RetryButton)
```

- [ ] **Step 2: Criar game_over.gd**

```gdscript
extends CanvasLayer

@onready var message_label: Label = $CenterContainer/VBoxContainer/MessageLabel
@onready var retry_button: Button = $CenterContainer/VBoxContainer/RetryButton

func _ready() -> void:
	visible = false
	GameManager.game_over_triggered.connect(_on_game_over)
	retry_button.pressed.connect(_on_retry)

func _on_game_over() -> void:
	visible = true
	message_label.text = "Joias coletadas: %d" % GameManager.score
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS

func _on_retry() -> void:
	get_tree().paused = false
	GameManager.reset()
	get_tree().reload_current_scene()
```

- [ ] **Step 3: Instanciar no Main**

Abra `main.tscn`, instancie `game_over.tscn`.

- [ ] **Step 4: Testar**

Em `main.tscn`, posicione vários inimigos no caminho do player.

F5. Deixa o player morrer (3 hits ou cair em buraco).

**Como verificar:**
- Vida=0 → tela "Game Over" aparece
- Mostra pontuação até o momento
- Botão "Tentar de Novo" → fase reinicia, vida volta para 3, score volta a 0

- [ ] **Step 5: Commit**

```bash
git add scenes/ui/game_over.tscn scenes/ui/game_over.gd scenes/main.tscn
git commit -m "feat: tela de Game Over com retry"
```

---

## Task 18: Montagem completa do Nível 1

**Files:**
- Modify: `res://scenes/levels/level_1.tscn`
- Modify: `res://scenes/main.tscn`

- [ ] **Step 1: Limpar entidades de teste do Main**

Abra `main.tscn`. Delete todos os inimigos, joias, power-ups e Dunga de teste. Mantenha apenas: Level1, Player, HUD, Victory, GameOver.

- [ ] **Step 2: Construir TileMap do Nível 1 — Segmento A (Tutorial)**

Abra `level_1.tscn`. Use o TileMap para pintar:

- **Tile (0,10) a (20,10):** chão contínuo (tile marrom)
- **Tile (10,8) a (12,8):** pequena plataforma elevada (tile verde)

Posicione 2 **Jewels** em (5*32, 9*32) e (8*32, 9*32) — flutuando acima do chão.

- [ ] **Step 3: Segmento B (Primeiro inimigo)**

Estenda TileMap:
- **Tile (20,10) a (40,10):** chão continuado
- **Tile (28,7) a (30,7):** plataforma elevada

Instancie:
- 1 **Squirrel** em (25*32, 9*32) andando
- 1 **Apple** em (29*32, 6*32) na plataforma
- 2 **Jewels** em (22*32, 9*32), (38*32, 9*32)

- [ ] **Step 4: Segmento C (Buraco + agachar)**

- **Tile (40,10) a (42,10):** chão antes do buraco
- **Tile (43,10) a (47,10):** REMOVA (buraco — não pinte)
- **Tile (48,10) a (60,10):** chão depois
- **Tile (44,9) e (46,9):** pequenas plataformas no buraco
- **Tile (50,7) a (52,7):** teto baixo (obriga agachar)

Crie um "teto" baixo: pinte tiles em (50,8) e (52,8) também — formando passagem de 1 tile de altura.

Instancie:
- 1 **Squirrel** em (55*32, 9*32)
- 3 **Jewels** em (44*32, 8*32), (46*32, 8*32), (53*32, 9*32)

- [ ] **Step 5: Segmento D (Sapos + Poção)**

- **Tile (60,10) a (80,10):** chão
- **Tile (65,8), (68,7), (72,8), (76,7):** plataformas espalhadas

Instancie:
- 2 **Frogs** em (63*32, 9*32) e (75*32, 9*32)
- 1 **Potion** em (72*32, 7*32)
- 4 **Jewels** em alturas variadas pelas plataformas

- [ ] **Step 6: Segmento E (Espelhos + Flor + Dunga)**

- **Tile (80,10) a (100,10):** chão final
- **Tile (85,8) a (87,8):** pedestal da flor

Instancie:
- 1 **Flower** em (86*32, 7*32)
- 1 **Mirror** em (90*32, 9*32)
- 1 **Squirrel** em (93*32, 9*32)
- 1 **Frog** em (96*32, 9*32)
- 1 **Dunga** em (99*32, 9*32)
- 3 **Jewels** em locais variados

- [ ] **Step 7: Ajustar limites da câmera**

Abra `player.tscn`. Atualize a Camera2D:
- **Limit Right:** `100 * 32 = 3200`
- **Limit Left:** `0`

- [ ] **Step 8: Reposicionar Player no início**

Em `main.tscn`, coloque Player em `(50, 200)`.

- [ ] **Step 9: Testar fluxo completo**

F5. Jogue do início ao fim.

**Como verificar:**
- ✅ Pode coletar todas as joias
- ✅ Pode derrotar inimigos pulando ou atacando
- ✅ Pega Maçã quando precisar curar
- ✅ Pega Poção e fica invencível por 8s
- ✅ Pega Flor e dispara projéteis
- ✅ Espelho reflete projétil
- ✅ Cair em buraco = Game Over
- ✅ Vida 0 = Game Over
- ✅ Tocar Dunga = Vitória
- ✅ Botões de retry e continuar funcionam

- [ ] **Step 10: Commit**

```bash
git add .
git commit -m "feat: layout completo do nível 1 da floresta"
```

---

## Task 19: Polimento final

**Files:** vários

- [ ] **Step 1: Ajustar balanceamento**

Jogue 3x do começo ao fim. Anote o que está difícil/fácil demais. Ajuste:
- `SPEED` do Player se andar muito devagar/rápido
- `JUMP_VELOCITY` se pulo não alcançar plataformas
- `SPEED` do Squirrel se for inviável de evitar
- Posição de inimigos/itens conforme necessário

- [ ] **Step 2: Adicionar título de tela / botão "Iniciar" (opcional)**

Se quiser, crie `res://scenes/ui/main_menu.tscn`:
- CanvasLayer raiz
- Label "Branca de Neve & As Sete Missões"
- Button "Iniciar" → `get_tree().change_scene_to_file("res://scenes/main.tscn")`

Defina `main_menu.tscn` como Main Scene no Project Settings.

- [ ] **Step 3: Verificar que reset funciona**

Morra na fase → Retry → tudo deve estar fresco. Cure pela Maçã, morra, retry: a Maçã deve estar lá de novo.

- [ ] **Step 4: Commit final**

```bash
git add .
git commit -m "polish: ajustes finais de balanceamento e menu inicial"
```

**Como verificar:** Jogo completo, jogável do começo ao fim, com todas as features do PDF aplicadas ao primeiro nível.

---

## Resumo do Plano

| # | Task | Foco |
|---|---|---|
| 0 | Instalação Godot + git | Setup |
| 1 | Projeto + estrutura | Setup |
| 2 | Player anda e pula | Player |
| 3 | TileMap + câmera | Cenário |
| 4 | Player agacha | Player |
| 5 | GameManager autoload | Sistema |
| 6 | HUD | UI |
| 7 | Joia | Coletáveis |
| 8 | Sistema de dano | Player |
| 9 | Esquilo | Inimigo |
| 10 | Sapo | Inimigo |
| 11 | Maçã | Power-up |
| 12 | Poção | Power-up |
| 13 | Ataque corpo-a-corpo | Player |
| 14 | Projétil + Flor | Power-up |
| 15 | Espelho | Inimigo |
| 16 | Dunga + Vitória | Win condition |
| 17 | Game Over | Lose condition |
| 18 | Layout completo | Level design |
| 19 | Polimento | Balanceamento |

**Tempo estimado total:** 15-25 horas para um iniciante, espalhadas ao longo de várias sessões.
