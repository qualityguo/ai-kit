---
description: debug-port 调试助手全局约定：取调试界面地址(gui_url)、操作调试机、串口与板子
alwaysApply: true
enabled: true
---

# debug-port 调试助手（全局约定）

本机装有 debug-port 调试助手，其 MCP 服务名为 `debug-port`，
在任何工作目录的会话里都可用。它有共享界面：人和 AI 看的是同一块屏幕，
页面 id 形如 `gui:0`。

## 要网页地址时

1. 调 MCP 工具 `transport_list`（无参数），取返回 JSON 的 `gui_url`，原样给用户
   （令牌在 `#` 片段里，可直接打开）。
   在 Code Mode / `execute` 里调用时写完整表达式 `tools["debug-port"].transport_list({})`
   ——服务名带连字符，**必须用方括号**，写成 `tools.debug_port.*` 会报未知工具。
2. 不要扫端口、不要手读 `/run/user/1000/debug-port/instance.json` 拼地址、
   不要提 Vite 的 5199。
3. 只有 MCP 不可用时才运行 `/home/ghq/debug-port/scripts/debug-open`；
   仍失败就说“没有活着的实例”，并给出 `debug-port serve`。

## 操作调试机时

- 先 `transport_list` 找 `gui:` 页面、串口和 `board_info.json` 里的板子，
  再 `transport_open` 打开连接。工具全名统一写作 `tools["debug-port"].<工具名>`。
- 发命令用 `send_and_wait`（带 `intent`）；优先拆成多条，别连写 `&&`/`;`。
- `send` 类工具会等人审批；被拒或超时不要原样重发，先向用户说明意图。
- 看输出用 `recv`（增量）或 `screen`（全屏/交互程序）；留证据用 `log_export`。
- 断连接留页面用 `transport_close`；连标签一起删用 `gui_close_page`
  （删后 `gui:` 序号会前移，重新 `transport_list`）。

## 不要

- 不要在对话里明文传 SSH 密码，优先用 `board_info.json`。
- 不要把 `gui_url` 里的端口/令牌写死进文档或脚本——每次启动都会变。
