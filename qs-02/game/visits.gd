extends RefCounted
# Content and scene bindings. One entry borrows exactly one existing resident slot.
const PEOPLE=[
	{"id":"observer","slot":10,"name":"观象台老人","at":Vector2(12.14,-4.13),"yaw":2.41,
	 "key":KEY_G,"shortcut":"G 老人","arrival":Vector2(13.62,-3.33),
	 "cue":{"line":"glint","topic":"light","on_miss":"revisit","radius":3.85,"seconds":4.5,"listen":1.0},
	 "opening":"welcome","rows":[
		{"text":"method","reply":"lines"},
		{"text":"how_far","requires":"light","reply":"daily"},
		{"text":"look"}],
	 "copy":{
		"glint":"今早那道光，又往旁边挪了点儿。",
		"welcome":"你也来看日头？",
		"method":"您在看什么？",
		"lines":"看日头从哪道缝里出来。站到那些线聚在一处的地方，才看得准。",
		"how_far":"挪了多少？",
		"daily":"一天瞧不出多少。你隔些日子再来，就知道我为什么天天来了。",
		"look":"那我去瞧瞧。"}},
	{"id":"wayfarer","slot":11,"name":"林口行人","at":Vector2(25.94,-3.10),"yaw":1.93,
	 "key":KEY_U,"shortcut":"U 行人","arrival":Vector2(24.47,-2.68),
	 "cue":{"line":"brook","topic":"stream","on_miss":"once","radius":2.65,"seconds":4.7,"listen":1.25},
	 "opening":"hello","rows":[
		{"text":"which_way","requires":"stream","reply":"listen"},
		{"text":"footing","reply":"path"},
		{"text":"thanks"}],
	 "copy":{
		"brook":"溪边那棵倒木，倒成了座桥。",
		"hello":"也要进林子？",
		"which_way":"那座木桥在哪儿？",
		"listen":"进林后往前走几步，再朝北。看见横在溪上的倒木，就到过溪的地方了。",
		"footing":"往林子里走，哪儿好落脚？",
		"path":"挑露出土的地方走。石头背阴那面长着青苔，脚下留点神。",
		"thanks":"多谢，我去看看。"}}
]
