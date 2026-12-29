// Where a page can keep the game (rpg/save.gd): localStorage when the browser lets us, and the store of the artifact it is shown in (needs the capabilities db and user there) as well, for a browser may forget; else nothing.
// Keep.text is what was found, Keep.where "page" "store" or "" ; Keep.put(text) writes. Reading begins with the page and is done long before the title.
(function () {
	var K = "unburied-save", doc = null, next = null, busy = false, asked = false;
	var Keep = window.Keep = { text: "", where: "", ready: false, put: put };
	try { localStorage.setItem(K + "-try", "1"); localStorage.removeItem(K + "-try"); Keep.text = localStorage.getItem(K) || ""; Keep.where = "page"; } catch (e) {}
	addEventListener("storage", function (e) { if (e.key === K && e.newValue && age(e.newValue) >= age(Keep.text)) Keep.text = e.newValue; });      // another tab has played on
	store();
	function age(t) { try { return +JSON.parse(t).when || 0; } catch (e) { return -1; } }
	function late(p, ms) { return Promise.race([p, new Promise(function (_, no) { setTimeout(function () { no(new Error("late")); }, ms); })]); }
	async function store() {
		try {
			if (!window.claude || !claude.use) return;
			var db = await late(claude.use("db"), 10000), user = await late(claude.use("user"), 10000); if (!db || !user) return;
			var id = await late(user.id(), 10000); if (!id) return;
			var d = db.doc("data/users/" + id + "/saves/main"), s = await late(d.get(), 10000);          // nothing is written before this was answered
			if (s.exists) { var t = String((s.data() || {}).text || ""); if (age(t) > age(Keep.text)) Keep.text = t; }
			doc = d; if (!Keep.where) Keep.where = "store";
		} catch (e) { console.log("KEEP no store: " + (e && e.message)); } finally { Keep.ready = true; }
	}
	function put(t) {
		Keep.text = t;
		if (Keep.where === "page") { try { localStorage.setItem(K, t); } catch (e) { Keep.where = doc ? "store" : ""; } }
		if (doc) { next = t; send(); }
	}
	async function send() {                                                              // one at a time, only the newest, at most every 5 s
		if (busy || next === null) return;
		busy = true; var t = next; next = null;
		try { await late(doc.set({ text: t }), 15000); asked = false; } catch (e) { if (!asked) { asked = true; if (next === null) next = t; } }
		setTimeout(function () { busy = false; send(); }, 5000);
	}
})();
