# F50 Linux 6.18 音频修复

保存 ZTE F50 / MU300 在自编译 `6.18.54-f50audio2` 内核上的通话音频修复、启动脚本、构建配置和实机验证结果。此仓库是设备适配记录，不是 mu300-linux 或 mu300-audio 官方发布。

2026-12-09 已完成两通授权实话测试：播放测试旋律、分别采集 20 秒和 40 秒声音，播放和采集均正常退出；设备所有者确认听到声音。随后整机重启，实体声卡和 DSP 自动初始化成功，再次启动通话场景、连续采集 2 秒并关闭均通过。

同日补齐 BlueALSA 4.3.1 A2DP Source，已连接蓝牙音箱并完成 SBC / AAC 播放测试、普通断开重连测试。蓝牙集成和热重启限制见 [蓝牙说明](docs/BLUEALSA.md)。

## 修复内容

1. 原系统关闭了 `CONFIG_SOUND`，需要配套内核支持，无法只添加缺少底层依赖的模块。
2. 启用 `CONFIG_SND_DYNAMIC_MINORS=y`、`CONFIG_SND_MAX_CARDS=32`，解决高编号 PCM 与 ALSA 静态 minor 的冲突。
3. 为没有模拟耳机插孔的板子增加可选 `skip_headset=1`，跳过不适用的 GPIO/耳机检测初始化；默认行为不变。
4. 使用匹配当前内核的 vendor DMA 和音频模块。vendor `sprd-dma` 已包含 virt-dma，不再额外加载造成符号冲突的 `virt-dma` 模块。
5. 补齐 ALSA 工具和音频路由。路由默认关闭会使 PCM 打开返回 `EINVAL`。
6. 处理 DSP 固件启动前唤醒失败留下的控制引用：固件启动后先写 `agdsp_access_en=0`，再请求 `1`，完成真实唤醒。
7. 使用独立运行时 `/opt/f50-audio` 和 S95 开机初始化；保留内核日志，不执行 `dmesg -c`。

## 内容

| 目录 | 内容 |
| --- | --- |
| `kernel/` | 实际使用的完整内核配置及相对原配置的差异 |
| `patches/` | codec 可选跳过模拟耳机初始化的补丁 |
| `runtime/rootfs/` | 从通过重启验证的设备提取的实际运行脚本 |
| `build/` | 重建入口、Dockerfile 和当时的构建脚本存档 |
| `upstream-tools/` | 固定版本的 pcmhost、ctlset 源码 |
| `manifests/` | 已构建内核及模块哈希、刷入前离线验证记录 |
| `docs/` | 安装恢复、来源、故障原因和测试范围 |

Release `v0.1.0-f50audio2` 保存已验证的内核包、运行时恢复包及校验和。Git 中不保存二进制、固件、原始 boot 分区备份、通话录音、电话号码或访问凭据。

## 音频端点

| 地址 | 用途 | 已验证 |
| --- | --- | --- |
| `hw:0,0`、`hw:0,1` | 软件 Loopback | 仅枚举 |
| `hw:1,5` | 双向 hostless 通话场景 | 是 |
| `hw:1,16` | 通话下行，48 kHz / 双声道 / S16LE | 是 |
| `hw:1,53` | 通话上行，16 kHz / 单声道 / S16LE | 是 |
| `hw:1,12` | DSP A2DP PCM 场景 | 仅枚举；本次蓝牙播放使用 BlueALSA 用户态通路 |

实体声卡名称为 `sprdphone-sc2730`。声卡编号可能随系统变化；`mu300-voice` 自动发现声卡，其他应用不能直接沿用 `hw:0,...`。

## 使用与构建

安装和回退见 [安装恢复说明](docs/INSTALL.md)，重建入口见 [构建说明](docs/BUILD.md)。使用前核对 [固定来源](UPSTREAM.lock.json) 和 [验收范围](docs/VALIDATION.md)。

仓库不包含 SIP 安装，不自动拨号或录音。当前 SIP 网关源码中的固定 `hw:0,16` / `hw:0,53` 尚未适配此设备的声卡编号。

## 许可证

内核与驱动补丁沿用 GPL-2.0；mu300-audio 用户态脚本和工具沿用其 MIT 许可及作者声明。新增集成脚本和文档使用 MIT。ALSA 与其他组件保留各自许可，详见 [第三方说明](THIRD_PARTY_NOTICES.md)。专有 DSP 固件不包含在仓库或本次 Release 中。
