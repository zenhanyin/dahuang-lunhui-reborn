# 穷桑 · 日晷市场与千鸟森

[直接试玩](https://zenhanyin.github.io/dahuang-lunhui-reborn/market-lab/) · P0-ART-04 · 单人探索样片

从桑下驿出发，沿主街走到市场。找找鱼摊和陶摊，登上日晷台，再沿台阶前方的路向右穿过鸟纹旗，去千鸟森看看溪畔的古树。回程向左穿过同一组旗帜。

推荐电脑上的 Chrome 或 Edge。首次加载请稍候，进入后点一下画面。市集中的人是静态占位，尚无对话或音效。

| 按键 | 用途 |
| --- | --- |
| WASD / Shift / 空格 | 移动、奔跑、平地跳跃 |
| 1 / 2 | 12 米与 9 米视野 |
| C | 街市 18 人、集会 18 人、空场 |
| 0 | 市场全景对照，按移动键继续 |
| V / O / M | 回望、总览、春祭 |
| T / B | 从桑下自动登台、从台上归驿 |
| R / H / P | 回到桑下、隐藏界面、暂停 |

自动演示和数字键 0、3 至 9 会直接切回市街。想自己探索时只用移动键就能往返。欢迎反馈第一次走错路、看不清角色或被人群挡住的位置。

## 本地运行

用 Godot 4.6.1 标准版导入本目录下 game/project.godot，按 F5 运行。已包含运行用网格和摆放数据。网页界面只在 Web 版显示。

如需浏览器试玩，安装对应 Web 模板，创建 build/web 目录，再在本目录运行以下命令。Windows 导出后也可双击 Play-Web.cmd，需 Python 3.10 或更新版本。

```sh
godot --headless --path game --import
godot --headless --path game --export-release Web ../build/web/index.html
python -B tests/serve.py --open
```

引擎及第三方许可见 [Godot-LICENSES.txt](Godot-LICENSES.txt)。
