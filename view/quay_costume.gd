extends RefCounted
## Hand-pixelled clothing and tools. Build one local atlas per occupation, once.
## Idle and two weight shifts, then the same poses facing up the quay.
const Life=preload("res://core/quay_life.gd")
const SIZE:=52
const EDGE:="251d29"
const HAIR:="332431"
const SKIN:="f5ba8b"
const SUN:="ffe0ad"
const RED:="bb4434"
const IVORY:="f4dfac"
const GOLD:="ecaa50"
const COATS:=[
	["632936","b64132","ee7950"],["463127","946040","cc9353"],
	["1e3848","287579","69c6b0"],["482944","814566","d88e98"],
	["804029","e68e3d","ffda67"],["1b263e","3a5365","718b96"],
	["313356","586695","9eb9cd"]]
var page:Image
var origin:=Vector2i.ZERO

func rect(x:int,y:int,w:int,h:int,ink:String):
	page.fill_rect(Rect2i(origin+Vector2i(x,y),Vector2i(w,h)),Color(ink))

func oval(x:int,y:int,w:int,h:int,ink:String):
	for j in range(-h,h+1):
		var radius:=roundi(w*sqrt(maxf(.0,1.-pow(float(j)/(h+.3),2.))))
		rect(x-radius,y+j,2*radius+1,1,ink)

func band(x:int,y:int,w:int,h:int,c:String):
	rect(x-1,y-1,w+2,h+2,EDGE)
	rect(x,y,w,h,c)

func build(id:int)->Texture2D:
	page=Image.create(SIZE*3,SIZE*2,false,Image.FORMAT_RGBA8)
	for row in 2:
		for col in 3:
			origin=Vector2i(col,row)*SIZE
			figure(id,[0,-1,1][col],row==1)
	var texture:=ImageTexture.create_from_image(page)
	page=null
	return texture

func figure(id:int,step:int,back:bool):
	var palette:Array=COATS[id]
	var shadow:String=palette[0]
	var cloth:String=palette[1]
	var seam:String=palette[2]
	var wide:=id==Life.PORTER or id==Life.COOK
	var robe:=id in [Life.TEA,Life.MENDER,Life.WATCH]
	var old:=id==Life.WATCH or id==Life.TEA
	var hair:="716263" if old else HAIR
	var bob:=int(step!=0)+int(id==Life.RUNNER)*3
	var w:=9 if wide else 7
	for side:int in [-1,1]:
		var leg:=26+side*(4+absi(step))
		var lift:=maxi(0,side*step)*3
		band(leg-2,38,5,9-lift,shadow)
		rect(leg-2,43-lift,5,2,"c7ab87")
		rect(leg-3,46-lift,7,3,EDGE)
		rect(leg-2,47-lift,4,1,"786362")
	origin.y+=bob
	# A kick pleat, turning sleeves and a double-wrapped sash.
	oval(26,29,w+2,11,EDGE)
	for i in 17:
		var hw:=w+mini(i/5,2)
		rect(26-hw-1,24+i,2*hw+3,1,EDGE)
		rect(26-hw,24+i,2*hw+1,1,shadow)
		rect(27-hw,24+i,2*hw-3,1,cloth)
		rect(27-hw,24+i,2,1,seam)
	if robe:
		band(17,37,19,6,shadow)
		rect(18,36,10,6,cloth)
		rect(19,41,14,1,seam)
	for side:int in [-1,1]:
		var arm:=26+side*w
		var offset:=side*step
		oval(arm,28+offset,4,6,EDGE)
		oval(arm,28+offset,3,5,cloth)
		rect(arm-2,24+offset,3,2,seam)
		band(arm-2,32+offset,5,2,shadow)
		rect(arm-1,34+offset,3,2,SKIN)
	rect(18,31,17,3,shadow)
	rect(19,31,14,1,GOLD)
	if not back:
		for k in 7:
			rect(20+k,23+k,3,1,IVORY)
			rect(30-k,23+k,2,1,seam)
		if id in [Life.COOK,Life.FISHER,Life.RUNNER]:
			rect(21,33,11,7,"d0b58c")
			rect(21,33,8,6,IVORY)
			rect(22,37,9,1,"c6835a")
		rect(24,31,4,3,GOLD)
		rect(25,32,2,1,shadow)
	if id in [Life.COOK,Life.TEA,Life.MENDER]:
		oval(30,7,5,5,EDGE)
		oval(30,7,4,4,hair)
		rect(26,5,6,1,"977279")
		rect(24,8,14,1,GOLD)
		rect(34,9,2,5,RED)
	oval(26,16,9,9,EDGE)
	oval(26,15,8,8,hair)
	rect(21,10,6,2,"997879" if old else "625069")
	if not back:
		oval(25,18,7,6,SKIN)
		oval(24,17,5,5,SUN)
		rect(18,13,14,3,hair)
		rect(19,15,3,2,hair)
		rect(28,14,3,3,hair)
		for x in [21,27]:
			rect(x,17,2,3,EDGE)
			rect(x,17,1,1,"725044")
		rect(24,21,2,1,"ac6151")
		rect(30,18,2,4,hair)
		if old:
			rect(20,20,2,1,"d99675")
			rect(27,20,2,1,"d99675")
		if id==Life.WATCH:
			oval(25,23,4,2,"b2aca0")
			rect(23,21,4,1,"5c4842")
	elif robe:
		oval(27,22,5,6,hair)
		rect(24,20,6,2,RED)
	if id==Life.FISHER:
		for j in 8:
			var r:=3+j*2
			rect(26-r,6+j,2*r+1,2,EDGE)
			rect(27-r,6+j,2*r-1,1,GOLD if j%3 else "c3813e")
		rect(10,13,30,1,IVORY)
	if id==Life.WATCH:
		band(18,8,16,5,shadow)
		band(16,12,20,2,cloth)
		rect(24,11,3,3,GOLD)
	if id in [Life.COOK,Life.PORTER,Life.RUNNER]:
		var dye:=IVORY if id==Life.COOK else seam
		rect(18,12,16,2,dye)
		rect(32,14,3,3,dye)
		rect(34,16,3,5,dye)
	if not back: tool(id)
	origin.y-=bob

func tool(id:int):
	match id:
		Life.PORTER:
			band(14,24,22,13,"884427")
			for y in [25,29,33]: rect(15,y,20,3,"bb7041")
			for x in [16,31]:
				rect(x,24,2,13,IVORY)
				rect(x+1,24,1,13,"c68e54")
			rect(22,26,5,5,IVORY)
			rect(24,27,1,3,RED)
			for x in [13,34]: rect(x,30,4,4,SKIN)
		Life.COOK,Life.RUNNER:
			band(14,32,21,2,"a55131")
			for x in [18,26]:
				rect(x,29,6,3,"b0cdbe")
				rect(x-1,28,8,1,IVORY)
				rect(x,29,5,1,"366665")
				rect(x+1,26,1,2,"c2dac8")
		Life.FISHER:
			band(10,33,13,7,"92502d")
			for x in [11,15,19]: rect(x,33,2,7,"d79144")
			rect(9,33,15,2,GOLD)
			oval(15,32,4,2,"a5d8d7")
			rect(18,30,3,2,"4f8282")
			rect(12,32,1,1,EDGE)
		Life.WATCH:
			rect(9,29,14,2,"78452a")
			rect(11,30,1,4,GOLD)
			oval(11,37,5,6,EDGE)
			oval(11,37,4,5,RED)
			oval(11,37,2,4,GOLD)
			rect(10,35,2,4,"fff4ac")
			rect(11,43,2,3,RED)
		Life.MENDER:
			band(12,30,20,6,"b7b8b7")
			rect(12,30,20,2,IVORY)
			rect(19,30,3,6,RED)
		Life.TEA:
			band(15,26,7,12,"794129")
			rect(16,27,5,9,"d2ab72")
			for y in [28,31,34]: rect(17,y,3,1,"96643a")
