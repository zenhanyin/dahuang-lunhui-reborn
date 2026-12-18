# 大荒轮回录 2.0

`godot-3d` 是新版独立开发线。首个 Demo 将在穷桑遗迹验证固定斜俯视角下的叙事探索、空间解谜与跨轮认知。

## 打开工程

用 Godot 4.6.1 标准版导入 [game/project.godot](game/project.godot)。按 F5 启动。目前只有一个空的 Node3D 根节点，空白窗口符合本阶段预期。

从远端获取新版时，请明确选择分支。

```sh
git clone --branch godot-3d --single-branch https://github.com/zenhanyin/dahuang-lunhui-reborn.git
```

## 协作入口

- [设计范围](docs/DESIGN/scope.md)与[重建决策](docs/DECISIONS/0001-rebuild.md)记录主创已确认的方向。讨论和草案继续在 ChatGPT Space 维护。
- [工程约定](docs/TECH/project.md)说明场景、资源和导出位置。
- [启动检查](docs/TESTS/startup.md)给出基线验收方法。自动化测试保存在 `tests/`。
- [历史版本索引](docs/ARCHIVE/README.md)指向旧版记录。历史运行时与备份不进入新版工程。
