extends RefCounted
## A station key belongs to the port plan. A step owns all text shown during that visit.
const ID := "fish_soup"
const TITLE := "一碗鱼汤"
const STEPS := [
	{"at":"fish", "goal":"到鱼摊找老渔夫", "action":"接过鲜鱼", "reply":"老渔夫   ·   帮我把这条黄鱼捎给茶舍吧，趁鲜。"},
	{"at":"tea", "goal":"沿石阶送鱼到茶舍", "action":"送鱼换汤", "reply":"茶娘   ·   鱼汤煨好了。这一盅，带回船上喝。"},
	{"at":"lamp", "goal":"把热汤带回船灯旁", "action":"点灯开饭", "reply":"灯火亮了，船上多了一碗热汤。"}
]
const EPILOGUE := "已归舟 · 随处走走"
const NIGHT_ON_COMPLETION := true
