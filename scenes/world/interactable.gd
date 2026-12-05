class_name Interactable
extends Area2D
## An area the player can face and interact with (house door, shipping bin, shop).

signal interacted

@export var prompt := ""


func _init() -> void:
	collision_layer = 4 # "interactable"
	collision_mask = 0
	monitoring = false


func interact() -> void:
	interacted.emit()
