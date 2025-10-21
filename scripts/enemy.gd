extends CharacterBody2D

var speed = 40
var player_chase = false
var player = null

var health = 100
var player_inattack_zone = false
var can_take_damage = true

var dying = false

func _physics_process(delta: float) -> void:
	deal_with_damage()
	update_health()
	if player_chase and not dying:
		position += (player.position - position)/speed
		
		$AnimatedSprite2D.play("walk")
		
		if (player.position.x - position.x) < 0:
			$AnimatedSprite2D.flip_h = true
		else:
			$AnimatedSprite2D.flip_h = false
	elif not player_chase and not dying:
		$AnimatedSprite2D.play("idle")




func _on_detection_area_body_entered(body: Node2D) -> void:
	player = body
	player_chase = true


func _on_detection_area_body_exited(body: Node2D) -> void:
	player = null
	player_chase = false

func enemy():
	pass


func _on_enemy_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_inattack_zone = true


func _on_enemy_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_inattack_zone = false
		
func deal_with_damage():
	if player_inattack_zone and Global.player_current_attack:
		if can_take_damage:
			health -= 20
			$TakeDamageCooldown.start()
			can_take_damage = false
			print("slime health = ", health)
			if health <= 0:
				player_chase = false
				can_take_damage = false
				dying = true
				$AnimatedSprite2D.play("death")
				$DeathAnimCooldown.start()


func _on_take_damage_cooldown_timeout() -> void:
	can_take_damage = true


func update_health():
	var health_bar = $HealthBar
	
	health_bar.value = health
	
	if health >= 100:
		health = 100
		health_bar.visible = false
	else:
		health_bar.visible = true


func _on_death_anim_cooldown_timeout() -> void:
	self.queue_free()
