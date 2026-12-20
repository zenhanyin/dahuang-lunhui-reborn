# 桑下驿 · P0-ART-01 尺度与风格小样

[直接试玩桑下驿](https://zenhanyin.github.io/dahuang-lunhui-reborn/art-lab/) · [对照 P0-01 空间探索](https://zenhanyin.github.io/dahuang-lunhui-reborn/)

独立 Godot 4.6.1 工程。主场景为 game/art_01.tscn。只验证男性 V0.3 的分件比例样模、视野、材质与平地模拟跳跃。浏览器点击画面后按 T 巡游，下表列出全部操作。

## Windows 本地试玩

完整解压 Web 包。安装 Python 3.10+ 的 Windows 电脑双击 Play-Web.cmd，保持命令窗口开启。也可在包根目录运行 python -B tests/serve.py，打开窗口中显示的本机地址。每次启动自动选择空闲端口。使用 Chrome 或 Edge，点击画面后操作。关闭服务窗口即可停止。浏览器界面使用系统字体，原生编辑器下只提供快捷键。

| 按键 | 操作 |
|---|---|
| WASD / Shift | 移动 / 按住跑 |
| 空格 | 广场平地试跳，仅改变姿态与视觉高度 |
| 1 / 2 / 3 / 4 | 视野高度 17.5 / 12 / 9 / 7 米，固定正交俯角 48° |
| 5 / 6 / 7 / 8 | A / 加 B 形体 / 加 C 设色 / 同时加入 |
| T / P | 从起点巡游约 13 秒 / 暂停或继续 |
| H / F | 切换 Web 界面 / 静止时转身面向镜头 |
| R | 重置站位和动作，保留视野与风格 |

先按 T 看一圈，再选其他视野重复。经过树下或石阶时按 P，在同一画面切换 5–8。树下使用局部颗粒裁切，阶面移动用简化高度函数。发扣、面纹、羽纹在远景会损失细节。小院外沿、树根与摊位采用近似边界，无室内区域。

## 从源码构建

在 art-lab 目录下运行。网格由纯 Python 确定性生成，village.bin 是运行资源。发布包无须再运行 shapes.py。Godot 导出需同版本标准 Web 模板。将 Godot 许可与试玩包一起分发。

```sh
python shapes.py
godot --headless --path game --import
godot --headless --path game --export-release Web ../build/web/index.html
python -B tests/serve.py --open
```

手动复核可在浏览器控制台查看 LAB_READY、CHECK 和 TOUR_END。三处检查点为树下、台阶顶部与试跳。每次切换视野后按 T，确认第一处约 (-3.625, 0, -2.708)，第二处约 (0, 0.9, -4.68)，末处约 (2.375, 0, 3.25) 且 jump 大于零。性能日志为引擎帧间隔，不能代替显示器呈现时间。
