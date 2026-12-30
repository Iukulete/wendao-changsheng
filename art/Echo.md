# 俯首听灯 · 白衣女剑修

## 先看眼神

[这张侧脸](Listening.png)是 0.3.2 确定的白衣造型基准。眼睑微垂，外眼角保留一点弧度，瞳仁落向画面右下。嘴唇微张，像在等那一声响再来。她先被手边的事吸引，读者也会跟着她看过去。保留这段停顿。正脸试稿 Answer 只作对照，游戏不加载。

人物的银白发、玉环发髻、铜簪红结和眉间朱砂在侧影里仍要清楚，袖口海浪与肩上补线体现她在海上生活的痕迹。后续表情和换装沿用这套眉眼、颊线和衣领层次。换新脸之前，把没有动作的一帧和基准图放在同样大小下比较。

## 在游戏中怎样看

- 断桅旁按 E。人物弯腰，提起旧灯，听见远处一声回响。立绘先出现，文字分两拍。“灯芯还是温的……”停一下，再问那一声是从哪里来的。按 F 可提前查看铭文。
- B、C、K、J 打开面板。刚进入时保持原画，切页不触发笑容。眨眼只用[闭眼稿](ListeningBlink.png)中眼睑的部分。点人物或确认制作时，嘴角短暂抬起，随后回到原画。白衣和夜渡使用各自的眼口位置，见[着色器](../view/portrait.gdshader)。
- [俯身图](Reach.png)上行为归潮，下行为夜渡。站定、前倾、触地、起身四帧以脚底对齐，使用同一个直立身高。身高、裁切、手的位置见[衣装表](../view/robes.gd)。灯始终由场景单独绘制。
- [海面](../view/lagoon.gdshader)在听见回应时由青光改为金色。叩灯规则和时间节点由[会话](../core/strand_session.gd)和[首灯参数](../content/first_light.gd)控制。镜头和音效读取同一时钟。测试只在授权远端进行。

## 原创素材生成记录

内置 imagegen 从工程原画出发。除下列四张透明 PNG 外，没有引入外部角色素材。人物参考仅用于讨论神情。

### 俯首听灯

底稿为 ChaoFace.png。

```text
For a Chinese xianxia RPG, draw one new story dialogue cel of our original mid-twenties woman sword cultivator in the supplied image. New pose: a calm intimate head-and-shoulders portrait facing three quarters toward the viewer’s RIGHT. Her chin is lowered, her head tilted just slightly, her open lilac eyes gaze attentively down to the right at a small light beyond the frame. She has just felt something warm in a long-dead lantern. A touch of quiet wonder in her gaze, delicate relaxed gently parted pink lips. A kind, pure, elegant Chinese classical beauty, subtle and alive even when not smiling. Soft oval face, softly full cheeks, narrow but naturally rounded jaw, fine nearly straight dark brows, almond eyes with a gentle outer corner and fine lower lashes, a small graceful defined nose. Very little makeup. Match the supplied anime illustration style EXACTLY: delicate colored lines, gracefully designed cel shadows with lavender-blue bounced light, pearl highlights in silver hair, fresh clean skin. Retain her trademark missing arc celadon compass ring over a small high coiled bun, horizontal bronze hairpin, ONE loose crimson knot and red silk tie, small cinnabar droplet on her forehead, very long silvery WHITE hair blowing toward the left. Open the center part a little to show her brows with two wispy strands on her temples. Same classic white silk crossed robes, thin sea-green trim, smoky gauze lining, subtle mended shoulder seam. Single tiny sea-green teardrop earring. A faint reflection of a golden light from below touches her cheek and collar. No painted light source, no lamp, no hands. Tight bust crop, portrait centered, crown entirely in frame, bottom touches bottom edge, square. One isolated transparent cutout, no background, no particles, no text.
```

### 闭眼浅笑

底稿为 Listening.png。

```text
Please edit this original adult sword cultivator character's portrait for an animation cel. PRECISION ALIGNMENT. Keep every feature in exactly the same position as the supplied image: same transparent canvas, identical head scale and tilt, silhouette, hair strands, costume, lighting, chin and nose. This will be put directly over the existing drawing as an animation frame. Make only the following small expression edits: (1) BOTH eyes are now fully, serenely CLOSED with a fine DOWNWARD bow arc of eyelashes, like a quiet natural blink. Do not raise the brows or change the cheeks. (2) The little mouth now curves into a slightly sweeter tiny closed-lip smile, just a little uplift at the corners, no teeth. Preserve the incredibly precise clean linework and painterly detail of the original. Do not move, redesign, reframe, symmetrize, or alter any other part of the image. Exactly the same transparent background.
```

### 拾灯动作

底稿为 ShouChaoWalk.png 与 WanDengWalk.png。

```text
Production spritesheet for a pixel art role-playing video game. Two supplied references are walk sprites of the same adult swordswoman in two costumes. Create a NEW 4 column by 2 row pixel sprite sheet of picking something up off the ground, facing right in strict SIDE profile in ALL eight frames. Landscape 2:1. Exactly eight isolated full body sprites, equal cells with plenty of transparent gutter. TOP ROW is the heroine in the exact WHITE wave robe from image 1; BOTTOM ROW repeats the IDENTICAL four poses but in the DARK NAVY short cape with a red belt from image 2. Both retain the same long white hair, jade ring bun, bronze pin with red ribbon and the sword. Match reference size ratios and crisp sharp dark pixel outline and classic 4 heads tall pixel art proportions. Maintain consistent size of heads and feet within each row. All the feet line up on a ground line in each row, do not enlarge the crouching sprites. Four frames per row: FIRST, standing upright looking down toward the right; SECOND, half bent at the waist, bending knees and reaching down in front of her, hair falls; THIRD, deep squat on her heels with one knee low, lowered head looking down, reaches one hand out to the right just above the ground in front of her; FOURTH, rising to stand with right arm extended a little forward to the right, closed right fist at waist height as if lifting an invisible handle. Her hands are empty. Do NOT draw any objects in her hand or on the ground (these are rendered separately in game). No scenery, no shadows, no floor, no captions, no lines, transparent background. No touching, missing, cropped or overlapping sprites.
```

### 正脸备选，未接入

底稿为 Listening.png。

```text
Create ONE new full-color anime dialogue portrait for a historical Chinese fantasy RPG. Use the supplied original adult character as a continuity reference for her white hair and specific jade and bronze accessories and white and teal robe, with a new face direction, a very different expression, refined features and quieter styling. She has just heard a tiny knock out on the dark water. She has glanced up with a tiny, very sweet sincere smile of relief, her head held straight and chin very slightly tucked. The gaze feels candid, her eyes are wide open and attentive. Face almost straight front, slightly angled to viewer’s right. Chinese classical natural beauty, a woman in her mid-twenties. Gentle oval face, softly rounded cheekbones and rounded little chin, fine soft natural nearly straight eyebrows clearly visible, a delicate nose. Clear gray-violet almond eyes with a soft, level outer corner, iris visible and beautifully drawn. No raised eye corners, no fox eyes. Natural small closed mouth, unpainted, no makeup, no eyeliner or eyeshadow, no coy expression. Silvery WHITE hair lightly lavender shadowed, parted CLEANLY DOWN THE MIDDLE and swept back in simple wing-like curves revealing her whole forehead and ears. One wispy side lock on each side frames the softer cheeks. A small high knot fastened with the jade hairpin, trailing crimson ribbons move gently LEFT on the breeze. Preserve the tiny red forehead mark. Slender elegant neck and shoulders. Preserve her white crossed-collar hanfu robe and narrow teal trim, very fine gauze lining high across the collarbones, completely covered chest. A small crescent-shaped bronze fastening with a little red thread on one lapel, very small drop earrings. The focus is the face. Subtle cool moonlight edge lighting and a warm glimmer from a tiny lantern below frame. Match the original polished delicate hand-inked character illustration, fine colored linework, carefully shaped clean cel shadows, nuanced color inside the shadows, quiet watercolor textures in the fabric. Restrained and graceful. Half bust with full hair ornament and shoulders in frame, floating hair contained in square frame, bottom edge crops below collarbone. Transparent background, no landscape, no particles, no typography or props.
```
