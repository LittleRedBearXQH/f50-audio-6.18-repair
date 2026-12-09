# 2026-12-09 验证记录

目标是 ZTE F50，自定义 OpenWrt 25.12.5，内核 `6.18.54-f50audio2`，系统运行于内置存储。以下结果只代表该实机。

| 项目 | 结果 |
| --- | --- |
| 内核包离线结构、vermagic、模块依赖 | 通过，237 个模块；initramfs 包含 26 个模块 |
| 原生 mu300-update boot 安装 | 成功，随后由用户重启进入该内核 |
| 实体声卡 | 注册为 card 1 `sprdphone-sc2730`；card 0 是 Loopback |
| DSP 内存 | DDR32 0xaf700000 / 3 MiB，固件 0xafa00000 / 6 MiB，missing=0 |
| DSP 启动和唤醒 | 日志出现 wake up done；DSP 正常应答场景命令 |
| 双向通话场景 | FE_ST_VOICE 播放与采集均完成 prepare/start/stop |
| 实话测试 1 | 接通后播放旋律、采集 20 秒；播放和采集退出码 0，随后定向挂断 |
| 实话测试 2 | 接通后播放旋律、采集 40 秒；播放和采集退出码 0，随后定向挂断 |
| 人工反馈 | 设备所有者确认听到声音 |
| 40 秒下行数据 | 7,680,000 字节，48 kHz / 双声道 / S16LE；存在明显变化的非静音信号，未转录讲话内容 |
| 固件重新初始化 | 空闲时验证持久化初始化脚本成功，随后采集和关闭成功 |
| 整机重启 | 已完成；S95 自动加载驱动、固件并通过双向场景自检，无需手动初始化 |
| 重启后采集 | 连续 2 秒，384,000 字节，正常退出 |
| 退出资源 | 通话场景、上行、下行 PCM 均回到 closed；通话列表为空 |
| 内核异常 | 检查范围内未发现 panic、Oops、BUG |
| SFTP | 官方 openssh-sftp-server 包已安装，上传和下载成功 |

`manifests/pre-flash-offline-validation.json` 是刷入前产生的历史文件，其中 `runtime_tested=false` 和 `flashed=false` 描述当时阶段；实际安装、通话和重启结果以本记录为准。

后续同日补齐 BlueALSA 并通过 A2DP 连接、播放与普通重连测试，详见 [蓝牙验证](BLUEALSA.md)。尚未验证：蓝牙 HFP/SCO 通话、SIP 端到端、长通话、多路、持续录音和其他型号。DSP 使用固件默认参数，未安装厂商 audio_structure/dsp_vbc/cvs 参数文件。

没有启用自动拨号、自动录音或 voice watcher。原始音频、号码、SIM 身份和原始设备日志不上传。
