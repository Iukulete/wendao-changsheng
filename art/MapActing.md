# 归潮在地图上的神情 · 0.3.3

白衣以[俯首听灯](Listening.png)为准。靠近灯时，目光落在右下，眼睑稍垂，嘴唇微张。正面发簪和朱砂居中，保留淡紫虹膜与深色上眼线，避免在小尺寸下完全闭眼。眼睛、脸和手要和灯在同一幅实机场景里检查。

## 各姿势的取帧

| 原图 | 游戏取帧 |
| --- | --- |
| [Hush](Hush.png) | 空手侧立、提灯、闭眼听声。玩家拾灯后先抬手，远处的回应传来才闭眼。实物灯始终由场景绘制。 |
| [Still](Still.png) | 朝正面停步和向前走。三张表情一致。交替帧只在裙下切换步脚，修正原图里同一只靴子连续在前的问题。 |
| [Stride](Stride.png) | 侧面步态四帧。身体向前，脸有轻微侧转，保留两只眼睛。左右镜像。 |
| [Near](Near.png) | 左上角用于空手斜向停步。其余帧未用。 |
| [HushWalk](HushWalk.png) | 只用最下面一排背影，保留长发、红绳、波纹衣摆。原先的正脸不再使用。 |
| [Reach](Reach.png) | 两套衣装各四帧弯腰动作。沿用上一版的侧影。 |

[衣装表](../view/robes.gd)按实际图幅记录每个姿势的脚底、行走中心、手的位置和眼睛采样位置。[地图视图](../view/strand_view.gd)控制姿势和旧灯，拾取时在默认镜头下短暂拉近，滚轮选择的其它焦距不变。按 C 进入状态页，Z 放大到 364 像素，Q 转向。小人预览和地图共用取帧。衣装夜渡继续用原先的三排行走图和表情。没有修改游戏数值和保存格式。

## 实机检查

在授权的 4090 上运行 coast 或 reel。front-normal 是默认游玩距离，front-close 是同场景拉近，listen 与 still 分别记录提灯和短暂闭眼，detail 与 robe-right 给出正面与斜侧脸对照。确认脚底不滑、灯柄贴住手、睫毛和瞳色在两种尺度下清楚。切换夜渡再读档，确认两套衣装都可拾灯。

## 内置 imagegen 素材记录

### Hush

底稿为 Listening、ChaoFace 和 ShouChaoWalk。

```text
For our original Chinese fantasy RPG, draw production in-game PIXEL ART of the SAME adult white-haired woman in the first reference, as THREE matching full-body standing sprites on a wide, transparent sprite sheet. Her acting and beautiful face are the priority. Reference 1 is the required expression: replicate that unique gentle half-lidded lilac gaze lowered to viewer's RIGHT with long eyelashes, chin dipped, lips slightly parted as though she has heard the sea reply. The large graphic shape of the cheek and bangs, relaxed shoulder line, eyes with dark lashes and tiny violet glint must be clearly readable even at small size. NO cheerful expression. Keep both eyes visible in a three-quarter front view turned 25 degrees to viewer's right. Reference 2 clarifies her whole outfit: white wrap robe with teal wave hems, dark sash, crescent bronze fastener, red cords, narrow black sheer inner lapel, slim sheathed sword, black boots, very long white hair with light wisteria shadows to her knees drifting left, high single bun with jade crescent ring, bronze hairpin, red ribbon, red forehead teardrop. Use reference 3 only for scale, clothing and pixel art technique. Each full character should be about four heads tall including the bun, a generous sized beautiful mature face like a premium 32-bit JRPG sprite, clean strong dark outlines and precise clusters of opaque colored pixels, no blurry painting. Warm sunlight edge on white strands.
Exactly ONE HORIZONTAL ROW, three evenly spaced, independent complete characters, large clear gutters, standing on same invisible baseline, each one from hair ornament to both shoes, same scale. All three stand on the exact same spot WITHIN THEIR CELL, feet a little apart, near foot forward. All are the same person played with restraint:
LEFT one: pensive three quarter idle facing slightly right, head tilted a little down and right like the portrait, BOTH arms relaxed, one at her waist and the other hanging naturally, curious and attentive. 
MIDDLE one: same pose, her far hand now lifted a little OUT to the viewer's RIGHT, holding an invisible handle, small delicate clenched fist just outside the body at lower rib height, elbow a slight bend, leave clear EMPTY TRANSPARENT SPACE below her fist to the right of the skirt for an object the game will render. She inclines her head to gaze down toward that hand. Near hand remains on her sash.
RIGHT one: identical to MIDDLE one, far hand in exactly same position just outside the silhouette, but eyelids softly CLOSED, head bows just slightly as if listening, a little wind in the long hair. 
Do not draw the lantern, objects, scenery, cast shadows or ground. No captions or labels, no grid lines. Transparent background, preserve all three silhouettes, complete feet.
```

### HushWalk

底稿为 Hush 和 ShouChaoWalk。

```text
A functional RPG WALK CYCLE sprite sheet of the exact same original adult female sword cultivator seen in the first attached image. Use ONLY the first character at left from image 1 as model, no lantern, natural swinging arms. Keep her exact head size relative to body (3.6 heads including ornament), clothing length, face, large jade hair ring, red tassels, especially those distinctive half lowered long dark lashes, beautiful reserved violet eyes gazing slightly down, lip slightly parted and calm expression, high bun, silver hair with lavender shadows and wisps, long white wave kimono robes, narrow dark gray gauze lining in collar, teal sash, crescent buckle and sword. Masterful precise opaque clustered pixel art and dark outlines like reference 1. The second reference is ONLY for the walk cycle layout and strides; the first is for all art and proportions. 
Transparent landscape square-ish atlas. EXACTLY 12 completely separate humanoid sprites, with generous transparent gutters in a strict grid 4 columns and 3 rows like reference 2. Each sprite should be the same size and fully contained head to toe, both black boots visible, feet grounded on one common baseline within a row. It is ESSENTIAL that feet ALTERNATE and arms swing with the steps in each row: FRAME 1 passing pose with feet close, FRAME 2 long stride left leg fully FORWARD and right leg back, FRAME 3 feet passing under the body opposite, FRAME 4 long stride right leg fully FORWARD left leg BACK. Keep her lifted grace, slight forward lean, red ribbons and white hair streaming behind.
ROW 1 (four frames): walking to the RIGHT. Side-on body and elegant three-quarter profile face like first reference, gaze slightly lowered to right, both violet eyes visible. 
ROW 2 (four frames): walking directly toward viewer, front, calm thoughtful look, alternate left/right feet.
ROW 3 (four frames): walking directly AWAY from viewer, exact rear view, long flowing silver white hair covers back to waist and red ribbon on left side, sword and wave hem visible.
No lighting effects, no cast shadow, no ground, no title, no text, no lines. Leave generous transparent pixels around each sprite. Aspect 3:2.
```

### Still

底稿为 Listening 和 Hush。

```text
Character turnaround and motion. Make an aligned horizontal strip with THREE full-body, STRICT FRONT VIEW pixel sprites on transparent background. It is essential to ROTATE the supplied female character's FACE AND BODY to FACE ABSOLUTELY STRAIGHT FORWARD like the front vector in a model sheet, centered nose, both ears equally visible, both cheeks equally visible, symmetric arms left and right of straight torso. Zero yaw, not three quarter view. Look a bit DOWN toward the floor. All 3 sprites are this exact same frontal face. This must look like an expensive original Asian pixel art game character. 
An adult female xianxia immortal with exquisite ethereal classical beauty. Preserve the memorable emotion of the supplied portrait in a full FRONTAL view. Thoughtful, slightly melancholy and lost in thought, not smiling. Long lowered fine black lashes with thick outer silhouette half veiling the violet eyes, outer corner a little higher, elegant straight brows. Dreamy small slightly parted pink lips. Little vermilion droplet on the forehead and cute jade drop earrings. One curved lock of white bangs frames the temple. Long flowing WHITE HAIR with lilac shadows. Pale celadon crescent hair ring encircling one neat high bun, horizontal bronze hairpin and trailing red silk ribbon. Second reference gives the entire outfit, proportions, flowing robes and accessories. White silk wave-pattern crossed robe, charcoal narrow inner V collar and thin green trim, ample full skirt flows around embroidered black boots. Turquoise sash, brass crescent fastener with red silk cords, sword in dark sheath on viewer's right. Detailed, exquisite human proportions in the same stylized 3.6 heads tall scale as reference 2. Strong crisp pixel linework and deliberate clusters of pixel art. 
Three variants, same scale. In a SINGLE WIDE HORIZONTAL ROW. The FIRST sprite stands facing straight forward, feet a little apart, hands down. SECOND sprite walks, viewer's LEFT boot a very clear step forward, viewer's RIGHT boot behind, opposing hand slightly forward. THIRD sprite has a CLEARLY DIFFERENT stride, viewer's RIGHT boot in front and LEFT BEHIND, hands opposite. Keep all three faces perfectly forward, centrally aligned directly above belt buckle, centered eyes half closed looking down, gentle hair drifting to the left. Closed-mouth serious gentle. All sprites from top of hairpin to bottom of boots with all feet completely exposed, on a common baseline, narrow clear transparent margins separating each figure, nothing cropped. Wide landscape 2.2:1. No scene, text, border, grid, shadows or floor.
```

### Near

底稿为 Listening 和 Hush。

```text
Create a production 2 by 2 grid (two rows, two columns, FOUR sprites in total) of extremely beautiful FRONT VIEW WALK frames for our original adult white-haired woman sword cultivator in a high-end 32 bit period fantasy RPG. Every sprite shows her coming directly toward the viewer. Use the first image as the EXACT FACE AND ATTITUDE MODEL. Look closely at her eyes: she is listening. She has an unforgettable, slightly distant, tranquil expression. Dark long elegant lashes, slightly upturned outer corner. Beautiful narrow almond-shaped lilac eyes, upper eyelids low over the iris, gaze lowered slightly toward viewer's right, relaxed almost straight brows, deliberately small PARTED lips. NO smile, no eye contact. Gentle oval face with full cheeks and a delicate chin. Red single TEARDROP bindi, no cross or stars. Loose bangs in pale lavender threads sweeping over her near eyebrow, framing her cheek. Delicate single jade earring. Keep the subtleties of the original face, visible at game size. NOT a cheerful doll. Head turned 12 degrees toward viewer's RIGHT with a slight tilt like the portrait, both eyes clearly visible. The second reference gives her correct full-body outfit and proportions, especially the LEFTMOST figure, but turn the BODY AND FEET to the FRONT. Hands empty, no lamp, no raised fist. Same full-height adult woman with big detailed head (3.6 heads including bun), flowing silk crossed white wide-sleeved robe with SEA WAVE hem, narrow sea green edging, charcoal gauze lapel, dark teal sash with bronze crescent fastener, red cord, jade pendant. Slender sheathed sword at her hip, black boots. Long loose windswept white hair floating out to viewer's left, a single small high bun with broken jade ring and bronze hairpin, red ribbon streaming left. Beautiful luminous silver hair, premium clean sharp pixel art. Sharp high contrast violet lash clusters on pale skin and hand-placed white highlights in the irises. Preserve fine dark outlines, deliberate shading clusters. No hard black background. 
Perfect 2x2 layout, perfectly separated full bodies. TOP LEFT: idle standing, shoulders relaxed, weight on one leg, one hand near belt, one hanging down. TOP RIGHT: walking toward us with viewer's LEFT boot a full step forward, other leg back, opposite sleeve swinging forward. BOTTOM LEFT: in-between step with knees passing under her hem, shoulders gently lowered, eyes half lidded. BOTTOM RIGHT: walking toward viewer with viewer's RIGHT boot a full step forward, opposite sleeve swinging forward. In ALL FOUR frames keep that same tilted face and half-lidded expression. No scenery, no ground, no shadows, nothing written. Transparent isolated. Portrait 4:5 format. Include the entire hair ornament and both shoes INSIDE the frame in every cell with good clear transparent gutters between them.
```

### Stride

底稿为 Hush。

```text
Make a new 2x2 sprite sheet for this original woman sword cultivator walking gracefully and purposefully toward the RIGHT of the screen. The reference shows standing poses, now we need to clearly see her MID-STRIDE walking to the RIGHT. Keep her EXACT elegant silver-haired face in the same three-quarter view, with BOTH lowered violet eyes visible, listening, gazing down and right, chin dipped, tiny lips parted. Her head must stay like the reference while her FEET face right, NOT toward us. Use exactly the adult proportions and features of the leftmost reference, width of head and torso, precise dark outlines, high-end pixel-art detail. Head including bun about 28 percent of height. Same white robe with wave crests on the flowing hem, dark teal sash and crescent compass, red ribbons and hair swept left. FOUR DIFFERENT frames of a SIDEWAYS WALK to viewer's right in a 2x2 grid. Full body including every shoe and hairpin inside each cell. 
TOP LEFT: mid-step, heel lifting, knees together about to pass through, hands down. TOP RIGHT: LARGE LONG STRIDE, near boot extended far to RIGHT, back boot to far left. Her near white sleeve and arm swing slightly BACKWARDS to left. BOTTOM LEFT: mid-step with the near knee bent and raised, boots close, hands at sides. BOTTOM RIGHT: LONG STRIDE, near boot trailing far LEFT as the far leg advances to RIGHT, near sleeve with hand clearly reaching FORWARDS to RIGHT. Every boot points RIGHT. All arms relaxed and hands empty. Let the wind blow the skirt to the left behind her. NO lantern, absolutely nothing in hands.
Transparent isolations, no shadows, no labeling, no lines, plain transparency. Square 2x2 regular grid of FOUR equally sized full-length sprites, with good transparent gutters and all hair accessories and boots clear of every edge. Make her move RIGHT, preserving that evocative face with both eyes.
```
