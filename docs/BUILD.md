# 重建

已测试包由 Linux 6.18.54、固定 mu300-linux 提交、固定 mu300-audio 提交和 `kernel/config-6.18.54-f50audio2` 构成。后者保留了当时完整配置，不依赖原设备再次导出配置。

在 Linux + Docker 上，从空的工作目录执行：

```sh
export http_proxy=http://192.168.14.242:7897
export https_proxy=http://192.168.14.242:7897
export F50_WORKDIR=/vol1/1000/docker/temp/f50-audio-rebuild
bash build/rebuild.sh
```

国外下载使用上述代理，Docker 中的内核与模块编译阶段使用 `--network none`。内核和参考发布包固定 SHA-256，Git 源码固定完整提交 ID。脚本只生成包，不安装内核、不重启、不拨号。

构建链：应用 mu300-linux port 与通用/6.18 补丁 → 完整配置构建 Image 与 in-tree 模块 → 重建配套 vendor 模块 → 应用 skip_headset 补丁并构建音频模块 → 使用上游工具封装 Image 与 generic ramdisk → 校验 vermagic、initramfs 模块和容器支持 → 打包。

原构建环境为 Ubuntu 26.04、GCC 15.2 cross、binutils 2.46。Dockerfile 中发行版软件包版本没有全部锁定，因此重建入口保留相同源码和配置的配方，**不承诺逐字节复现**。本次整理只检查脚本语法、补丁可应用性和现有包校验，未再次完整编译内核。

`build/historical/` 保存当时实际使用的脚本，包含失败候选和两阶段配置演进，便于追溯。除重建入口调用的两个 vendor/package 阶段外，不直接执行存档脚本：部分包含当时的 NAS 绝对路径。v1 缺少 SND_DYNAMIC_MINORS，不应用作最终版本。

`build/rebuild.sh` 应使用全新的工作目录；若需要从头构建，选择另一个明确路径，不覆盖已有编译现场。增量 vendor 拷贝不保证幂等。

## 用户态工具

`upstream-tools/pcmhost/pcmhost.c` 与 `upstream-tools/ctlset/ctlset.c` 来自锁定的 mu300-audio 提交。具备 cross libc 开发头文件的环境可使用：

```sh
aarch64-linux-gnu-gcc -O2 -static upstream-tools/pcmhost/pcmhost.c -o pcmhost
aarch64-linux-gnu-gcc -O2 -static upstream-tools/ctlset/ctlset.c -o ctlset
```

当时工具使用带交叉 libc 头文件的 Debian 13 / GCC 14 容器编译；内核构建镜像没有这些头文件。Release 恢复包保存了已测试的两个工具。

运行时 ALSA 工具来自固定 OpenWrt 25.12.5 软件源，先验证 packages.adb 签名，再由 APK 按索引获取。原包没有独立签名，不能把独立 `apk verify` 的 UNTRUSTED 直接当成下载损坏。由于当前内核不由标准 kmod-sound-core 包描述，工具隔离于 `/opt/f50-audio`，不安装不同版本的标准内核模块。

## 后续修改

安装中的 `runtime/rootfs/` 是实机提取快照，保留上游历史注释；历史注释不覆盖本仓库的实际验收记录。DSP 启动统一通过 `/usr/bin/mu300-audio-env mu300-audio-dsp start` 进入本次修复的初始化程序。

内核、模块、用户态恢复包需要分别验证。真实电话和录音只在另行获得号码及目的授权后进行；仓库不包含自动电话测试入口。
