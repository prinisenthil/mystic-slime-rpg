extends CharacterBody2D

var enemy_inattack_range = false
var enemy_attack_cooldown = true
var health = 100
var player_alive = true

var attack_ip = false

const speed = 100
var currentDir = "none"

func _ready():
	$AnimatedSprite2D.play("front_idle")

func _physics_process(delta):
	player_movement(delta)
	attack()
	enemy_attack()
	current_camera()
	update_health()


func player_movement(delta):
	
	if player_alive:
	
		if Input.is_action_pressed("ui_right"):
			currentDir = "right"
			play_anim(1)
			velocity.x = speed
			velocity.y = 0
		
		elif Input.is_action_pressed("ui_left"):
			currentDir = "left"
			play_anim(1)
			velocity.x = -speed
			velocity.y = 0
			
		elif Input.is_action_pressed("ui_down"):
			currentDir = "down"
			play_anim(1)
			velocity.x = 0
			velocity.y = speed

		elif Input.is_action_pressed("ui_up"):
			currentDir = "up"
			play_anim(1)
			velocity.x = 0
			velocity.y = -speed
			
		else:
			play_anim(0)
			velocity.x = 0
			velocity.y = 0
			
		move_and_slide()
	
func play_anim(movement):
	var dir = currentDir
	var anim = $AnimatedSprite2D
	
	if dir == "right":
		anim.flip_h = false
		if movement == 1:
			anim.play("side_walk")
		elif movement == 0:
			if not attack_ip:
				anim.play("side_idle")
			
	if dir == "left":
		anim.flip_h = true
		if movement == 1:
			anim.play("side_walk")
		elif movement == 0:
			if not attack_ip:
				anim.play("side_idle")

	if dir == "up":
		anim.flip_h = false
		if movement == 1:
			anim.play("back_walk")
		elif movement == 0:
			if not attack_ip:
				anim.play("back_idle")
			
	if dir == "down":
		anim.flip_h = false
		if movement == 1:
			anim.play("front_walk")
		elif movement == 0:
			if not attack_ip:
				anim.play("front_idle")

func player():
	pass

func _on_player_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_inattack_range = true


func _on_player_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_inattack_range = false
		
func enemy_attack():
	if enemy_inattack_range and enemy_attack_cooldown == true:
		health -= 10
		if health <= 0:
			player_alive = false # add end screen/respawn/back to menu
			health = 0
			print("player hath been killed.")
			$AnimatedSprite2D.play("death")
			$DeathAnimCooldown.start()
		enemy_attack_cooldown = false
		$AttackCooldown.start()
		print(health)


func _on_attack_cooldown_timeout() -> void:
	enemy_attack_cooldown = true

func attack():
	var dir = currentDir
	
	if player_alive:
		if Input.is_action_just_pressed("attack"):
			Global.player_current_attack = true
			attack_ip = true
			if dir == "right":
				$AnimatedSprite2D.flip_h = false
				$AnimatedSprite2D.play("side_attack")
				$DealAttackTimer.start()
			if dir == "left":
				$AnimatedSprite2D.flip_h = true
				$AnimatedSprite2D.play("side_attack")
				$DealAttackTimer.start()
			if dir == "down":
				$AnimatedSprite2D.play("front_attack")
				$DealAttackTimer.start()
			if dir == "up":
				$AnimatedSprite2D.play("back_attack")
				$DealAttackTimer.start()

func _on_deal_attack_timer_timeout() -> void:
	$DealAttackTimer.stop()
	Global.player_current_attack = false
	attack_ip = false
	
func current_camera():
	if Global.current_scene == "world":
		$WorldCamera.enabled = true
		$TownCamera.enabled = false
	elif Global.current_scene == "town":
		$WorldCamera.enabled = false
		$TownCamera.enabled = true

func update_health():
	var healthbar = $HealthBar
	healthbar.value = health
	
	if health >= 100:
		healthbar.visible = false
	else:
		healthbar.visible = true


func _on_regen_timer_timeout() -> void:
	if health < 100:
		health += 20
		if health > 100:
			health = 100
	if health <= 0:
		health = 0

func _on_death_anim_cooldown_timeout() -> void:
	get_tree().reload_current_scene()
	#self.queue_free()
