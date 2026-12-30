extends RefCounted
## All visual representations of a robe share this registration data.
const EXPRESSION=preload("res://art/ChaoJoy.png")
const REACH=preload("res://art/Reach.png")
const LISTENING=preload("res://art/Listening.png")
const BLINK=preload("res://art/ListeningBlink.png")
const NIGHT_FACE=preload("res://art/ChaoFace.png")
const HUSH=preload("res://art/Hush.png")
const FRONT=preload("res://art/Still.png")
const STRIDE=preload("res://art/Stride.png")
const TURN=preload("res://art/Near.png")
const BACK=preload("res://art/HushWalk.png")
const STYLES={
	"return_tide":{
		"label":"归潮","stitch":"海水纹广袖  ·  青缎束腰",
		"portrait":LISTENING,
		"sheet":HUSH
	},
	"night_watch":{
		"label":"夜渡","stitch":"银鱼纹短氅  ·  朱缎束腰",
		"portrait":preload("res://art/WanDeng.png"),
		"sheet":preload("res://art/WanDengWalk.png"),
		"top":[3,347,690],
		"sole":[[313,313,313,313],[658,662,662,662],[1000,1004,1002,1004]],
		"center":[[227,611,995,1380],[202,586,971,1357],[201,585,970,1356]]
	}
}

static func other(id:String)->String:
	return "night_watch" if id=="return_tide" else "return_tide"

static func grip(slot:Dictionary,row:int,col:int)->Vector3:
	if slot.sheet==HUSH: return Vector3(.51,.792,.12)
	if slot.sheet==STRIDE:
		return Vector3([.32,.35,.31,.46][col],[.346,.379,.342,.582][col],.16)
	if slot.sheet==FRONT:
		return Vector3([.238,.28,.238,.226][col],[.391,.386,.391,.497][col],.12)
	if row==0: return Vector3([0.,-.03,.09,-.04][col],.277,.16)
	if row==1: return Vector3([.23,.26,.22,.23][col],.26+(.088 if col%2==1 else 0.),.14)
	return Vector3(.27,.186,-.06)

# Both rows share the standing scale, otherwise squatting enlarges the head.
static func reach(id:String,age:float)->Dictionary:
	var col:=0 if age<.10 else (1 if age<.25 else (2 if age<.53 else (3 if age<.74 else 0)))
	var dark:=id=="night_watch"
	var x:int=[85,505,940,1370][col]
	var anchor:int=[260,670,1104,1536][col]
	return {"sheet":REACH,"region":Rect2(x,448 if dark else 3,313,407),
		"pupils":Vector4(-1,-1,-1,-1),"height":395.,"anchor":float(anchor-x)}

# Atlas rectangles are measured in source pixels. Sole and shoulder width remain stable.
static func slot(sheet:Texture2D,r:Rect2,center:float,h:float)->Dictionary:
	return {"sheet":sheet,"region":r,"anchor":center-r.position.x,"height":h,
		"pupils":Vector4(-1,-1,-1,-1)}

static func listen(raised:bool,shut:bool)->Dictionary:
	var idx:=0 if not raised else (2 if shut else 1)
	var f:=slot(HUSH,Rect2(724*idx,1,724,720),[409.,1104.,1827.][idx],714.)
	if idx!=2: f.pupils=[Vector4(443,169,480,160),Vector4(1140,169,1176,160)][idx]
	return f

static func white(row:int,col:int,moving:bool)->Dictionary:
	if row==1:
		var idx:int=[0,1,0,2][col]
		var f:=slot(FRONT,Rect2(620*idx,4,620,835),[354.,942.,1545.][idx],829.)
		f.pupils=[Vector4(336,194,385,194),Vector4(922,194,972,194),Vector4(1524,194,1573,194)][idx]
		return f
	if row==2:
		return slot(BACK,Rect2(384*col,678,384,321),[237.,594.,948.,1305.][col],315.)
	if not moving:
		if row==3: return slot(TURN,Rect2(0,2,560,670),305.,661.)
		return listen(false,false)
	return slot(STRIDE,Rect2(598*(col%2),0 if col<2 else 658,598,625),[315.,913.,323.,922.][col],619.)

# Rows face right, forward, away, and diagonally forward.
static func frame(id:String,row:int,col:int,moving:=false)->Dictionary:
	if id=="return_tide": return white(row,col,moving)
	var style:Dictionary=STYLES[id]
	var y:int=style.top[row]
	var h:int=style.sole[row][col]-y
	var w:int=style.sheet.get_width()/4
	return slot(style.sheet,Rect2(col*w,y,w,h+1),style.center[row][col],h)
