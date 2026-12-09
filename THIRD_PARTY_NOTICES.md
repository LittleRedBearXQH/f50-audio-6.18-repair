# 第三方来源与许可

- Linux 6.18.54：Linux 内核作者，GPL-2.0，源代码与 SHA-256 固定于 UPSTREAM.lock.json。
- mu300-linux：kanoqwq 和原项目贡献者；使用固定提交中的 port、patches、vendor modules、boot 打包工具及模块顺序。各文件原许可和声明保持有效。
- mu300-audio：dikeckaan、kano / Enceka、Unisoc 及原项目贡献者。用户态脚本、pcmhost 和 ctlset 使用 MIT；驱动及其修改使用 GPL-2.0。完整上游说明见 licenses/mu300-audio-LICENSE。
- ALSA lib 1.2.11：ALSA 项目作者，LGPL-2.1-or-later；运行时恢复包包含其二进制和配置。源代码：https://www.alsa-project.org/files/pub/lib/alsa-lib-1.2.11.tar.bz2。
- ALSA utils 1.2.11：ALSA 项目作者，GPL-2.0-or-later；运行时恢复包包含 amixer/aplay/arecord。源代码：https://www.alsa-project.org/files/pub/utils/alsa-utils-1.2.11.tar.bz2。
- BusyBox、logdw 由固定版本 mu300-linux 发布包取得，仅用于原生 ramdisk 打包，保留各自许可和来源。确切发布包校验和见锁定文件。
- 专有 AGDSP 固件和厂商参数属于其权利人，不包含在 Git 或本次 Release 附件中。

本仓库新增集成脚本和文档使用 MIT。不能将整个内核、驱动、运行时二进制或专有固件统称为 MIT。
