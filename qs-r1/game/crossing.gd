extends RefCounted
const DOOR=Vector2(-4.68,15.55)
const NEST=Vector2(14.06,-20.97)
const DREAM=[["少年","阿姊，我昨晚出去过么？"],["阿姊","过了条溪。"],["少年","你怎么知道？"],["阿姊","你说我的脚搁在溪里，非叫我挪开。"],["少年","那你挪了么？"],["阿姊","挪了。早知道叫你游过去。"],["少年","我去千鸟森瞧瞧。那截倒木，我好像认得。"]]
const BIRTHDAY=[
	["少年","阿姊，我满十八那天，你在家么？"],
	["阿姊","怎么，想吃什么了？"],
	["少年","那天你可千万别叫我起来。"],
	["阿姊","哪天叫你，你都这么说。"],
	["少年","那天真不成。"],
	["阿姊","怎么？"],
	["少年","万一你叫早了，我还没长完呢？"],
	["阿姊","那倒容易。我出趟远门，保准叫不醒你。"],
	["少年","那不成！"],
	["阿姊","怎么又不成了？"],
	["",""],
	["少年","我起来了，你得在呀。"],
	["",""],
	["阿姊","成。"]]
const PICK=[["鱼贩","行。你挑。"],["少年","这条。还有……那条放回去。"],["鱼贩","那条肥呀。"],["少年","刺多。我阿姊昨晚才回来，吃着吃着又要打瞌睡。"],["鱼贩","那你再挑一条。"],["少年","就它旁边那条。"]]
const KEEP=[["少年","我还得去趟千鸟森。"],["鱼贩","那就养在这儿。回来喊我一声。"]]
const LIFT=[["鱼贩","提稳喽。"]]
const GIFT=[["阿姊","他还记着呢，给我挑的都是刺少的。"],["少年","我挑的。"],["",""],["阿姊","那明儿你还去么？"]]
var picked=false
const SHOP=["reserve","take","pick_reserve","pick_take","collect"]
var grown=false
const FINISH=[["少年","今夜我要是又说梦话，你帮我问一句。"],["阿姊","问什么？"],["少年","问我从哪儿回来。"],["阿姊","今夜你睡外头。"]]
var scene=""
var pages=[]
var page=0
var saved={}
var fish=0 # 0 unasked 1 reserved 2 carried 3 settled at home
var crossed=false
var returned=false
var recalled=false
var done=false
var visited=false
var nest_seen=false
var walked_out=false
var prompt=""
var cue=""
var fish_mesh
var drawing
var last=""
var route=""
var mark=""

var closing_fish=-1
var shop_count=0
var elapsed=0.
var greeting=0.
var thought=0.
var beside=false

var talked=false
var time_left=0.
var looked=false

func setup(s):
	var note=s.pieces.HearthNote
	note.multimesh.mesh=s.static_props.Blank
	fish_mesh=s.study.part(s.market,"TwoFish",s,1)
	drawing=s.study.part(s.market,"TrailMarks",s,1)
	for n in [drawing,fish_mesh]:n.transform=note.multimesh.get_instance_transform(0)
	drawing.show()

func open(id,lines):
	scene=id
	pages=lines
	page=mini(saved.get(id,0),lines.size()-1)
	if id=="nest":nest_seen=true
	start_line()

func end(s,commit):
	if scene=="" :return
	if commit:
		saved.erase(scene)
		if shopping() or scene=="remember":saved.erase("home")
		match scene:
			"family":
				talked=true
				if beside and s.hidden and not s.airborne:
					s.house.packer.after_dream(s)
			"birthday":grown=true
			"remember":recalled=true
			"reserve","pick_reserve":
				picked=scene=="pick_reserve"
				fish=1
			"take","pick_take","collect":
				if scene!="collect":picked=scene=="pick_take"
				fish=2
				shop_count+=1
			"gift","home":
				if fish!=3:
					closing_fish=fish
					fish=3
					fish_mesh.hide()
				if scene=="home":
					done=true
					recalled=true
					saved.clear()
			"again":visited=true
	elif scene!="board":saved[scene]=page

	if shopping():s.speech.finish(s.vendors)
	scene=""
	page=0
	pages=[]
	find(s)

func shopping():
	return scene in SHOP

func ask_fish(s):
	var own=s.speech.order==2
	s.speech.order=0
	if fish>=2 or (fish==1 and not returned):return
	var id="collect" if fish==1 else ("pick_" if own else "")+("take" if returned else "reserve")
	# Resume only the same offer. Changing one's mind starts the other exchange cleanly.
	for key in SHOP:
		if key!=id:saved.erase(key)
	if fish==1:open(id,LIFT)
	elif own:open(id,PICK+(LIFT if returned else KEEP))
	else:open(id,[["鱼贩","这两条刺少，你阿姊爱吃。"]] if returned else KEEP)

func find(s):
	var p=s.actor.position
	var q=Vector2(p.x,p.z)
	cue=""
	beside=false
	prompt=""
	if s.transfer>0 or s.airborne:return
	if s.woods:
		var gap=p.z-s.Trail.creek(p.x)
		if gap< -2.14 and (absf(p.x-5.)>1.13 or p.y<.002):
			if not crossed:route=mark
			crossed=true
		if gap>2.14 and crossed and (absf(p.x-5.)>1.13 or p.y<.002):returned=true
		if absf(gap)<1.9:mark="倒木" if p.x<8 else "踏石"
		if returned and not recalled and q.distance_to(Vector2(1.3,9.))<3.12:cue="remember"
		if done and not visited and gap>1.84 and gap<4.62 and (absf(p.x-5.)<2.1 or absf(p.x-10.8)<2.1):cue="again"
		if crossed and q.distance_to(NEST)<2.85:cue="nest"
	else:
		if not walked_out and p.x> -2.62 and p.z>15.:
			walked_out=true
			greeting=2.5
			if not talked:thought=6.2
		beside=p.z<14.17 and p.z>9.4 and q.distance_to(s.house.PERSON)<2.14
		if beside and not done:
			if returned:cue="gift" if picked and fish==2 else "home"
			elif not talked:cue="family"
			elif not grown:cue="birthday"
		if p.y<.13 and q.distance_to(DOOR)<2.57 and p.x< -2.88:cue="board"
		if returned and not recalled and p.x>26.45 and absf(p.z+4.5)<1.65:cue="remember"
	prompt={"gift":"和阿姊说话","birthday":"再问阿姊一句","board":"看看木板","family":"和阿姊说话","home":"跟阿姊说说梦" if picked and fish==3 and closing_fish==2 else "和阿姊说话","remember":"回头看看","again":"回头看一眼","nest":"听听草丛里"}.get(cue,"")
	s.speech.fish_state=fish
	s.speech.fish_word="" if fish>=2 or (fish==1 and not returned) else ("来拿那两条鱼。" if fish==1 else "替我挑两条。")


func interact(s):
	greeting=0.
	thought=0.
	elapsed=maxf(elapsed,5.)
	match cue:
		"gift":open("gift",GIFT)
		"birthday":open("birthday",BIRTHDAY)
		"family":open("family",DREAM)
		"board":
			var note="倒木在前，两面旗在后。"
			if fish!=3:note="鱼是阿姊要的。底下那截倒木、两面鸟旗，却是少年醒来时，照着梦里画的。"
			open("board",[["",note,"kept" if fish==3 else "mark"]])
			looked=true
		"remember":
			open("remember",[["",""],["少年","昨夜梦里也是……先过倒木，才见这两面旗。"],["少年","昨夜我走的，是回家的路。"]])
		"home":
			var lines=[[["阿姊","回来啦？鞋搁外头，别踩我一地水。"]],[["少年","鱼还在摊上养着。"],["阿姊","成，我去拿。"]],[["阿姊","哟，这回倒是数清楚了。"]],[]][fish].duplicate()
			if not recalled:
				lines.append_array([["少年","昨夜梦里，从倒木上下来，才看见这两面旗。"],["阿姊","那你不是正往家走么？"]])
			open("home",lines+FINISH)
		"again":open("again",[["少年","从这儿再往里，昨夜我究竟走了多远？"]])
		"nest":
			s.foley.sound("young",.7)
			open("nest",[["少年","嘘……草底下还有一声。" if not nest_seen else "还在呢。"]])

func start_line():
	var words=pages[page][1]
	time_left=.94 if words=="" else clampf(1.12+words.length()*.148,1.85,5.5)

	if scene=="gift":time_left=[3.88,1.98,1.27,2.78][page]
	if scene=="birthday":
		time_left=[3.14,2.55,3.04,2.93,1.93,1.48,3.38,3.96,1.46,2.21,1.12,2.96,1.58,1.73][page]

func advance(s):
	page+=1
	if page>=pages.size():end(s,true)
	else:start_line()

func key(s,k):
	if scene!="":
		if k==KEY_ESCAPE:end(s,false)
		elif k in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:advance(s)
		else:return k in [KEY_Q,KEY_UP,KEY_DOWN] or (k>=600 and k<700)
		return true
	if cue!="" and s.speech.talker<0:
		if k==KEY_E:
			interact(s)
			return true
		if s.hidden and k==KEY_V and cue in ["remember","again"]:interact(s)
	return false

func tick(s,dt):
	elapsed+=dt
	greeting=maxf(0.,greeting-dt)
	thought=maxf(0.,thought-dt)
	if not s.hidden or s.speech.talker>=0 or (walked_out and s.actor.position.x< -2.88):
		thought=0.
		greeting=0.

	find(s)

	if scene=="":return
	if shopping():
		if s.speech.talker!=0:end(s,false)
		else:s.speech.present_fish=scene.begins_with("pick_") and page in [0,1,4,5]
	elif cue!=scene:
		end(s,false)
	if scene=="" or scene=="board" or not s.hidden:return
	time_left-=dt
	if time_left<=0:advance(s)

# Use the current bank, even on a second trip. H never advances a story flag.
func directions(s):
	var p=s.actor.position
	if s.woods:
		if p.z<s.Trail.creek(p.x)-1.9:
			return "向南过倒木或踏石，回到来时的岸边。沿小路向西，两面蓝底白鸟旗之间通往市场。"
		if returned or done:
			return "沿溪南的小路向西走，从两面蓝底白鸟旗之间回到市场。"
		return "顺着小路到溪边。倒木在西，踏石在东，都能过溪。"
	if done:
		return "井边的巷子往北通桑下驿。驿站往东是市场，再往东是千鸟森。"
	# Match the visible district on both sides of the well.
	var here=s.place_name(p)
	if here=="井边":
		if returned:return "井西边是家里的院门，进院沿石路走到黄顶屋。"
		return "从井西边的巷子往北到桑下驿，沿街往东是市场。千鸟森在街东头。"
	if returned:
		if here in ["家中","羽部家巷"]:
			if not beside:return "阿姊在黄顶屋里，行囊旁边。"
			if scene!="":return "随时可以走开。"
			return "E "+prompt+"。随时可以走开。"
		if p.x<3.:return "沿驿站前的巷子往南到井边，井西进院，沿石路进黄顶屋。"
		return "沿街往西到桑下驿，再往南到井边。井西进院，沿石路进黄顶屋。"
	if here=="家中":
		return "出屋下石阶，向右穿过院门。井前左拐往北走，过桑下驿右转去市场。"
	if here=="羽部家巷":
		return "穿过东边的院门，沿井西边的巷子往北到桑下驿，往东是市场。"
	if p.x<3. and p.z>0.:
		return "沿巷子往北到桑下驿，右转往东是市场。鱼摊在市场南边，千鸟森在街东头。"
	if p.x>24. and p.z> -3.:return "沿东巷往北到林口，从两面蓝底白鸟旗之间进千鸟森。"
	return "鱼摊在日晷台阶对面，蓝条棚下。沿街往东，从两面蓝底白鸟旗之间进千鸟森。"

func show(s):
	var ambient=""
	if scene=="" and s.speech.talker<0 and not s.woods and s.transfer==0:
		if greeting>0:ambient="哎！记着，两条！" if looked else "哎，捎两条鱼回来！"
		elif thought>0:ambient="昨夜梦里那截倒木……是在千鸟森吧？"
		elif not walked_out and beside and elapsed<4.95:
			ambient="过去吧。" if elapsed<1.22 else "昨晚上折腾了大半宿，今儿倒起得早。"
	var state={"atFamily":beside,"scene":scene,"line":[] if scene=="" else pages[page],"prompt":prompt if scene=="" and s.transfer==0 and s.speech.talker<0 else "","index":page,"aside":ambient,"alt":"","woods":s.woods,"hint":directions(s),"homeward":returned,"settled":done,"back":s.view==1}
	if scene=="" and beside and ambient!="" and ambient!="过去吧。" and s.transfer==0:
		var role=pages[page][0] if scene!="" else "阿姊"
		if role!="":
			var head=s.house.packer.face.global_position+Vector3.UP*.68 if role=="阿姊" else s.actor.position+Vector3.UP*1.99
			var pos=s.cam.unproject_position(head)/s.get_viewport().get_visible_rect().size
			state.anchor=[snappedf(pos.x,.001),snappedf(pos.y,.001)]
	var packed=JSON.stringify(state)
	if packed==last:return
	last=packed
	JavaScriptBridge.eval("window.playStory("+packed+")",true)
