# 大荒轮回录 2.0

`godot-3d` 是新版独立开发线。首个 Demo 将在穷桑遗迹验证固定斜俯视角下的叙事探索、空间解谜与跨轮认知。

## 在线试玩

- [最新试玩 · 穷桑 P0-QS-OPT-01-R1](https://zenhanyin.github.io/dahuang-lunhui-reborn/qs-r1/)　南行探访井边家巷，北行穿旧门逛市场，东行进千鸟森。更新人物动作与前景遮挡。[操作与说明](qs-r1/README.md)
- [P0-QS-02 · 穷桑朋友试玩](https://zenhanyin.github.io/dahuang-lunhui-reborn/qs-02/)　从桑下驿出发，到市场听两摊闲聊、登观象台，再到千鸟森。按 H 查看操作。[工程与说明](qs-02/README.md)
- [P0-ART-04 · 扩建日晷市场与千鸟森](https://zenhanyin.github.io/dahuang-lunhui-reborn/market-lab/)　WASD 移动，空格跳跃，C 切换人群，向东穿过鸟纹旗进入千鸟森。[实验工程与操作说明](https://github.com/zenhanyin/dahuang-lunhui-reborn/tree/archive/p0-art-04/market-lab)
- [P0-ART-02 · 穷桑日晷市街](https://zenhanyin.github.io/dahuang-lunhui-reborn/street-lab/)　WASD 移动，Shift 跑，T 自动登台，B 归驿，1 / 2 切换镜头。[实验工程与操作说明](https://github.com/zenhanyin/dahuang-lunhui-reborn/tree/archive/p0-art-02/street-lab)
- [P0-ART-01 · 桑下驿美术验证](https://zenhanyin.github.io/dahuang-lunhui-reborn/art-lab/)　数字键 1–4 切换镜头，5–8 对照风格，T 自动巡游。[实验工程与操作说明](https://github.com/zenhanyin/dahuang-lunhui-reborn/tree/archive/p0-art-01/art-lab)
- [P0-01 · 基础移动与空间探索](https://zenhanyin.github.io/dahuang-lunhui-reborn/)　WASD 移动，Tab 调试，R 重置。

推荐使用桌面版 Chrome 或 Edge。首次加载需下载引擎和场景，进入后点击画面再操作。

推送到 `godot-3d` 时，[GitHub Actions](https://github.com/zenhanyin/dahuang-lunhui-reborn/actions/workflows/pages.yml) 用本次提交构建基础场与两版穷桑试玩，从归档标签 `archive/p0-art-01`、`archive/p0-art-02`、`archive/p0-art-04` 取出对应旧工程。六个入口一起发布，各自的 `version.txt` 记录来源提交。历史分支 `main` 不参与部署。

## 打开工程

用 Godot 4.6.1 标准版导入 [game/project.godot](game/project.godot)，按 F5 启动 P0-01 基础移动与空间探索测试场。建议先独立走一遍，再查看测试路线。

WASD 移动，两键组合斜行。按 Tab 或点击右上角“调试”调整参数，Esc 收起。R 或“重置”回到出生点，保留参数与原场景。刷新页面或重启工程恢复默认值。

## Windows 本地试玩

已解压试玩包或本机已导出时，双击 `Play-Web.cmd`。保持命令窗口开启，在 Chrome 或 Edge 打开 [本机试玩](http://127.0.0.1:8716/)，点击画面后操作。若切出页面，请重新聚焦后再按移动键。只提供本机访问，关闭服务窗口即可停止。

新克隆的仓库不含构建产物。需安装匹配的 Godot 4.6.1 导出模板和 Python 3.10+，在根目录执行以下命令。可用本机 Godot 控制台程序路径代替 godot。

```sh
godot --headless --path game --import
godot --headless --path game --export-release Web ../build/web/index.html
python -B tests/serve.py --open
```

从远端获取新版时，请明确选择分支。

```sh
git clone --branch godot-3d --single-branch https://github.com/zenhanyin/dahuang-lunhui-reborn.git
```

## 协作入口

- [设计范围](docs/DESIGN/scope.md)与[重建决策](docs/DECISIONS/0001-rebuild.md)记录主创已确认的方向。讨论和草案继续在 ChatGPT Space 维护。
- [工程约定](docs/TECH/project.md)说明场景、资源和导出位置。
- [启动检查](docs/TESTS/startup.md)与 [P0-01 验证记录](docs/TESTS/P0-01.md)包含复测方法与数据，后者涉及路线。
- [历史版本索引](docs/ARCHIVE/README.md)指向旧版记录。历史运行时与备份不进入新版工程。
