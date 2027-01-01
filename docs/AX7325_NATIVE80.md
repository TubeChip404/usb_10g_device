# AX7325 移植、调试与版本对照

[项目首页](../README.md) · [设计规格](SPEC.md) · [单向实测](STREAM.md) · [历史回环实测](VERIFICATION.md)

## 版本对照

两版都使用原生 80 位 GTX 接口、独立的 TX/RX MMCM 和 125 MHz 系统时钟。区别在 Gen 2 的 Bulk 有效负载路径，不是 GTX 线速。比较使用 AX7325、WinUSB、1 MiB 请求、队列深度 8、每方向 2 GiB，均开启完整校验。

| 配置 | 每方向 MB/s | 总耗时 | 生产 WNS / WHS |
|---|---:|---:|---:|
| 32 位基线 | 365.68 | 5.873 s | +0.416 / +0.063 ns |
| 64 位默认 | 634.39 | 3.385 s | +0.686 / +0.034 ns |

[逐轮记录](results/winusb.txt)。`WIDE_BULK=0` 可重新构建单字模式，但不保证复现旧构建的二进制哈希。生产版单文件基于 `usb3_ila_stub.sv`，诊断版改用 `usb3_ila_debug.sv` 和 Vivado 生成的 ILA/VIO IP，不能同时编译两种定义。

## 加载和监控

建议先使用 Vivado Hardware Manager 手动选择目标。自动化脚本要求显式设置目标线缆序列号，避免误选同型号板卡。下列命令在 Vivado 命令环境中从源码根目录执行，先生成对应镜像。`program` 会重新配置 FPGA；`attach` 不重新下载，要求与当前网表匹配的探针文件。不要在正常传输期间执行编程或 DRP 扫描。

```powershell
$env:AX7325_JTAG_SERIAL = '替换为 Hardware Manager 中的线缆序列号'
# 仅加载生产版到配置 RAM
vivado -mode batch -source scripts/program_ax7325.tcl
# 以下命令针对独立构建的诊断版，先编程并观察，再附加观察
vivado -mode batch -source scripts/watch_idle.tcl -tclargs 60 program
vivado -mode batch -source scripts/watch_idle.tcl -tclargs 300 attach
```

生产脚本读取 `sim/vivado_xc7k/usb_10g_device_xc7k.bit`。监控脚本默认读取 `sim/vivado_ila_xc7k/usb_10g_device_xc7k_ila.bit` 与同名 `.ltx`。本次单向固件包不含调试版或探针；请从源码单独构建调试镜像。旧版 `idle_debug` 镜像和配套探针需要一起放到 `sim/vivado_ila_xc7k/`，监控时显式指定镜像名：`-tclargs 300 attach idle_debug`。`bulk` 模式会重新下载并运行回环主机程序，此时首个参数单位为每方向 MB。

## 如何读 VIO 与 ILA

`dbg_ctrl[31:28]` 选择 VIO 页，查看状态时低 28 位全为 0。使用 [监控脚本](../scripts/watch_idle.tcl) 可按页读出并将控制字恢复为 0。计数器为 8 位饱和计数，达到 255 后不能继续用于精确计数。

| 页 | 说明 |
|---|---|
| `0` | 实时状态：bit 31 PHY ready、30 Gen 2、29 U0、28:24 LTSSM，低位为 DRP 完成次数和读回值 |
| `1` | 高至低四字节：配置次数、U3 次数、复位次数、Recovery 次数 |
| `2` | 高至低四字节：本地请求、对端 TS1、其它 Recovery、U0 块对齐丢失 |
| `3/4` | 第一次配置后复位的冻结历史，低 32 位 / 高 28 位，每个状态占 5 位 |
| `5` | 冻结事件标志、当前事件标志、顶层低 16 位状态 |
| `6/7` | 最近 12 个 LTSSM 状态，低位为最新状态 |
| `8` | `dbg_phy[47:32]` 与 `dbg_phy[15:0]` |
| `F` | 清监控历史和计数，不清应用数据；随后切回 `0` |

常见状态码：`6` U0，`7` Recovery.Active，`8` Recovery.Configuration，`9` Recovery.Idle，`10` eSS.Inactive，`13` U3，`18` Warm Reset。宽模式 Gen 2 的系统 ILA `dbg_top[63:62]` 分别表示 TX 高字已握手和 RX 高字有效。实际抓取的 8,192 拍窗口中，RX 有 27 个、TX 有 25 个完整的 128 拍连续区间，另有 1,653 拍双向同时传输高字。

## 已修复路径及剩余问题

- 硬件重放中 `hseq=6` 的 DW2 从 `08000000` 变为 `08000020`，线上 CRC16 为 `A39C`，本地计算为 `6C4A`。旧实现等待 `LRTY` 时仍检查已在途的 `hseq=7`，导致额外 Recovery。修订后等 `LRTY` 再接受重传，仍检测正常状态下的真实跳号。见[重放测试](../tb/tb_usb3_header_retry.sv)。
- 旧版 32 位诊断镜像在五分钟静置中曾出现 `U0 → Recovery.Active → eSS.Inactive`，Windows 记录移除。失败窗口内无 U3 记录，末段电气空闲且未收到 TS1/TS2，不能由此直接断定故障始于主机、线缆、CDR 或 RTL。64 位版本的短时测速不是长期稳定性证明。
- 基线 `RXCDR_CFG_GEN2=03_8000_8BFF_1020_0010`，`0x0AB=0x8800` 的实验未证明稳定提升，未固化。`scan_idle_cdr.tcl` 是实验用 DRP 工具，可能引发掉线，恢复失败会尝试重载匹配的诊断镜像；不要作为常规测速入口。使用时应核对顶层参数和 DRP 实际回读，而非只检查下层默认值。
