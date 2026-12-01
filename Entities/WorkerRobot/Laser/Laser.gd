extends Area3D

@export var speed := 15
var direction: Vector3 = Vector3.ZERO

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		print("HIT PLAYER")
	queue_free()
