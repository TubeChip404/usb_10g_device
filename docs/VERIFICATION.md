# 历史回环测试报告：AX7325 · GTX 80 位 / Bulk 64 位

本页保留 2026-12-29 的回环基线。当前双速率实测和故障记录见[测试结果索引](results/README.md)，早期 128 位内部发送版的实现数据见[单向验收报告](STREAM.md)。

**测试日期：2026-12-29**　|　[项目首页](../README.md) · [规格](SPEC.md) · [调试与局限](AX7325_NATIVE80.md)

测试分为三层：XSim 检查 RTL 功能，Vivado 检查实现后的时序和资源，Windows + AX7325 检查真实主机回环。三者不能互相替代。下列数据取自本次开发期间保留的结果，精简摘录放在 [results/](results/)，无需检出 `sim/`。

## 1. 实板回环

- 板卡为 ALINX AX7325，器件 `xc7k325tffg900-2`，SFP1 / Quad 117 Ch0，C8/C7 外部 125 MHz 差分参考时钟。主机为 Windows，Python 3.10，设备 `1D50:605A` 使用 WinUSB。根集线器端口查询报告 `DeviceIsOperatingAtSuperSpeedPlusOrHigher=True`，与本设计 Gen 2x1 工作模式一致。
- 生产版设置：`WIDE_BULK=1`、`GEN2_CAPABLE=1`、`ENABLE_CDC=0`、`MAX_BURST=16`、`BULK_IN_IDLE_CYCLES=1024`、`WITH_LPM=0`、`ENABLE_DFE_GEN2=1`。比较基线使用同板 80 位 GTX 和 32 位 Bulk，不是 CDC 串口或另一块 FPGA。
- [主机程序](../scripts/host_winusb_bench.py) 先同步检查 4、7、64、1024、2048、4096、16384 B。随后对 IN 开启 `RAW_IO`，预提交读队列，IN 与 OUT 两线程通过 OVERLAPPED 并发传输。不同队列槽使用不同伪随机载荷，每次提交覆盖前 8 字节为递增块号，接收端比较编号和余下全部字节。未使用 `--no-verify`。
- MB/s 按 10⁶ B/s；块大小用 KiB/MiB。时间显示到毫秒，速度由未取整时间计算。每方向速度等于每方向传输字节数除以同一轮墙钟时间，合计为两个方向之和。表格是各轮结果，不是多次平均值。

| 位宽 / 镜像 | 块大小 | q | 每方向数据量 | 秒 | 每方向 MB/s | 合计 MB/s | 校验 |
|---|---:|---:|---:|---:|---:|---:|---|
| 32 / 生产基线 | 1 MiB | 8 | 2 GiB | 5.873 | 365.68 | 731.36 | PASS |
| 64 / 生产 | 64 KiB | 8 | 15.99 MB | 0.029 | 559.91 | 1119.82 | PASS |
| 64 / 生产 | 256 KiB | 8 | 63.96 MB | 0.106 | 603.39 | 1206.78 | PASS |
| 64 / 生产 | 1 MiB | 8 | 127.93 MB | 0.204 | 627.73 | 1255.46 | PASS |
| 64 / 生产 | 1 MiB | 8 | 512 MiB | 0.848 | 633.22 | 1266.45 | PASS |
| **64 / 生产** | **1 MiB** | **8** | **2 GiB** | **3.385** | **634.39** | **1268.78** | **PASS** |
| 64 / 生产 | 1 MiB | 16 | 512 MiB | 0.851 | 631.21 | 1262.42 | PASS |
| 64 / 生产 | 2 MiB | 8 | 512 MiB | 0.850 | 631.60 | 1263.21 | PASS |
| 64 / ILA | 1 MiB | 8 | 535.82 MB | 0.850 | 630.60 | 1261.20 | PASS |

同样的 1 MiB、q=8、每方向 2 GiB，吞吐提升 `(634.39 / 365.68 − 1) × 100% = 73.48%`。生产版两次测试窗口读到的设备到达时间均为 18:35:00，问题码为 0。**这不是长期稳定性测试**；只有调试版具有内部 Recovery 计数。

[全部测点 CSV](results/throughput.csv) · [主机与 ILA 输出摘录](results/winusb.txt)。CSV 中 `bytes_per_direction` 由日志中的 MB 和请求大小还原到完整请求；脚本输出中的 KB 指 1024 B。已省略设备路径、JTAG 序列号、电脑名称和本机绝对路径。

### 复现生产版测点

在项目根目录执行，每条命令先跑冒烟测试。需要原始功能模式的 WinUSB 设备，不要同时运行其它读写程序。

```powershell
python scripts/host_winusb_bench.py --size 65536   --queue 8  --mb 16
python scripts/host_winusb_bench.py --size 262144  --queue 8  --mb 64
python scripts/host_winusb_bench.py --size 1048576 --queue 8  --mb 128
python scripts/host_winusb_bench.py --size 1048576 --queue 8  --mb 536.9
python scripts/host_winusb_bench.py --size 1048576 --queue 8  --mb 2148
python scripts/host_winusb_bench.py --size 1048576 --queue 16 --mb 536.9
python scripts/host_winusb_bench.py --size 2097152 --queue 8  --mb 536.9
```

## 2. Vivado 实现

工具：Vivado 2022.2，`Performance_ExplorePostRoutePhysOpt`。采用生产网表与带 ILA/VIO 的独立网表，不能在两者间混用时序数据或探针文件。

| 版本 / 时钟 | 周期 | WNS (ns) | WHS (ns) |
|---|---:|---:|---:|
| 生产版 · 系统 `clk125_unbuf_w` | 8 ns | +0.686 | +0.034 |
| 生产版 · RX `slow` | 8 ns | +1.044 | +0.090 |
| 生产版 · TX `slow_1` | 8 ns | +1.863 | +0.103 |
| 生产版 · 整体 | — | **+0.686** | **+0.034** |
| ILA/VIO · 整体 | — | +0.345 | +0.010 |

生产版 TNS、THS 均为 0，30,393 个 setup/hold 端点无负裕量，24,403 个可布线网络全部布通。GT 的 `TXUSRCLK/RXUSRCLK` 为 4 ns，`TXUSRCLK2/RXUSRCLK2` 为 8 ns。实现后检查 4 ns 的 PMA、MMCM 反馈和快时钟，未发现用户时序单元。

| 生产版模块 | LUT | FF | RAMB36 | RAMB18 | DSP |
|---|---:|---:|---:|---:|---:|
| 整机 | 21,720 | 9,168 | 29 | 11 | 0 |
| PHY | 18,308 | 7,816 | 9 | 10 | 0 |
| Device Core（含 Link） | 3,314 | 1,278 | 12 | 0 | 0 |
| Bulk Loopback | 29 | 38 | 8 | 1 | 0 |

DRC 汇总无 Error，列出 42 条 Warning：`REQP-1839`、`REQP-1840` 各 20 条 RAM 异步控制检查，以及 `CHECK-3` 两条报告上限提示。相关规则达到报告上限，不能把时序通过等同于无 DRC 风险。详见[实现摘录](results/implementation.txt)及[时钟端点](results/fabric_clock_audit.txt)。

## 3. XSim 自检

当时的生产版单文件通过 **20/20** 项。测试顶层数与文件数不同：`tb_usb3_pipe64` 和 `tb_usb3_gen1_wide` 分别复用已有 PHY 和枚举测试文件。可用 [run_sim.ps1](../scripts/run_sim.ps1) 运行当前扩展后的回归套件。检查独立的成功标志并拒绝 Fatal、ERROR、FAIL；只看进程退出码不足以判定通过。

| 范围 | 自检顶层 | 核验内容 |
|---|---|---|
| 64 位 CRC | `tb_usb3_crc64` | 96 个基向量、4096 组随机输入、标准校验值 `CBF43926` |
| 64 位分帧 | `tb_framer64` | 52 个包，2,343 拍比对，267 拍 TX 双字背压，密集短包 |
| 64 位物理回环 | `tb_usb3_pipe64` | 32 个满包，含间隔 4,405 拍、929.85 MB/s，不含主机调度 |
| 64 位协议与回环 | `tb_usb3_wide_bulk` | 22 包、122 拍同时双向传输，1–15 B 和 1020–1024 B 边界、高字错误注入及重试 |
| 兼容性 | `tb_usb3_gen1_wide`、`tb_usb3_enum`、`tb_usb3_cdc` | 宽/窄用户接口下 Gen 1 枚举回环、CDC 请求和 ZLP |
| Gen 1 物理桥 | `tb_usb3_gen1_80` | 三组频偏条件，完整 TSEQ、TS1/TS2、SKP 与非法码 |
| Gen 2 物理层 | `tb_usb3_gen2_raw80`、`tb_usb3_gen2_skp80`、`tb_usb3_gen2_phy` | 80 个偏移 × 2 种极性，1,600 个变长 SKP，训练和帧收发 |
| 链路与控制 | `tb_usb3_gen2_enum`、`tb_usb3_header_retry`、`tb_usb3_rx_fast_lc` | SSP 枚举、CRC 错误后 LBAD/LRTY、快命令旁路和 Recovery 隔离 |
| 训练状态机 | `tb_usb3_ltssm`、`tb_usb3_ssp_ltssm` | Gen 1 状态机、SSP 协商与回退 |
| GT 复位 | `tb_usb3_gtx10g_init`、`tb_usb3_gtx10g_buf_init` | DRP 和复位状态机、训练阶段 RX 缓冲复位 |
| 基础模块 | `tb_usb3_bulk_loopback`、`tb_usb3_units` | 回环 FIFO、CRC、8b/10b、扰码及基础模块 |

[20 项 PASS 清单](results/regression.txt) · [关键用例输出摘录](results/xsim-details.txt)

## 4. 未完成的验证

- 64 位 ILA 回环本轮 2 次 Recovery、0 次链路复位，最终数据正确。此前 32 位版本观察到空闲重枚举；尚不能宣称 64 位版本在长时间空闲、重复插拔或不同主机 SSC 下零掉线。
- 未在本轮用真实 Gen 1 主机、CDC-ACM 或多种线缆复测全部功能。未做 USB-IF 一致性认证或独立物理误码率测量。
- [形式验证](../formal/run_formal.ys) 仅检查缩小参数的回环 FIFO，历史版本曾通过 20 步 BMC 和 4 个 cover。本轮未重新执行，不计入上面的 20 项 XSim 测试。
