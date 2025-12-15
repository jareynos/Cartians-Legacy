extends CharacterBody2D

# =========================
# State
# =========================
var enemy_inattack_range := false
var enemy_attack_cooldown := true
var health := 100
var player_alive := true

var attack_ip := false
var current_dir := "down"

const SPEED := 100.0

# =========================
# Ready
# =========================
func _ready():
	$AnimatedSprite2D.play("front_idle")
	$Camera2D.make_current()

	# SAFELY configure timers
	if has_node("deal_attack_timer"):
		$deal_attack_timer.one_shot = true

	if has_node("attack_cooldown"):
		$attack_cooldown.one_shot = true

	if has_node("regen_timer"):
		$regen_timer.one_shot = false

# =========================
# Physics
# =========================
func _physics_process(delta):
	if not player_alive:
		return

	player_movement()
	enemy_attack()
	handle_attack()
	update_health()

	if health <= 0:
		die()

# =========================
# Movement
# =========================
func player_movement():
	if attack_ip:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var moved := false

	if Input.is_action_pressed("ui_right"):
		current_dir = "right"
		velocity = Vector2(SPEED, 0)
		moved = true
	elif Input.is_action_pressed("ui_left"):
		current_dir = "left"
		velocity = Vector2(-SPEED, 0)
		moved = true
	elif Input.is_action_pressed("ui_down"):
		current_dir = "down"
		velocity = Vector2(0, SPEED)
		moved = true
	elif Input.is_action_pressed("ui_up"):
		current_dir = "up"
		velocity = Vector2(0, -SPEED)
		moved = true
	else:
		velocity = Vector2.ZERO

	play_anim(moved)
	move_and_slide()

# =========================
# Animations
# =========================
func play_anim(moving: bool):
	if attack_ip:
		return

	var anim = $AnimatedSprite2D

	match current_dir:
		"right":
			anim.flip_h = false
			anim.play("side_walk" if moving else "side_idle")
		"left":
			anim.flip_h = true
			anim.play("side_walk" if moving else "side_idle")
		"down":
			anim.flip_h = true
			anim.play("front_walk" if moving else "front_idle")
		"up":
			anim.flip_h = true
			anim.play("back_walk" if moving else "back_idle")

# =========================
# Combat
# =========================
func handle_attack():
	if attack_ip:
		return

	if Input.is_action_just_pressed("Attack"):
		start_attack()

func start_attack():
	attack_ip = true
	global.player_current_attack = true

	var anim = $AnimatedSprite2D

	match current_dir:
		"right":
			anim.flip_h = false
			anim.play("side_attack")
		"left":
			anim.flip_h = true
			anim.play("side_attack")
		"down":
			anim.play("front_attack")
		"up":
			anim.play("back_attack")

	# End attack after timer
	if has_node("deal_attack_timer"):
		$deal_attack_timer.start()
	else:
		end_attack() # failsafe

func _on_deal_attack_timer_timeout():
	end_attack()

func end_attack():
	attack_ip = false
	global.player_current_attack = false

# =========================
# Enemy Damage
# =========================
func _on_player_hitbox_body_entered(body):
	if body.has_method("enemy"):
		enemy_inattack_range = true

func _on_player_hitbox_body_exited(body):
	if body.has_method("enemy"):
		enemy_inattack_range = false

func enemy_attack():
	if enemy_inattack_range and enemy_attack_cooldown:
		health -= 20
		enemy_attack_cooldown = false
		if has_node("attack_cooldown"):
			$attack_cooldown.start()

func _on_attack_cooldown_timeout():
	enemy_attack_cooldown = true

# =========================
# Health
# =========================
func update_health():
	$healthbar.value = health
	$healthbar.visible = health < 100

func _on_regen_timer_timeout():
	health = clamp(health + 20, 0, 100)

func die():
	player_alive = false
	print("player has been killed")
	queue_free()
