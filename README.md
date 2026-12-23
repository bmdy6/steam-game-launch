# Steam Game Launch · 在 Mac 上玩 Windows Steam 游戏

对 Agent 说「帮我在 Mac 上打开《酒鬼女神的酒诡》，以后让我能双击启动」。技能会核对游戏、复用已有环境、跟踪下载、检查实际画面，并按需创建独立启动器。无需性能打分。

## 安装 · Install

已有 Git 和 Codex 时，在终端运行这一行，重新打开会话。其他支持 Agent Skills 的工具可以将仓库放入对应的技能目录。

```sh
git clone https://github.com/bmdy6/steam-game-launch.git "${CODEX_HOME:-$HOME/.codex}/skills/steam-game-launch"
```

需要 Mac Steam 登录并拥有游戏。Windows 独立下载模式需要先按 [Proton-ish](https://github.com/MagnusPladsen/Proton-ish) 的指引配置 Highball。脚本使用 macOS 自带 Bash，创建快捷方式还需要 osacompile 和 codesign。技能不含游戏、账号、运行库或兼容层。首次安装可能需要你确认下载或处理许可弹窗。

## 实例 · Example

在技能目录执行。已下载的游戏可跳过 console 步骤。若尚未安装，将第二行打印的命令输入 Steam 控制台，看到对应 Depot download complete 后再继续。

```sh
scripts/play.sh inspect
scripts/play.sh console 4150720 4150721
scripts/play.sh check 4150720 4150721 PUKEY_GODDESS_SHOT_TRICK.exe
scripts/shortcut.sh 4150720 4150721 PUKEY_GODDESS_SHOT_TRICK.exe '酒鬼女神的酒诡'
open "$HOME/Applications/酒鬼女神的酒诡.app"
```

实测该游戏首次需要 Visual C++ x64，安装后到达中文主菜单。未测试完整流程或帧率。快捷方式保存在用户的 Applications，日志在 ~/Library/Logs/steam-game-4150720.log。手动下载的文件可能不会自动更新，更新前先保存退出并备份存档。其他游戏请重新核对 AppID、DepotID 和文件名，勿照搬示例。

## English

Clone with the command above, restart your agent and ask “Launch my Steam game on Mac and make a shortcut.” Sign in to Mac Steam yourself. For Windows depot launches configure Proton-ish with Highball first. The skill uses Steam's own console and an isolated compatibility directory per AppID. Paste the printed download command into Steam if your agent cannot control the console. Wait for completion before creating the shortcut.

For a terminal launch use `scripts/play.sh play APP DEPOT EXE`. See [SKILL.md](SKILL.md) for local copies and troubleshooting. The helper targets one Highball runner, the default Mac Steam paths and a single self-contained game depot. Prefer Steam-managed installation for other layouts. Manual depots may need manual updates. Compatibility, cloud saves and achievements are not guaranteed. No purchases, DRM workarounds or hardware score thresholds.

MIT covers this repository's code and documentation only.
