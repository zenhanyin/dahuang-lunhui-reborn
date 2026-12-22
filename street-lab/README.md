# 穷桑 · 日晷市街

[浏览器试玩](https://zenhanyin.github.io/dahuang-lunhui-reborn/street-lab/) · P0-ART-02 · 单人探索小样

跟着红巾信使从桑下走进市集，寻找观象台，再试着凭记忆找回古桑。推荐使用电脑上的 Chrome 或 Edge，加载后点一下画面。

- WASD 移动，Shift 奔跑。1 / 2 切换 12 米和 9 米视野。
- T 自动登台，B 自动归驿。WASD 接管，P 暂停，R 回到起点。
- V 切换回望，O 打开总览，M 试摆春祭，H 隐藏界面。
- 3 桑下，4 转角，7 街口，5 场心，6 台上。

本次开放街道与观象台，外围建筑仅供观察。欢迎反馈第一次迷路、看不清人物或者觉得建筑重复的位置。

## 本地运行

使用 Godot 4.6.1 标准版导入本目录下的 game/project.godot，按 F5。工程已包含街屋网格和布局数据。

如需浏览器版，请安装匹配的 Web 导出模板。在本目录新建 build/web，执行以下命令。Python 3.10+ 用于启动本机服务，Windows 也可以在导出后双击 Play-Web.cmd。

```sh
godot --headless --path game --import
godot --headless --path game --export-release Web ../build/web/index.html
python -B tests/serve.py --open
```

引擎及第三方许可见 [Godot-LICENSES.txt](Godot-LICENSES.txt)。
