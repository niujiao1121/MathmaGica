# 从源码构建

在仓库根目录运行。默认生成归航夜。选项 --valley、--mill、--discovery 分别生成麦河行纪、风车渡和渡口。使用 Python 3.10 或更高版本。

| 命令 | 输出与用途 |
| --- | --- |
| `python3 demo/web.py --all` | dist/ 下四份独立 HTML。给玩家只发对应章节文件 |
| `python3 demo/web.py --all --linked` | build/ 下四份本地预览及所需图集 |
| `python3 demo/check.py` | 在临时目录重建、校验并测试，不写入 build/ 或 dist/。另需 Godot 4 和 Node.js |

在 Git 仓库内，检查脚本按暂存区内各级 `.gitignore` 检查全部已跟踪路径，排除个人配置、`.git/info/exclude` 和未暂存的规则改动。可运行 `python3 -B demo/test_index.py` 单独验证这些场景。游戏构建和回归仍使用工作区源码。无 Git 元数据的源码包跳过索引检查和相关测试。

Git 不跟踪上述两个目录。开发时修改源码和输入资源，勿手改成品。分发前从干净提交重建，可用 `git rev-parse HEAD` 和 `sha256sum dist/*.html` 记录版本与校验值。历史仓库版可从 [e4ad0c8](https://github.com/niujiao1121/MathmaGica/tree/e4ad0c87943cc02c0890b7772e48ae2a60acdb2c) 整体取回，旧版外链页面需保留同版本 demo 目录。

# 归航夜

这是当前分支的默认试玩章节。构建后用浏览器打开 dist/MathmaGica-Echo.html，也可以用 Godot 4 打开项目运行 demo/Echo.tscn。无需联网。建议横屏。刷新会重新开始。

姐姐今晚第一次领船回家。去风车工坊找小澄，路上遇到麻烦可以先回来问问其他人。

开场去找小澄。木杖只有一个铜座。把右下角的雪盐拖到杖芯旁的铜座上，向右推铜箍试光，再拿起魔杖。也可以直接点左下方的试光按钮。

点击地点移动和交谈。地图上也可以用方向键或 WASD 移动，E 调查。B 打开晶石匣，J 翻开手记，M 切换声音。晶石可以拖动，也可以先点晶石、再点铜座。拖回下方即可卸下。按 F 举杖，再选卷线轴、桥灯、阅读灯或温室转镜。按 B 换晶石，回来后可以继续试。点击空地或按 Esc 收杖。

开发预览的图集随 HTML 复制到 build/demo/，请保留相对路径。离线版已内嵌图集。音效和环境音乐由游戏实时合成。

[设计总结和试玩观察](MathmaGica-Design.md) 包含剧情与解法。给第一次玩的朋友只发 HTML 即可。

在仓库根目录执行以下命令进行回归测试和构建。

```sh
godot --headless --script demo/echo_test.gd
python3 demo/web.py
node demo/echo_web_test.js
```

Echo.gd 同时提供 Godot 逻辑和网页端的可移植代码。echo.in 提供浏览器输入、声音及 Canvas 绘制接口。网页测试通过 Node 的 VM 触发成品的指针和键盘事件，不检查浏览器布局、声音或帧率。

## 麦河行纪

构建后打开 dist/MathmaGica-Valley.html。早市可以跟姐姐坐船去石拱城，也可以直接出发去磨溪镇。试光不会消耗时间。猜不出装法时可以点「找条线索」。进度保存在浏览器的本地存储中，存储不可用时只能在当前页面游玩。

```sh
python3 demo/web.py --valley
node demo/valley/test.js
node demo/valley/branches.js
```

此原型仍由浏览器运行。demo/valley 下的场景、人物对话、路网、存档与界面独立于归航夜。构建时直接取 Echo.gd 的初始品质和 transform 函数。旧存档继续用本地晶片编号，engine.js 的 crystalIds 把它映射到共用编号。归航夜的战后品质奖励只对该章节生效。改动晶石规则后应重建并测试两个试玩。

麦河流域原型的七处聚落和旅途背景分别保存在 demo/valley/scene0.webp 至 scene7.webp。两个试玩共用 demo/art/cast.webp，人物切片坐标见 valley/cast.json。不要手改成品 HTML。

以下两个旧章节在原仓库中保留。

# 风车渡的末班船

本版场景为 Mill.tscn。构建后 dist/MathmaGica-Mill.html 可离线运行。点击地点或使用方向键移动，E 互动，B 展开或收起法杖，M 开关环境声。把晶石从匣中拖到铜座，或先点晶石再点铜座。把杖上的晶石拖回匣中可卸下，拖到另一个座可交换。试光后扣紧铜箍。无存档、无联网记录。

开发者可阅读 [试玩观察说明](PLAYTEST.md)。在根目录执行 `godot --headless --script demo/mill_test.gd` 验证流程，`python3 demo/web.py --mill` 构建网页版。

以下是保留的上一版原型。

# 渡口的灯

在 Godot 4 打开根目录的 project.godot，直接运行 demo/Chapter.tscn。原型地图保留在 game.tscn。也可构建后打开 dist/MathmaGica.html，直接用桌面浏览器打开，无需服务器。横屏操作更方便。

点地点移动，点对话继续。回村可休息。战斗中先选杖孔，再点晶石。守护能挡下一击并恢复生命与魔力。可以撤离、回村或在旧观星台试灯。本章不自动保存。

猎人小屋、无名墓园和渡船工坊可以自由调查。遇到难题时留意脚印、灯火和倒影。连续攻击没有进展时可以直接前往线索地点。试灯过程中调整的配装可带入下一场战斗。

| 快捷键 | 用途 |
|---|---|
| 空格或回车 | 前往目标、继续对话、挥杖 |
| 0 至 4 | 清空杖孔或嵌入晶石 |
| J | 翻开或合上见闻。可固定一篇与另一篇并排阅读 |
| Tab | 切换杖孔 |
| G | 守护 |
| Esc | 撤离或离开试灯 |

## 开发

Chapter.gd 管理本章状态、结算和程序绘制的像素画。PORTABLE 标记下为双端共用的 GDScript 子集。修改后，在仓库根目录运行以下命令。

```sh
godot --headless --script demo/test.gd
python3 demo/web.py --discovery
```

web.py 将本章用到的语法和绘图调用转换到 Canvas 运行，生成根目录的单文件试玩版。转换仅支持当前使用的语法子集。网页外壳还提供合成音效。使用包含简体中文的系统字体。原工程的战斗脚本和场景独立保留。
