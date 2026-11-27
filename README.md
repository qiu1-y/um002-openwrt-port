# UM002-2+5G OpenWrt 移植工作区

目标：为中国移动九联 UM002-2+5G（EcoNet EN7528，MT7603 2.4G + MT7663 5G，
128MiB RAM / 128MiB SPI NAND 复旦微 FS35ND01GS1Y2）构建 OpenWrt 测试固件。

## 目录内容

| 文件 | 用途 |
|---|---|
| `en7528.dtsi` / `en7528_jiofiber.dtsi` / `en7528_jiofiber_jcow407.dts` | OpenWrt 主线参考设备树（JCOW407 与本机同 SoC 同 WiFi 芯片） |
| `en7528_unionman_um002.dts` | **UM002 设备树（自写）** |
| `995-v6.18-mtd-spinand-add-Fudan-FS35ND01GS1Y2.patch` | **内核补丁：新增复旦微 0xcd:0xea SPI NAND 支持** |
| `en7528-um002-device.mk` | OpenWrt 设备定义片段（追加到 target/linux/econet/image/en7528.mk） |
| `.github-workflows-build.yml` | GitHub Actions 云端编译工作流（重命名为 .github/workflows/build.yml 后生效） |
| `fmsh.c` / `core.c` / `spinand.h` / `spi.json` | 主线参考源码，写补丁时用 |

## 提交到 GitHub 的仓库结构

```
port/target/linux/econet/dts/en7528_unionman_um002.dts
port/target/linux/econet/image/en7528-um002-device.mk
port/target/linux/econet/patches-6.18/995-v6.18-mtd-spinand-add-Fudan-FS35ND01GS1Y2.patch
.github/workflows/build.yml        <- 即 .github-workflows-build.yml
```

## 编译方式（三选一）

1. **GitHub Actions（推荐，本机无 Linux）**：fork/新建仓库 push 后手动触发，产物 initramfs-kernel.bin 从 artifacts 下载。
2. **PVE 服务器**：开一台 Ubuntu 22.04/24.04 VM，`git clone openwrt` 后按上面步骤放文件，`make download && make -j$(nproc) V=s`，首编约 2~5 小时。
3. 其他任意 Linux 机器同理。

## 硬件事实（全部来自本机串口启动日志 serial_com6.log）

- SoC EN7528 四核 MIPS 1004Kc，内存 128MiB
- PCIe RC0 = MT7603 (2.4G, 2T2R)，RC1 = MT7663 (5G, 2T2R) —— 与 JCOW407 完全一致
- NAND：复旦微 FS35ND01GS1Y2，128MiB，厂商 ID 0xcd:0xea（主线无支持 → 自写补丁）
- BMT pool 81
- 分区表：
  - bootloader 0x0-0x40000
  - romfile 0x40000-0x80000
  - tclinux 0x80000-0x1980000（kernel 0x80000-0x3df12e，rootfs 到 0x12bf12e）
  - tclinux_slave 0x1980000-0x3280000
  - config 0x3280000-0x3480000
  - netmonitor 0x3480000-0x4380000
  - 0x4380000-0x6dc0000 未分区空隙（DTS 里并入 UBI，可白赚 42MB）
  - reservearea 0x6dc0000-0x7000000（WiFi EEPROM 所在，具体偏移待固件 dump）

## 刻意的 TODO（等固件 dump 后补）

- [ ] WiFi EEPROM 在 reservearea 内的偏移（JCOW407 是 5G@0x4b000 / 2.4G@0x1c0000，九联不一定相同）
- [ ] MAC 地址在 bootloader 分区的偏移
- [ ] 状态灯/复位键 GPIO
- [ ] 实际网口数（当前按 lan1-4 全开，多余口无害）

## 测试流程（TFTP 引导 initramfs，不碰 flash，零变砖风险）

1. 编译得到 `openwrt-econet-en7528-unionman_um002-initramfs-kernel.bin`
2. 电脑设静态 IP 192.168.1.2/24，跑 TFTP 服务器（tftpd64），固件放根目录
3. 串口上电，进 boot 命令模式（8 秒窗口内按键；凭据尝试：回车 / telecomadmin+nE7jA%5m / CMCCAdmin+aDm8H%MdA / admin / root）
4. `?` 看命令，找 tftp/load 命令上传固件到 0x80020000
5. `jump 80020000` 引导 —— 任何失败都只是重启回到原系统
6. 成功标志：串口出现 Linux 启动 + OpenWrt shell；再逐步验证网口、WiFi
