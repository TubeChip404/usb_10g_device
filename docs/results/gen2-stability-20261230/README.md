# AX7325 USB 3.2 Gen 2x1 稳定性复测

[工程首页](../../../README.md) · [测试索引](../README.md) · [CDR 整字对照](../gen2-tune-20261230/CDR.md) · [调优前的长测](../gen2-1tib-20261230/README.md)

## 实板结果

**同一份 Stream 固件重新加载后复测，两次均在单次会话内通过 1 TiB。** 两轮共 256 批，无错误 31、传输中断或数据校验失败，22,890 次 PnP 采样未发现重枚举。两轮之间做了回环实验，最长单轮记录为 1 TiB。[Stream 汇总 CSV](summary.csv) · [逐批复核结果](audit.txt)

2026-12-30，时间为 UTC+8。AX7325（XC7K325T-2）、125 MHz 外部参考时钟、SFP1 转接板、Windows 根集线器端口 6，WinUSB，VID:PID 为 `1D50:605A`。Gen 2 由主机端口报告确认，Stream 同时检查 FPGA 的 B0 状态。IN 指 FPGA 发往 PC，OUT 指 PC 发往 FPGA。

| Stream 窗口 | 每方向校验量 | IN 均值 / 最低（MB/s） | OUT 均值 / 最低（MB/s） | 用时 | PnP 采样 |
|---|---:|---:|---:|---:|---:|
| [20:05 长测 A](fix1a/run.txt) | 512 GiB | 888.78 / 888.46 | 841.77 / 836.88 | 21 分 12.015 秒 | [11,424](fix1a/pnp.txt) |
| [20:33 长测 B](fix1b/run.txt) | 512 GiB | 888.88 / 888.58 | 843.18 / 838.91 | 21 分 10.846 秒 | [11,466](fix1b/pnp.txt) |

每轮从新加载的 Stream 镜像开始，按 IN、OUT 交替传输，每批 8 GiB，共 64 对、128 批，单请求 1 MiB，队列深度 8。一次长测的 **1 TiB 是两方向合计**。连续通过要求在一次会话完成全部校验，禁用错误恢复，未发生 WinUSB 错误、端点复位或可见重枚举。均速按方向以总字节数除以该方向的传输秒数和 10⁶ 计算，最低值取该方向最慢完整批次。用时从第一批开始计至最后一批校验结束。

- [A 加载指纹与端口](fix1a-port.txt) · [逐批 CSV](fix1a/part-01/rounds.csv)
- A 结束后同一次枚举继续做[队列与空闲恢复测试](fix1idle/run.txt)。[54 批](fix1idle/rounds.csv)包括队列深度 4、8、16，连续读写各 64 GiB，交替切换方向，关闭 WinUSB 句柄空闲 60 秒后重新打开并各读写 1 GiB。总计每方向 80.375 GiB，IN 888.73、OUT 841.46 MB/s，[2,347 次采样](fix1idle/pnp.txt)未见设备或 Hub 消失或重枚举。
- 随后[下载默认回环镜像](loop1-port.txt)。[4 B 至 16 KiB 小包及五组大包](loop1.txt)通过，[端口复核](loop1-after.txt)仍为 Gen 2。[再测每方向 32 GiB](loop-long.txt)，队列深度 8，单请求 1 MiB，共 32,768 个请求/方向，耗时 49.435 秒。回传数据校验通过，每方向 695.05 MB/s，并发合计 1,390.10 MB/s。[结束时](loop-long-after.txt)设备到达时间与初始相同。回环只核对了前后端口，未连续采样 PnP。

- 回环结束后[重新加载 Stream](fix1b-port.txt)，SHA-256 与 A 相同，设备到达时间已变。长测 B 再次从零开始，[128 批 CSV](fix1b/part-01/rounds.csv)均与日志一致。[测试结束后复核](fix1b-after.txt)仍为 Gen 2，设备到达时间与 B 开始时一致。

### 怎么复核

Stream 的 IN 数据由主机逐块比对，OUT 由 FPGA 检查，主机读取 B0 确认错误锁存未置位且计数正确。计数器以 64 位数据拍为单位，每 8 GiB 增加 2³⁰，按 32 位回绕。IN 另有 2,048 拍预取。每方向完成 512 GiB 共回绕 16 次，所以最终 B0 的 OUT / IN 为 0 / 2048。仅看末值无法证明数据量。[离线复核脚本](verify_1tib.py)逐批比对计划、时间、速率、计数器和日志，并检查 PnP 监视窗口。原始数据流没有存盘。

在工程根目录执行以下命令，无需连接板卡。

```powershell
$r = "docs/results/gen2-stability-20261230"
python -B "$r/verify_1tib.py" "$r/fix1a" "$r/fix1b"
```

重新实测时，按[首页说明](../../../README.md#gen-2-单向交替读写-1-tib)加载 Stream，使用[长测脚本](../gen2-0b-1tib-20261230/run_1tib.py)的默认严格模式和新输出目录。回环测试另行下载默认镜像后执行以下命令。`--mb` 按十进制 MB 输入，按完整请求向下取整。

```powershell
python -B scripts/host_winusb_bench.py
python -B scripts/host_winusb_bench.py --size 1048576 --queue 8 --mb 34360
```

## 调整依据

旧版累计达量时两次出现 IN 错误 31，需要复位管道，最长连续 544 GiB。另有独立的 OUT 掉线记录。此次同时改了协议逻辑与发送抽头。仿真能单独复现逻辑问题，实板结果验证的是组合方案，尚无法将旧版每次中断归因于其中一项。

| 位置 | 原问题与本版处理 | 回归证据 |
|---|---|---|
| [链路层](../../../rtl/common/usb3_link.sv) | LBAD 到达当拍或 LRTY 前完成的在途包头曾在重发时重复扣减信用。现在仅在重发时计费。另用独立标志跟踪载荷，退出 U0 时即使 DPH 排在 TP 后也释放一次。 | [旧版](regression/tb_orig.txt)两类信用各五个周期位置均少一份信用，另有一次载荷未释放。[本版通过](regression/tb_fixed.txt)，见[用例](../../../tb/tb_usb3_tx_replay.sv)。 |
| [Bulk IN](../../../rtl/common/usb3_device_core.sv) | 有效 Retry ACK 回退序号时，在同一拍阻止旧的待发 DPH 与链路层握手。 | [旧版接受了旧包](regression/in_orig.txt)，[本版通过](regression/in_fixed.txt)，见[用例](../../../tb/tb_usb3_wide_bulk.sv)。 |
| [GTXE2 发送端](../../../rtl/phy/xc7k/usb3_gtx10g_serdes.sv) | TXDIFFCTRL / TXPRECURSOR / TXPOSTCURSOR 的十进制编码从 Gen 2 的 12 / 0 / 9 改为 **12 / 3 / 10**。Gen 1 保持 12 / 0 / 0。前后抽头与 TXRATE 共用同步后的速率选择信号。 | 见上方实板数据。仿真未模拟收发器的模拟电气特性。 |

### 为什么保留 03 开头的 CDR

[用户提供的位定义指南](../../../GTXE2_RXCDR_CFG_GUIDE.md)有助于解释候选差异，但部分字段名从 GTF 推测。UG476 的无 SSC 高速档与本工程的 USB 工作条件不完全相同。原接收配置能在本板完成长测。[仅改第 67 位](../gen2-0b-1tib-20261230/README.md)和[三组 Wizard 无 SSC 整字](../gen2-tune-20261230/CDR.md)均未在对照时观察到枚举。不能据此推断所有 0B 开头的配置均不适用。

- Gen 2 保留 `03_8000_8BFF_1020_0010`、RXOUT_DIV=1、DFE。Gen 1 保留 `03_8800_8BFF_4020_0008`、RXOUT_DIV=2、LPM。[动态重配状态机](../../../rtl/phy/xc7k/usb3_gtx10g_init.sv)在接收端复位期间通过 DRP 写入相应参数。
- 在诊断镜像上将 PMA_RSV 调为 `001E7080`，首批 IN 在 [MiB 1452 处报错 31](pma64/run.txt)，[诊断计数](pma64.txt)另存。发布版保留 `00018480`。
- 诊断镜像在线切换抽头时，[第一组](scan/sweep1.csv)与[第五组](scan/sweep5.csv)中途停止，仅保留已完成行。[第二组](scan/sweep2.csv)同为 512 MiB IN，12 / 1 / 9、12 / 3 / 10、12 / 5 / 12 的 Retry 计数分别为 434、102、48。[第三组](scan/sweep3.csv)和[第四组](scan/sweep4.csv)另列。较低的短测 Retry 数不能保证长测通过，旧诊断镜像的 [12 / 5 / 12 曾在 72 GiB 后掉线](../gen2-tune-20261230/p512/run.txt)。本版采用中等补偿，U0 传输期间不扫参。

## 构建与边界

Vivado 2022.2，实测镜像与[42 项构建输入](build-inputs.sha256)对应。SHA-256 标识本次实测文件，重新实现生成的比特流可能不同。

| 镜像 | SHA-256 |
|---|---|
| Stream | `332cf0fd886a8d8a6bea18cfa4fe44ad2ab31897c231afd9c1f3a9def5b073f2` |
| 默认回环 | `da867b4efb3d146943832182ffd69552ce3a32941d5e1d0a1bf99ecb2bcdbe00` |

| 实现 / 时钟模型 | WNS / WHS（ns） | 证据 |
|---|---:|---|
| Stream，4 ns | +0.582 / +0.042 | [时序](stream/impl_timing_summary.rpt) · [布线](stream/impl_route_status.rpt) · [DRC](stream/impl_drc.rpt) · [方法学](stream/methodology.rpt) |
| 默认回环，4 ns | +0.347 / +0.030 | [时序](loop/impl_timing_summary.rpt) · [布线](loop/impl_route_status.rpt) · [DRC](loop/impl_drc.rpt) · [方法学](loop/methodology.rpt) |
| 同一 Stream 布线后重分析，8 ns | +0.732 / +0.042 | [时序](stream/gen1_timing.rpt) · [检查](stream/gen1_checks.rpt) · [方法学](stream/gen1_methodology.rpt) · [Tcl](stream/sta.tcl) |

两种镜像布线错误与默认 DRC 违规均为 0。XSim [分模块](rtl_tests.txt)、[单文件](g2_fix1.single.txt)各 33/33，[主机模拟测试](host-unittest.txt) 16/16。

- **仍需审查跨时钟域。** Stream [Gen 2](stream/gen2_cdc.rpt)和 [Gen 1](stream/gen1_cdc.rpt) 模型各有 17 条 Critical，含 CDC-1 两条、CDC-10 十一条、CDC-11 四条。方法学报告仍有 TIMING-9 和 TIMING-25。Gen 2 的 RXOUTCLK 静态推导为 8 ns，约束为 4 ns。Gen 1 重分析时 TXOUTCLK 静态推导为 4 ns，约束为 8 ns。时序余量只针对列出的时钟模型。
- **验证范围。** 本次只在上述 10 Gbps 端口实测。当前 Gen 1 仅有仿真与 Stream 时序重分析，[以前的 Gen 1 实测](../dual-rate-20261230/gen1/run.txt)属于旧版。PnP 约每 100 ms 采样，记录变化与总数。通过表示主机端完成数据校验，不能排除链路内部重试和短暂 Recovery，也不能据此给出物理误码率、跨平台或 USB-IF 合规结论。
