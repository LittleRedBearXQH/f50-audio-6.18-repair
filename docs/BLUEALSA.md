# 蓝牙音乐发送

2026-12-09 为 F50 补齐 BlueALSA 4.3.1 A2DP Source。原 BlueZ 5.83 可以配对，但没有本机音频发送端点，连接音箱时报 `a2dp-sink profile connect failed: Protocol not available`。

OpenWrt 25.12.5 已配置的软件源没有 BlueALSA 包。本次取得 Alpine 3.22 / aarch64 的 BlueALSA 和依赖，隔离于 `/opt/f50-bluealsa`；通过显式 musl loader 和 library-path 运行，不替换设备的 BlueZ、系统 libc、GLib 或蜂窝通话 ALSA 库。它通过设备现有 D-Bus / BlueZ 提供蓝牙音乐发送，不使用 FE_ST_A2DP_PCM。

## 来源与校验

- Alpine 官方源：`https://dl-cdn.alpinelinux.org/alpine/v3.22/main` 和 `community`。
- 公钥取自官方 aarch64 minirootfs 3.22.2；rootfs 按官方 SHA-256 文件验证。
- 使用 APK 3.0.9 的跨架构 root 安装，校验索引及软件包签名，禁止运行 aarch64 安装脚本。
- BlueALSA：`bluez-alsa-4.3.1-r0`，管理工具同版本；完整依赖见 `bluetooth/ALPINE-PACKAGES.txt`。
- BlueALSA 源码及 MIT 许可证：<https://github.com/arkq/bluez-alsa/tree/v4.3.1>。
- Alpine 包构建源码与依赖来源：<https://gitlab.alpinelinux.org/alpine/aports/-/tree/3.22-stable>。依赖保留各自 GPL/LGPL/MIT 等许可。
- 官方源下载速度正常，未切换镜像；若需要镜像，只替换源地址，保留签名校验。

## 文件与服务

- `/usr/bin/f50-bt-audio`：独立运行器，支持 bluealsa、bluealsa-cli、aplay、arecord。
- `/etc/init.d/f50-bluealsa`：提供 A2DP Source 启停脚本，procd 监管 BlueALSA；按使用者要求不设开机启动。脚本中的 START=96 只声明启用后的启动顺序，不代表已启用。
- `/etc/dbus-1/system.d/f50-bluealsa.conf`：只授权 root 拥有 BlueALSA 服务名，audio 组访问该服务。
- `/opt/f50-bluealsa/asound.conf`：独立 ALSA 配置；不修改系统默认声卡。
- D-Bus socket 显式指定为设备实际使用的 `/var/run/dbus/system_bus_socket`。
- Alpine 包的状态目录编译为 `/usr/var/lib/bluealsa`，初始化服务负责创建该目录。

```sh
/etc/init.d/f50-bluealsa start
bluetoothctl connect <音箱MAC>
f50-bt-audio bluealsa-cli list-pcms
f50-bt-audio aplay -D bluealsa:DEV=<音箱MAC>,PROFILE=a2dp song.wav
```

内置 aplay 支持 WAV/原始 PCM 等自身可解码格式，不直接解码 MP3。MP3 等格式需要解码器输出 PCM，或使用支持 ALSA 的播放器。以上是命令行音频出口，没有新增网页音乐播放器，也没有把系统默认输出切换到音箱。

## 验证与限制

音箱已配对、已信任、Connected=yes。SBC 和 AAC 测试旋律均正常播放完成；AAC 实测 `Running=true`、44.1 kHz、双声道、S16_LE，播放退出码 0。普通 disconnect / connect 后音频 PCM 再次出现，BlueZ 进程保持运行。未获得用户对蓝牙测试旋律的听感确认，也未进行长时间或整机重启后的蓝牙复验。

热重启 BlueALSA 时曾遇到 BlueZ 5.83 崩溃（procd exit_code=139）。已重新启动原 bluetoothd，恢复音频连接；随后普通设备断开重连通过。没有把该热重启缺陷视为已修复。需要维护服务时，先在空闲时断开音箱，再维护音频服务。

恢复包 `f50-bluealsa-installed-20261209.tar.gz` SHA-256：`c25124df1a801ac7414fd25b727a8a41a77d26866ef4d2b70239f7bd49f747cb`。

恢复包不包含配对密钥、设备状态缓存或测试音频，也不包含开机启动链接。先核对校验和并保存同名自定义文件；使用 root 解压到 `/` 后按需执行 `/etc/init.d/f50-bluealsa start`。本版不执行 enable。实机已执行 disable，并确认服务的开机启动处于关闭状态；disable 不会停止当时正在运行的服务。新安装 D-Bus policy 后需调用 D-Bus ReloadConfig，或安排正常重启；不要为此强制重启有活动会话的系统 D-Bus。

此设置仅针对蓝牙音乐服务；已通过重启验证的蜂窝 DSP 初始化 f50-audio 是独立服务。

卸载时先断开音箱，再 stop/disable f50-bluealsa，按备份恢复相关文件。无需改变蜂窝通话音频服务或内核。
