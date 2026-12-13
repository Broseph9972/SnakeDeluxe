extends "res://widgets/widget.gd"

const RANKS := ["D", "C", "B", "A", "S", "SS", "SSS"]
const COLORS := [Color.SILVER, ICE, Color.GREEN_YELLOW, GOLD, Color.ORANGE, RED, Color.HOT_PINK]
const RANK_COST := 100
const MAX_POINTS := 700

var points := 0
var chain := 0
var steps := 0
var shortest := 0
var closest := 0
var stalled := 0
var last_turn := 0
var last_turn_step := 0
var feed: Array[String] = []
var expiry: Array[float] = []
var flash := 0.0


func distance_to_apple(cell: Vector2i, fruit: Vector2i, board: Vector2i) -> int:
	var gap := (cell - fruit).abs()
	return mini(gap.x, board.x - gap.x) + mini(gap.y, board.y - gap.y)


func record_step(start: Vector2i, finish: Vector2i, fruit: Vector2i, board: Vector2i, turn: int) -> void:
	if not visible:
		return
	if steps == 0:
		shortest = distance_to_apple(start, fruit, board)
		closest = shortest
	steps += 1
	var distance := distance_to_apple(finish, fruit, board)
	var old_rank := rank_index()

	# circling the same four tiles shouldn't pay out forever
	if distance < closest:
		closest = distance
		stalled = 0
		points += 3
		if turn != 0:
			if turn == -last_turn and steps - last_turn_step <= 3:
				award("weave", 22)
			else:
				award("cut", 12)
			last_turn = turn
			last_turn_step = steps
		if (finish - start).length_squared() > 1:
			award("wrap", 24)
	else:
		stalled += 1
		last_turn = 0
		if stalled > 6:
			chain = 0
			points = maxi(0, points - 5)

	if finish == fruit:
		if steps <= shortest + 2:
			chain = mini(chain + 1, 5)
			var bonus := 40 if steps == shortest else 20
			award("perfect" if steps == shortest else "clean", bonus + 8 * (chain - 1))
		else:
			chain = 0
		steps = 0
		last_turn = 0

	points = mini(points, MAX_POINTS)
	if rank_index() > old_rank:
		flash = 0.25
	queue_redraw()


func rank_index() -> int:
	return mini(floori(float(points) / RANK_COST), RANKS.size() - 1)


func award(move: String, value: int) -> void:
	points += value
	feed.push_front("+ %s  %d" % [move, value])
	expiry.push_front(clock + 2.4)
	if feed.size() > 3:
		feed.pop_back()
		expiry.pop_back()


func _process(delta: float) -> void:
	super(delta)
	if flash > 0.0:
		flash = maxf(0.0, flash - delta)
		queue_redraw()
	while not expiry.is_empty() and clock >= expiry.back():
		expiry.pop_back()
		feed.pop_back()
		queue_redraw()


func _draw() -> void:
	var rank := rank_index()
	var ink: Color = COLORS[rank]
	label(RANKS[rank], 4, 87, 85 + int(flash * 40), ink.lerp(WHITE, flash * 4))
	if chain > 1:
		label("chain x%d" % chain, 154, 82, 35, GOLD)
	box(0, 103, size.x, 18, INK)
	var fill := float(points - rank * RANK_COST) / RANK_COST
	box(4, 107, (size.x - 8) * fill, 10, RED if stalled > 6 else ink)
	for i in feed.size():
		label(feed[i], 4, 160 + i * 39, 33, ICE if i == 0 else WHITE)
