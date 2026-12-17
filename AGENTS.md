# MathmaGica 开发入口

先读 [当前进度](PRODUCTION_STATUS.md)、[长期设定](PROJECT_KNOWLEDGE.md)、[设计规范](GAME_DEVELOPMENT_BIBLE.md)、[制作流程](PRODUCTION_BIBLE.md)，再看目标模块。原始规则见 [README](README.md)。

默认场景是 demo/Echo.tscn。运行和验证命令见 [试玩说明](demo/README.md)。修改源文件后重建相应 HTML。Echo.gd 中的晶石变换和初始品质也供麦河行纪使用，改动后应验证两份试玩。

每次交付记下版本、复现步骤、实测结果、未验证项目和下一项工作。区分无窗口回归、真实浏览器操作和独立试玩。原型改动归开发分支 demo/imaginary-discovery。

## 工程检查

在仓库根运行 `python3 demo/check.py`。要求 Godot 4、Python 3、Node.js。脚本在临时目录检查路网、Godot 流程、两份仓库版 HTML 与源码的一致性，并在内嵌版运行 Node 回归。脚本不会替你更新成品。按 [试玩说明](demo/README.md) 的 --linked 命令重建变更的章节。涉及共享运算时两份都重建。提交前检查 git diff --check 和文件清单，排除缓存、临时文件、无关资产。浏览器与独立试玩另记。

[王国规划](KINGDOM.md) 单独评审。规划节点只进 demo/kingdom.plan.json。麦河存档使用聚落 ID 和道路名称，改名须考虑迁移。
