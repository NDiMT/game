// Where a page keeps the worlds (save/keep.gd): localStorage when the browser lets us, and the store of the artifact it is shown in as well (capabilities db and user), for a browser may forget; else only as long as the page is open.
// Each key ("settings", "w-<id>") is one text, a JSON object with "when" in seconds: the younger of two wins. In the store a key is one document data/users/<id>/<key>: paths there need an EVEN number of parts.
//   Keep.ready  the store has answered or will not    names() -> keys, one a line    text(k)    put(k, t)    drop(k)    where  "page" "store" "both" ""
// (Not get(): in GDScript that is Object.get and never reaches the page.)
(function () {
	var P = "all-hands-below/", kept = {}, col = null, page = false, next = {}, busy = false, told = 0;
	var Keep = window.Keep = { ready: false, where: "", names: function () { return Object.keys(kept).filter(function (k) { return kept[k]; }).join("\n"); }, text: function (k) { return kept[k] || ""; }, put: put, drop: function (k) { put(k, ""); } };
	try { localStorage.setItem(P + "try", "1"); localStorage.removeItem(P + "try"); page = true; for (var i = 0; i < localStorage.length; i++) { var k = localStorage.key(i); if (k.indexOf(P) === 0) kept[k.slice(P.length)] = localStorage.getItem(k) || ""; } } catch (e) { page = false; }
	addEventListener("storage", function (e) { if (e.key && e.key.indexOf(P) === 0) { var k = e.key.slice(P.length); if (k !== "settings" && (!e.newValue || age(e.newValue) >= age(kept[k]))) kept[k] = e.newValue || ""; } });      // another tab has played on
	where(); store();
	function where() { Keep.where = page && col ? "both" : page ? "page" : col ? "store" : ""; }
	function age(t) { try { return +JSON.parse(t).when || 0; } catch (e) { return -1; } }
	function late(p, ms) { return Promise.race([p, new Promise(function (_, no) { setTimeout(function () { no(new Error("late")); }, ms); })]); }
	async function store() {
		try {
			if (!window.claude || !claude.use) return;
			var db = await late(claude.use("db"), 5000), user = await late(claude.use("user"), 5000); if (!db || !user) return;
			var id = await late(user.id(), 5000); if (!id) return;
			var c = db.collection("data/users/" + id), s = await late(c.get(), 8000);                       // nothing is written before this was answered
			s.docs.forEach(function (d) { var x = d.data() || {}, t = String(x.text || ""); if (!kept[d.id] && kept[d.id] !== "" || age(t) > age(kept[d.id])) kept[d.id] = t; });
			col = function (k) { return db.doc("data/users/" + id + "/" + k); };
		} catch (e) { console.log("KEEP no store: " + (e && e.message)); } finally { Keep.ready = true; where(); }
	}
	function put(k, t) {
		kept[k] = t;
		if (page) { try { if (t) localStorage.setItem(P + k, t); else localStorage.removeItem(P + k); } catch (e) { console.log("KEEP the page is full: " + e.message); } }
		if (col) { next[k] = t; send(); }
	}
	async function send() {                                                              // one at a time, only the newest of each, one every 3 s
		var k = Object.keys(next)[0]; if (busy || k === undefined) return;
		busy = true; var t = next[k]; delete next[k];
		try { await late(t ? col(k).set({ text: t }) : col(k).delete(), 15000); told = 0; } catch (e) { if (told++ < 3) { if (next[k] === undefined) next[k] = t; } else console.log("KEEP the store refuses: " + (e && e.message)); }
		setTimeout(function () { busy = false; send(); }, 3000);
	}
})();
