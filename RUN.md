# 运行与验证

开发及复核环境为 Windows x64、Godot 4.4.1 Standard、GDScript、GL Compatibility、60 Hz 物理步。像素图像为 640×360，等比显示到 1280×720 的逻辑视口。图形版需要系统可用的兼容图形驱动，命令行测试使用无窗口模式。游戏本身只需安装 Godot。独立复核与自动拆包使用 Python 3.10 以上版本的标准库。运行无需账号、联网、第三方插件或下载素材。

## 两份工程

- 使用根目录的 project.godot 启动参考成品。可从编辑器启动，或切到该目录运行 `godot --path .`。
- 自动分发可运行 `python -B split.py ../StormfoldStarter`。输出目录名可更改。为保护现有文件，脚本仅在项目外新建目录。导入新目录中的 project.godot，运行即出现 POSE BOOK。
- 手工分发时复制 brief.md、LICENSE.md 和 starter 目录到新目录。把新目录中的 starter/kit.godot 移到其上级并改名为 project.godot。目标根目录共 3 个文件，starter 下共 6 个文件。答题者可查看八种姿态并单步试播。
- 启动成品走 arena.tscn → stage.gd → flow.gd → clash.gd。场景合成及交互提示在 lantern.gd，音效在 rain.gd。所有路径使用项目内相对位置。中文为题面和验收文档，游戏使用英文字形与按键提示，见 [操作索引](README.md)。

## 独立复测

将以下命令中的 godot 换成已安装的 Godot 4.4.1 可执行文件路径。Windows 可选带 console 后缀的版本，以便直接读日志。命令从项目根目录运行。先创建一个可写的空目录 ../StormfoldRun，确保输出和随包证据分开。以下命令在 PowerShell 的路径含空格时，给可执行文件路径加双引号并在前面加调用运算符 &。

```text
godot --headless --path . --quit-after 8
godot --headless --path . --script res://review/verify.gd -- ../StormfoldRun
python -B review/referee.py ../StormfoldRun/replay.csv
godot --headless --path . --script res://review/trace.gd
godot --headless --path . --script res://review/rig.gd -- ../StormfoldRun
```

1. 首条应正常退出，能加载场景及本地依赖。对起始包可把路径换成 ../StormfoldStarter 再执行首条。
2. 第二条从按键、触控、鼠标事件和固定步操作重走菜单、练习、对战、失焦、回放与接手。控制台应有 `failures 0` 和 `RESULT PASS | STORMFOLD | 3734 ticks | 23 plates | 34 input streams`。输出为新 replay.csv 和 23 张 PNG。无窗口画面来自与实际显示共用的合成函数，采集时没有操作系统的标题栏。
3. 第三条只读 CSV，从双方按键重建整数位移、进攻、格挡、冻帧和结果。正常日志显示 68 次接触和 `12 faults rejected`。脚本会在内存里逐次改动原表的副本并还原，测试位置、血量、输入、资源和结算错值能否被发现。复算使用记录中的双方输入，对手策略由 Godot 端重放检查。只复核随包记录可运行 `python -B review/referee.py`。
4. 第四条逐像素比较 借雨训练中连续 125 个战斗步的双人直接绘制与分层合成。应见 `atlas 125 matching layers`。日志末的耗时随运行环境变化。
5. 第五条应见 `PASS | JOINTS`。脚本重新执行五组输入、往返移步、起跳和四种演示。在 4,030 个角色姿态中对照命中点、格挡前缘、四肢长度和停顿状态。输出目录中的 bones.csv 使用逻辑像素。foot1、foot2 是世界横坐标，height1、height2 为相对脚底的抬高量。shoulder 到 hit 的各组坐标以角色为原点，朝前和朝下为正。drift 只统计 GAIT 匀步中同一只脚连续落地的 63 对样本，hits 对应这里的 45 次出招接触。前述 68 次接触属于不同的验证轨迹。
6. 手动复核时依照 [Agent 表](review/AGENT.md) 打分。启动与判定使用结构化记录，视觉辨识和操作可用性由试玩再确认。

## 输出字段

帧序从 1 开始，进入对战前的准备倒数单独处理。角色动作年龄由 0 起，出招当次为 0，表内 age_a、age_b 为更新后的年龄。帧号包含打击停顿，live 只数有效战斗更新，clock 初始 2700，freeze 是下一次更新前剩余停顿量。训练降速只增加两次逻辑更新之间的显示时长。

| 列 | 含义 |
|---|---|
| run、tier、round、frame | 轨迹名、对手档位、局号、局内步号 |
| a、b | 双方按键位。向左 1、向右 2、跳 4、点刺 8、横扫 16、张伞 32、涌潮 64。组合相加 |
| ax、ay、ah、ar、ad、act_a、age_a | 月狐横坐标、脚底离地高度、生命、防护、雨滴、姿态和动作年龄。首字母 b 或后缀 _b 对应鹭客 |
| event | NONE 或出招方、动作、结果、实扣生命、实扣防护，横线分隔。同时命中用加号连接 |
| victor、end | −2 表示未分局胜负，−1 为平局，0 为月狐胜，1 为鹭客胜。PLAY、K.O.、TIME 对应进行中、击倒和到时。专项训练独立记录达标状态 |

| 轨迹 | 步数 | 复验重点 |
|---|---:|---|
| L11 至 L23 | 每组 43 | 按 L 起始帧从 11 移到 23，15 至 19 借雨，之前架挡，之后受击 |
| W01 至 W13 | 每组 43 | 按 W 帧从 1 移到 13，2 至 12 越过，1 在第 22 帧被扫中，13 在第 19 帧被击中 |
| A1 与 A2 | 324、383 | 入门演示两局获胜 |
| B1 与 B2 | 344、452 | 进阶演示两局获胜，剩余生命 91、60 |
| C1、D1 | 125、66 | 借两滴雨再命中涌潮，连续横扫击破持续架伞 |
| E1 与 E2 | 488、434 | 入门全程无输入，月狐两局被击倒 |

出现失败时，先看错误中的轨迹、帧号和列名。位置错误查看 clash.gd 的移动与分离，资源错误查看同一文件的出招与结算，回放分歧检查 flow.gd 的 tape。素材册若打开成品菜单，检查当前导入的工程名和 run/main_scene。启用音频播放的环境可用 M 实测静音，命令行检查的是短音效缓冲区、格式和开关。
