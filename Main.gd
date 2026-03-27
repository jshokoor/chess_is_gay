extends Node2D

const BOARD_SIZE := 8
const CELL_SIZE := 80
const OFFSET := 40

var white_color := Color("#FFE4E1")
var pink_color := Color("#FFB6C1")
var pieces: Array = []
var selected_piece: Node2D = null

var initial_positions = {
	"pawn": [Vector2(0, 1), Vector2(1, 1), Vector2(2, 1), Vector2(3, 1), Vector2(4, 1), Vector2(5, 1), Vector2(6, 1), Vector2(7, 1)],
	"rook": [Vector2(0, 0), Vector2(7, 0)],
	"knight": [Vector2(1, 0), Vector2(6, 0)],
	"bishop": [Vector2(2, 0), Vector2(5, 0)],
	"queen": [Vector2(3, 0)],
	"king": [Vector2(4, 0)]
}

func _ready():
	draw_board()
	place_pieces()

func draw_board():
	for row in range(BOARD_SIZE):
		for col in range(BOARD_SIZE):
			var is_white := (row + col) % 2 == 0
			var color := white_color if is_white else pink_color
			var rect := ColorRect.new()
			rect.size = Vector2(CELL_SIZE, CELL_SIZE)
			rect.position = Vector2(col * CELL_SIZE, row * CELL_SIZE)
			rect.color = color
			add_child(rect)

func place_pieces():
	var black_positions = {
		"pawn": [Vector2(0, 6), Vector2(1, 6), Vector2(2, 6), Vector2(3, 6), Vector2(4, 6), Vector2(5, 6), Vector2(6, 6), Vector2(7, 6)],
		"rook": [Vector2(0, 7), Vector2(7, 7)],
		"knight": [Vector2(1, 7), Vector2(6, 7)],
		"bishop": [Vector2(2, 7), Vector2(5, 7)],
		"queen": [Vector2(3, 7)],
		"king": [Vector2(4, 7)]
	}
	
	for piece_type in ["pawn", "rook", "knight", "bishop", "queen", "king"]:
		for pos in initial_positions[piece_type]:
			create_piece(piece_type, "white", pos)
		for pos in black_positions[piece_type]:
			create_piece(piece_type, "black", pos)

func create_piece(piece_type: String, color: String, grid_pos: Vector2):
	var sprite := Sprite2D.new()
	var texture := load("res://sprites/" + color + "/" + piece_type + ".png")
	sprite.texture = texture
	sprite.position = grid_pos * CELL_SIZE + Vector2(CELL_SIZE / 2, CELL_SIZE / 2)
	sprite.scale = Vector2(0.9, 0.9)
	sprite.set_meta("piece_type", piece_type)
	sprite.set_meta("color", color)
	sprite.set_meta("grid_pos", grid_pos)
	pieces.append(sprite)
	add_child(sprite)

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_pos := get_global_mouse_position()
		var grid_pos := Vector2(floor(mouse_pos.x / CELL_SIZE), floor(mouse_pos.y / CELL_SIZE))
		
		if grid_pos.x >= 0 and grid_pos.x < BOARD_SIZE and grid_pos.y >= 0 and grid_pos.y < BOARD_SIZE:
			if selected_piece == null:
				for piece in pieces:
					if piece.get_meta("grid_pos") == grid_pos:
						selected_piece = piece
						highlight_square(grid_pos)
						break
			else:
				move_piece(selected_piece, grid_pos)
				selected_piece = null

func highlight_square(grid_pos: Vector2):
	pass

func move_piece(piece: Sprite2D, new_grid_pos: Vector2):
	var target_occupied := false
	for piece2 in pieces:
		if piece2 != piece and piece2.get_meta("grid_pos") == new_grid_pos:
			if piece2.get_meta("color") != piece.get_meta("color"):
				piece2.queue_free()
				pieces.erase(piece2)
			else:
				target_occupied = true
				break
	
	if not target_occupied:
		piece.position = new_grid_pos * CELL_SIZE + Vector2(CELL_SIZE / 2, CELL_SIZE / 2)
		piece.set_meta("grid_pos", new_grid_pos)
