# 高质量<免费>交流群

[IPQ技术讨论群](https://qm.qq.com/q/v7nMhzB4oU)

# 高质量<付费>中转站

[Krill-Code](https://www.krill-code.com/register?invite=959NHQCZGT)

# 本地编译器

https://github.com/VIKINGYFY/OWRT-Tools.git

# 自用修改版插件

https://github.com/VIKINGYFY/packages.git

# OpenWRT-CI

官方版：

https://github.com/immortalwrt/immortalwrt.git

自用版：

https://github.com/VIKINGYFY/immortalwrt.git

# U-BOOT

高通版-沉心：

https://github.com/chenxin527/uboot-qsdk12.5-build.git

高通版-小猪：

https://github.com/1980490718/u-boot-2016.git

联发科-全新版：

https://github.com/VIKINGYFY/UBOOT-CI/releases

联发科-官方版：

https://drive.wrt.moe/uboot/mediatek

# 固件简要说明

固件每天早上5点自动编译。

固件信息里的时间为编译开始的时间，方便核对上游源码提交时间。

MEDIATEK系列、QUALCOMMAX系列、ROCKCHIP系列、X86系列。

# 目录简要说明

workflows——自定义CI配置

Scripts——自定义脚本

Config——自定义配置

## BE10000 的 honk 支持

`QCB-ALL` 的 `IPQ95XX` 配置默认包含 [QiuSimons/luci-app-honk](https://github.com/QiuSimons/luci-app-honk) 的 honk 核心、LuCI 界面和 Doona 面板。

构建时从上游 `master` 分支引入软件包，按其 Makefile 锁定的版本准备 Rust、Zig 和 bpf-linker，并交叉编译 aarch64 静态核心。固件启用本机内核 BTF、cgroup BPF、网络命名空间和接收追踪支持，无需外置 `vmlinux-btf` 包。工具链版本和核心信息保存在 CI 的 `build-reports` 附件中。

可手动运行 `QCB-ALL`，勾选 `TEST` 仅生成并检查配置；不勾选则编译固件和 honk 核心。首次使用需在 LuCI 中填写节点或订阅并启用服务，主配置位于 `/etc/honk/config.dae`，节点与订阅位于 `/etc/honk/config.d/node.dae`。

## Star History

<a href="https://www.star-history.com/?repos=vikingyfy%2Fopenwrt-ci&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&legend=top-left" />
 </picture>
</a>
