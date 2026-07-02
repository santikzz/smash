class_name FighterStats
extends Resource

# everything that makes a character unique, as data. one .tres per fighter.

@export var display_name: String = "Fighter"
@export var icon: Texture2D
@export var frames: SpriteFrames
@export var tint: Color = Color.WHITE

@export var speed: float = 150.0
@export var jump_velocity: float = -300.0
@export var max_jumps: int = 2
@export var weight: float = 100.0

# move name -> MoveData. keys: jab, ftilt, utilt, dtilt, nair, fair, bair, uair, dair.
@export var moves: Dictionary = {}

# optional per-character special moves (neutral/side/up/down). null = none.
@export var special: CharacterSpecial
