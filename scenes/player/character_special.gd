class_name CharacterSpecial
extends Resource

# per-character special moves. subclass once per fighter and assign it to the
# player's `special` slot in the character scene's Inspector.
# dir is one of: neutral, side, up, down.
# return true if a special actually fired (so the state locks/recovers).

func execute(_player: Node, _dir: String) -> bool:
	return false
