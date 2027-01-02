extends RefCounted
## What time it is. Everything follows from the world's clock (seconds of play, 0 = dawn of day 1) and its seed, so nobody has to send it.
##   day(c) number of the day, from 1    part(c) "dawn" "day" "dusk" "night"    left(c) seconds until the next part    into(c) seconds since this part began    at(d, part) the clock when that part of day d begins
##   hour(c) 0..24 for the light: dawn 5..7, day 7..18, dusk 18..21, night 21..5, however long they are    dark(c) 0 day .. 1 night    deep(c) is this a deep night
##   season(c) -> id    season_at(c) -> [index, 0..1 how far, days left]      weather(c) -> {"rain" 0..1, "snow" 0..1, "fog" 0..1, "wind" 0..1, "cold" -1 hot .. 1 freezing}    lies(c) 0..1 snow on the ground    wet(c) 0..1
##   burned(a, b) how much fuel goes between two clocks (deep nights eat more)    burn_end(a, fuel) when it is out
const HOURS := {"dawn": [5.0, 2.0], "day": [7.0, 11.0], "dusk": [18.0, 3.0], "night": [21.0, 8.0]}
const SEASONS := [{"id": "still", "days": 12, "rain": 0.15, "temper": 0.1, "dry_first_days": 3}]
var seed_ := 1
var D := 480.0
var order: Array = ["dawn", "day", "dusk", "night"]
var secs := {}
var seasons: Array = []
var _deep := {}
var _year := 0.0
func setup(day_: Dictionary, s: int) -> void:
	seed_ = s; D = float(day_.get("length", 480)); order = day_.get("order", order); secs = day_.get("hours", {"dawn": 24, "day": 261, "dusk": 75, "night": 120}); _deep = day_.get("deep_nights", {"first": 3, "every": 3, "fuel_burns": 1.4}); seasons = day_.get("seasons", SEASONS); _year = 0.0
	for q: Dictionary in seasons: _year += float(q.days)
func day(c: float) -> int: return int(c / D) + 1
func long(d: int, p: String) -> float:                          # seconds of that part on day d: the season decides
	var q: Array = seasons[season_at((d - 1) * D + 1.0)[0]].get("parts", []); return float(q[order.find(p)]) * D if q else float(secs[p])
func _in(c: float) -> Array:                                    # [part, seconds into it, its length]
	var f := fposmod(c, D); var n := day(c)
	for p: String in order:
		var l := long(n, p); if f < l: return [p, f, l]
		f -= l
	var e := long(n, order[-1]); return [order[-1], e, e]
func part(c: float) -> String: return _in(c)[0]
func into(c: float) -> float: return _in(c)[1]
func left(c: float) -> float: var q := _in(c); return q[2] - q[1]
func at(d: int, p: String) -> float:
	var t := (d - 1) * D
	for o: String in order:
		if o == p: break
		t += long(d, o)
	return t
func hour(c: float) -> float: var q := _in(c); var h: Array = HOURS[q[0]]; return fposmod(h[0] + h[1] * q[1] / q[2], 24.0)
func at_hour(c: float, h: float) -> float:                     # the clock on the same day when it is h o'clock
	for p: String in order: var k := fposmod(h - float(HOURS[p][0]), 24.0); if k < HOURS[p][1]: return at(day(c), p) + k / float(HOURS[p][1]) * long(day(c), p)
	return c
func dark(c: float) -> float: var h := hour(c); return smoothstep(20.3, 21.3, h) if h > 12.0 else 1.0 - smoothstep(4.6, 5.5, h)
func deep(c: float) -> bool: return is_deep(day(c)) and part(c) == "night"
func is_deep(d: int) -> bool: return d >= int(_deep.first) and (d - int(_deep.first)) % int(_deep.every) == 0
func burned(a: float, b: float) -> float:
	var x := b - a; if x <= 0.0: return 0.0
	for d in range(day(a), day(b) + 1): if is_deep(d): var n := at(d, "night"); x += maxf(0.0, minf(b, n + long(d, "night")) - maxf(a, n)) * (float(_deep.fuel_burns) - 1.0)
	return x
func burn_end(a: float, f: float) -> float:
	var t := a + f
	for k in 6: var x := burned(a, t); if absf(x - f) < 0.005: break
	else: t -= (x - f) * 0.8
	return snappedf(t, 0.01)
func season_at(c: float) -> Array:
	var d := fposmod(c / D, _year)
	for i in seasons.size():
		var l := float(seasons[i].days); if d < l or i == seasons.size() - 1: return [i, d / l, l - d]
		d -= l
	return [0, 0.0, 1.0]
func season(c: float) -> String: return seasons[season_at(c)[0]].id
func _h(i: int, k: int) -> float: return float(hash([seed_, i, k]) & 0xffff) / 65535.0
func _smooth(x: float, k: int) -> float: var i := floori(x); return lerpf(_h(i, k), _h(i + 1, k), smoothstep(0.0, 1.0, x - i))
func _falls(c: float) -> float:                                 # something comes down: spells of half a day or so
	var often := float(seasons[season_at(c)[0]].get("rain", 0.25)); if c < D * float(seasons[0].get("dry_first_days", 3)) or often <= 0.0: return 0.0
	return smoothstep(1.0 - often * 0.9, 1.16 - often * 0.9, _smooth(c / D * 1.7, 1))
func cold(c: float) -> float: var q := season_at(c); return float(seasons[q[0]].get("temper", 0.0)) * smoothstep(0.0, 0.25, q[1]) * smoothstep(1.0, 0.8, q[1]) + 0.2 * dark(c)
func weather(c: float) -> Dictionary:
	var f := _falls(c); var k := cold(c); var h := hour(c)
	return {"rain": f if k < 0.5 else 0.0, "snow": f if k >= 0.5 else 0.0, "cold": k, "wind": 0.15 + 0.5 * _smooth(c / D * 5.0, 2) + 0.35 * f, "fog": smoothstep(0.55, 0.9, _smooth(floorf(c / D), 3)) * (smoothstep(4.0, 6.0, h) * smoothstep(9.5, 7.0, h))}
func lies(c: float) -> float: var q := season_at(c); return smoothstep(0.06, 0.35, q[1]) * smoothstep(1.0, 0.9, q[1]) if seasons[q[0]].get("cold", false) else 0.0
func wet(c: float) -> float: return 0.0 if cold(c) >= 0.5 else maxf(_falls(c), maxf(_falls(c - 25.0) * 0.8, _falls(c - 60.0) * 0.4))
