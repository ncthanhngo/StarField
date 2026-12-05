class_name Interactable
extends Area2D
## An area the player can face and interact with (house door, shipping bin, shop).

signal interacted

@export var prompt := ""
## Only the interact action (X / right mouse button) triggers it, not the tool button.
@export var needs_interact := false


func _init() -> void:
	collision_layer = 4 # "interactable"
	collision_mask = 0
	monitoring = false


func interact() -> void:
	interacted.emit()
