class_name StateMachine
extends Node

@export var initial_state: String = "idle"

var states: Dictionary = {}
var current_state: PlayerState

func setup(player: CharacterBody2D) -> void:
	for child in get_children():
		if child is PlayerState:
			child.player = player
			child.state_machine = self
			states[child.name.to_lower()] = child
	transition_to(initial_state)

func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

func transition_to(state_name: String) -> void:
	var key := state_name.to_lower()
	if not states.has(key):
		push_warning("state not found: " + state_name)
		return
	current_state = states[key]
	current_state.enter()
