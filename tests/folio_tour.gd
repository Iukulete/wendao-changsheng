extends "res://tests/strand_tour.gd"
## Sample the physical framebuffer. Layout units must not drift from the paper shader.
func sample(page:String,ledger:bool):
	await wait_s(.12)
	await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	var px:=img.get_size()
	var ratio:=float(px.y)/900.
	var origin:=Vector2(px.x-1440.*ratio,0)*.5
	var edge:=768. if ledger else 804.
	var before:=Vector2i(origin+Vector2(edge-16.,188.)*ratio)
	var after:=Vector2i(origin+Vector2(edge+32.,188.)*ratio)
	var dark:=img.get_pixelv(before).get_luminance()
	var light:=img.get_pixelv(after).get_luminance()
	print(page," ",px," spine ",before," ",after," luminance ",dark," / ",light)
	verify(px==Vector2i(1280,720) and light>.59 and light-dark>.31,"spine alignment "+page)
	verify(img.save_jpg(g.folder.path_join(page+".jpg"),.97)==OK,"write "+page)

func run(scene):
	g=scene
	fast=true
	await wait_s(.18)
	var initial:Dictionary=g.s.snapshot()
	await tap(KEY_I)
	verify(g.s.rig.ledger and g.hud.plate==0 and not g.hud.Machine.available(g.s),"new game has no engine page")
	await tap(KEY_Q)
	verify(g.hud.plate==0,"locked until discovered")
	await sample("first-bearing",true)
	await tap(KEY_ESCAPE)
	for i in 4:
		await tap([KEY_B,KEY_C,KEY_K,KEY_J][i])
		verify(g.open and g.page==i,"character tab")
		await sample(["bag","robe","art","notes"][i],false)
	await tap(KEY_ESCAPE)
	verify(g.s.snapshot()==initial,"browsing does not change saves")
	print("folio tour PASS")
	await g.finish()
