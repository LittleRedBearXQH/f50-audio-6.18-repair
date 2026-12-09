# 安装与恢复

本次 Release 对应自编译 `6.18.54-f50audio2` 和本仓库的完整配置。不能把这些模块装进另一个仅版本名称相同的内核。

## 已验证内核包

文件：`mu300-kernel-6.18.54-f50audio2-f50.tar.gz`。

SHA-256：`1491b1c1416d87754c15584866b37ca8775c641ba715ee09d37dd8de1ce88dd2`。

此包通过设备已有的原生更新器安装，不是整盘镜像，也不是直接 dd 到固定分区的 boot.img：

```sh
MU300_KERNEL_BUNDLE=/tmp/mu300-kernel-6.18.54-f50audio2-f50.tar.gz \
MU300_RELEASE=local-f50audio2-20261209 \
/opt/mu300/bin/mu300-update boot
```

上述操作会更新启动内核，需先准备可用备份、确认当前系统的分区和更新器语义，并结束活动通话。不要硬编码历史分区号。安装不会自动代替人工执行重启。

## 运行时恢复包

文件：`f50-audio-runtime-6.18.54-f50audio2.tar.gz`。

SHA-256：`08a1e71f068e9375089528c3e52d5359f6aa68f7c244273a00a5be8b6f889e8d`。

包含独立 ALSA 库与工具、pcmhost/ctlset、设备脚本和初始化服务；不包含内核模块或专有 DSP 固件。执行前核对包的校验和，保存目标路径中已有的自定义文件。该包是本机恢复材料，不是通用 OpenWrt 软件包。

```sh
test "$(uname -r)" = 6.18.54-f50audio2 || exit 1
/opt/mu300/bin/mu300-at 'AT+CLCC'  # 确认 OK 且没有 +CLCC 通话行
tar -xzf /tmp/f50-audio-runtime-6.18.54-f50audio2.tar.gz -C /
/etc/init.d/f50-audio enable
/etc/init.d/f50-audio start
```

DSP 固件须由使用者单独提供：放置于 `/lib/firmware/agdsp.bin`，大小 6,291,456 字节，SHA-256 必须等于 `UPSTREAM.lock.json` 中的值。来源和许可边界见该文件；本仓库不授予固件再分发许可。

## 常用操作

```sh
/usr/bin/mu300-audio-env mu300-audio-dsp start
/usr/bin/mu300-audio-env mu300-voice audio start dsp
/usr/bin/mu300-audio-env mu300-voice audio stop
cat /run/f50-audio/scene-probe.log
```

`audio start` 只建立通话音频场景，不拨号；`audio stop` 关闭场景并恢复混音器。脚本保护活动通话，初始化标记位于 `/run/f50-audio/dsp-ready`，重启后自然清除。同次启动重复 start 不重写固件。空闲 DSP 状态 `7 7 0` 是正常省电，不能据此断言固件未运行。

## 回退

原生内核更新器保存上一版本启动材料；按设备当前更新器提供的恢复方式及使用者的备份回退。安装第二版后，上一版可能已经是未修复 minor 冲突的 f50audio1，不等于最初系统。不要仅凭 prev.* 名称选择原版。

运行时停止和禁用：空闲时执行 `/etc/init.d/f50-audio stop` 和 `/etc/init.d/f50-audio disable`，然后按备份恢复相应文件。禁用服务不会卸载已经常驻的内核模块，也不会自动删除固件。若需要回退模块，使用对应内核包并重新启动。
