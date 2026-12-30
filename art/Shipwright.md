# 北坡 · 烟火和红边帆

把船棚放在山路的背风面。靠火的一边摆一条短凳、一只青边碗和一双筷子。红围巾、棚顶破帆与送给玩家的旧帆都用褪色的朱红，第一次出航与第二次出航从轮廓上就有区别。

## 场景

- [邵伯](Shao.png)一张图有三种姿势。没打招呼时蹲着拨火，交谈时起身，递帆时伸出手。按脚底锚点对齐。人物和棚布都接受[局部火光](../view/firelight.gdshader)，背光肩保留蓝色，避免整个人泛橙。
- [补帆棚](Loft.png)采用独立剪影，棚下的光与火坑分别控制。三脚架、锅沿、灶石、凳子、筷子和碗用场景几何搭建。[炊烟](../view/hearth.gdshader)在火苗上方被风吹斜，火星渐隐，柴火声随距离衰减。火光应照亮来客，但不具备旧灯的庇护能力。
- [红边帆](../view/reed_sail.gdshader)为细分帆面，有横缝、补丁和风压弧度。桅杆跟着筏的位置和潮水走。对话机位把两个人留在火堆两侧，离开后恢复原来的镜头和玩家位置。
- 远端构图检查点包括 shao-smoke、shao-supper、shao-late、shao-report、shao-gift 和 shao-sail。测试记录人物脚底与火堆的投影，检查对白区域和文字宽度。

## 内置 imagegen 原创素材记录

### Shao

```text
Create an ORIGINAL game production sprite strip for a Chinese maritime xianxia RPG in the twilight of an industrial age. Exactly three FULL BODY pixel art poses, equally spaced from left to right in a single horizontal row, transparent background, 2.4:1 landscape, with clear transparent gutters and margins all around each character. The same aged but lively Chinese boatwright in all three poses, 68 year old, rugged broad build, craggy sun-bronzed face, kind but tired heavy dark eyes, two thick expressive white brows, late grey swept-back hair with small looped topknot secured by a wooden peg, trimmed grey and white beard, rolled up ivory coarse linen sleeves under a weathered indigo-blue sleeveless short coat with patched gold sash and small brass clasps, dark brown leather work apron tied short, a small bronze carpenter's square, hemp cord, simple black cloth boots. Distinctive little rust red scarf at neck. No hat. Same size head and identical lighting and outfit on all three. An older worker, not a wizard or warrior. Approximately 3.7 heads tall. Dignified and lively. Refined elegant hand-authored 32-bit RPG pixel sprite aesthetic: dark warm one-pixel outer outline, precise clusters of pixels, well defined shading planes, silver hair highlights, readable faces, warm amber edge light from lower left. No airbrush. Depict from slight high angle of a role playing game. 
LEFT figure crouches with one knee up next to an invisible fire facing screen LEFT in 3/4 view, holding a little rice bowl in one hand, other hand reaching down to stir with a stick. MIDDLE: same man fully upright facing screen LEFT in 3/4 view, arms casually folded, listening to a person standing to his left with a slightly amused raised brow. RIGHT: same man fully upright facing screen LEFT, gesturing with one open hand as if offering someone a folded little piece of ivory sailcloth with a red edge. Three discrete sprites, each comfortably within its own third of image and boot soles at same y level. Transparent cutouts. No shadow or platform, no labels, no text, no scenery, no smoke and no fire.
```

### Loft

```text
An isolated production game sprite on a transparent background, for a Chinese maritime cultivation RPG, a single weather-beaten boatwright's LEAN-TO workbench made of a torn sail from an abandoned junk. A small ramshackle OPEN AIR workstation at an old Chinese boatyard on a forgotten island, rendered like a premium 32-bit pixel-art diorama, tactile handcrafted clusters, richly detailed yet legible when scaled down, warm sun coming from upper right. Three quarter top-down orthographic viewpoint, looking slightly down about 24 degrees, front side open and facing viewer. Wide landscape, 1.7:1. A small sagging ivory canvas awning with one worn rusty vermilion stripe and many hand sewn patches, raised on two uneven driftwood poles with lashings and knots, rolled bamboo on short roof edge, a dark navy scrap of sailcloth hung from one side, a faded rust-red ribbon tied to the tallest pole streaming left, a tiny warm amber paper lantern hanging on the right, dark coal blue shadows under the awning. Below the awning is a small battered low timber bench with a wooden hand plane, rolled up cloth, a loose coil of rope, a wicker basket of boat tools, and a couple of planks lashed together at one side. A few green weeds at base of poles. Rich patina. Ground line along bottom edge. A very tight simple striking silhouette with strong contrast and fine dark outlines. All extremities must fit fully within canvas. The bench should feel lived-in and cared for, handmade and humble. No buildings, boats, fireplace, smoke or food, no people, no text, no insignia, no scene, no landscape or ground base, no cast shadow, no texture behind the sprite. One complete freestanding isolated cutout with transparent margins.
```
