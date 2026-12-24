extends RefCounted
const HEARING=6.0
const LISTEN_SECONDS=1.0
const REACH=2.12
const LEAVE=3.0
const CUES={
	"look":{"who":"fishmonger","line":"borrow","seconds":3.7,"topic":"basin"},
	"cross":{"who":"potter","line":"warn","seconds":3.35,"topic":"basin"},
	"meet":{"who":"fishmonger","line":"price","seconds":2.85}
}
const CHOICES={
	"fishmonger":[
		{"text":"ask_fish","reply":"river"},
		{"text":"ask_basin","requires":"basin","reply":"loan","after":"promise"},
		{"text":"bye"}],
	"potter":[
		{"text":"ask_pot","reply":"kiln"},
		{"text":"ask_basin","requires":"basin","reply":"warning","after":"owed"},
		{"text":"bye"}]
}

static func greeting(role,v):
	if role=="fishmonger":return "fish_after" if v.transfers else "fish_before"
	if v.state in ["settle","done"]:return "pot_home"
	if v.transfers:return "pot_after"
	return "pot_carry" if v.holder=="potter" else "pot_before"

