extends Area3D

var speed := 15
var damage = 1
var direction: Vector3 = Vector3.ZERO

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
	queue_free()
