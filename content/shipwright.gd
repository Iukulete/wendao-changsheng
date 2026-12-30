extends RefCounted
## Short exchanges leave the two knocks unexplained.
const LABELS={
	"tracks":"你怎么知道有人来？", "ask":"你在这儿等谁？",
	"promise":"我去航标旁试试。", "remind":"那盏灯怎么用？",
	"rig":"两块浮板，真能下水？", "report":"我叩了一声，海上回了两声。",
	"gift":"接过他递来的帆布", "lesson":"教我怎么用这面帆。", "memory":"还要留在岛上吗？",
	"shoes":"把断桥上的红绸递给他。","leave":"告辞"
}

static func words(s) -> Array:
	var w=s.wright
	match w.topic:
		"supper":
			return ["粥快熬干了。", "丫头，坐吧。靠火那碗是你的。"]
		"tracks":
			if s.craft.taken("rack"):
				return ["晒架叫人拆了，绳结却解得干干净净。","岛上那些长毛的，哪有这份耐心。叫我邵伯吧。"]
			return ["退潮后，滩上多了一行脚印。","我那双鞋，左脚跟缺了一块。你的没缺。叫我邵伯吧。"]
		"ask":
			if s.home.invited and not s.passage.told: return ["你煮的鱼汤，鲜得很。","往后不靠岸，也记得天黑就把笼子放下去。"]
			if s.passage.told: return ["第二块板底下，真有双鞋。","你看，左边那只，比右边厚了整整三层。"]
			if w.owns_sail(): return ["帆上的补丁还牢靠吧？","那一针一线，可比我这把老骨头结实。"]
			if s.answered and s.returned: return ["你回来了。", "先别急着喝粥。湾口那座铜标，有动静么？"]
			if w.stage==w.Stage.PROMISED: return ["我每天傍晚都在这儿。","赶不上就明天来。寂潮一到，灶火护不住人。"]
			return ["最后一条船走那天，我闺女说，到了对岸就叩灯。","偏偏那晚，湾口的铜标哑了。你若出湾，替我听一听？"]
		"promise","remind":
			return ["把旧灯系在筏上，朝东划到那座铜标边。","轻叩一下，等海风过去。听见什么，回来照实跟我说。"]
		"rig":
			if s.craft.taken("rack"):
				return ["你拆的那副晒架，是我拿旧船肋做的。能浮。","四根藤搓两道绳，一道扎板，一道系灯。"]
			return ["留着晒架吧。退潮后，南边礁脊上有两根好木头。","四根藤搓两道绳，一道扎板，一道系灯。"]
		"report": return ["……两声。", "她小时候够不着门闩，回家就这么敲。"]
		"gift": return ["她走前缝的。红边朝外，海上隔老远都认得。","你替我把它带出去，兴许有人认得这针脚。"]
		"lesson": return ["上筏按 V 升帆，从铜标边上绕过去，往东。","要看见半轮铜月亮，就往它底下靠。那儿有口井。"]
		"silk": return ["这绸子……反面一长两短，末了还打个死结。","我教了她多少遍呀。"]
		"shoes": return ["我还当她嫌我走得慢，先上了船。","原来那晚，她跑回船棚给我补鞋去了。"]
		"memory": return ["再守一阵吧。", "船从海上望过来，岛上总得有一点火。"]
	return []

static func note(s) -> String:
	var w=s.wright
	if s.passage.told: return "红绸留在了船棚。邵伯弯下腰，一遍遍抚平它。"
	if s.passage.thread: return "红绸上的针脚和帆上一样。傍晚拿给邵伯看看。"
	if s.passage.awakened: return "气走足底。回潮台的断桥对面，还系着一条红绸。"
	if s.passage.blooms(s.cycle()): return "莲心又结了一滴露。上筏按 R，试着引气入体。"
	if s.passage.planted: return "守在灯边歇到清晨，归潮莲会再结露。"
	if s.passage.landed: return "废井里生了朵青莲。水面浮着一滴露。"
	if w.owns_sail(): return "邵伯把红边帆给了我。登筏按 V，借西风东行。"
	if s.answered and s.returned: return "把那两声回响带给邵伯。傍晚去北坡的火边。"
	if s.answered: return "我只叩了一声，雾里却回了两声。先回岸上。"
	if w.stage==w.Stage.PROMISED: return "替邵伯捎个信。划到东边的铜标旁，按 F 叩灯。"
	return "邵伯每天傍晚在北坡煮粥。他总多摆一只碗。"
