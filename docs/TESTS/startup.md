# 初始化验收

在仓库根目录执行下列命令。将 godot 替换为本机 Godot 4.6.1 控制台程序路径。

```sh
godot --headless --path game --import
godot --headless --path game --quit-after 2
git status --short
git check-ignore build/web/index.html build/web/index.wasm game/.godot/editor/project_metadata.cfg
```

两次引擎调用均应正常退出，无场景加载错误。提交后工作区应保持干净，最后一条命令应列出全部三个忽略路径。无头启动仅证明工程入口可加载，画面、输入、性能和浏览器兼容性需另行验证。
