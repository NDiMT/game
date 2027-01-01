extends RefCounted
## The raised camera: turned by a swipe, a little nearer or further by pinching, pulled a little towards where one walks.
const PITCH := 47.0
const FAR := 17.0
const FOV := 38.0
var yaw := 0.0
var far := FAR
var at := Vector3.ZERO
var shake := 0.0
var lean := 0.0                                                # mystery and pages may look elsewhere: aim
var aim: Variant = null
var _y := 0.0
var _z := FAR
func jump(p: Vector3) -> void: at = p
func tick(dt: float, input: Node, pic: Node, me: Vector3, v: Vector3) -> void:
	_y += input.take_turn(); _z = clampf(_z * input.take_zoom(), 11.5, 21.0); yaw = lerp_angle(yaw, _y, 1.0 - exp(-dt * 16.0)); far = lerpf(far, _z, 1.0 - exp(-dt * 10.0))
	var to: Vector3 = (aim if aim is Vector3 else me + v * 0.22) + Vector3(0, 0.7, 0); at = at.lerp(to, 1.0 - exp(-dt * (2.0 if aim is Vector3 else 7.0))) if at.distance_to(to) < 30.0 else to
	shake = maxf(0.0, shake - dt * 3.0); var t := Time.get_ticks_msec() * 0.001; pic.see(at + Vector3(sin(t * 47.0), cos(t * 53.0), 0.0) * shake * 0.14, yaw, deg_to_rad(PITCH), far, FOV)
func dir(m: Vector2) -> Vector3: return Vector3(m.x, 0, -m.y).rotated(Vector3.UP, yaw)      # a push on the glass -> a way on the ground
func ground(pic: Node, country: Node, p: Vector2) -> Variant:  # the land under a point of the glass
	var r: Array = pic.ground_ray(p); var o: Vector3 = r[0]; var d: Vector3 = r[1]; if d.y > -0.05: return null
	var t := (o.y - 8.0) / -d.y
	for i in 80: var q: Vector3 = o + d * t; var h: float = country.height_at(q.x, q.z); if q.y <= h: return Vector3(q.x, h, q.z)
	else: t += maxf(0.06, (q.y - h) * 0.7)
	return null
