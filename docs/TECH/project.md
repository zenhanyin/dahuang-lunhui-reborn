# 工程约定

初始化使用 Godot 4.6.1 标准版和 Compatibility 渲染器，为后续浏览器试玩保留兼容路径。版本与渲染选择可在技术验证后复审。

`game/` 是唯一 Godot 资源根目录。启动场景 `res://main.tscn` 只提供 Node3D 根节点。角色与相机分别放在 `player/` 和 `camera/`，可复用的环境组件放在 `world/`，关卡放在 `levels/`。叙事数据与资源分别放在 `content/`、`assets/`。

后续 Web 导出目标为仓库根目录下的 `build/web/`。仅跟踪空目录占位文件，导出结果、导入缓存和本机凭据不提交。当前未配置发布服务。
