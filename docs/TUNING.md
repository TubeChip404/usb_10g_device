# 2026-12-30 · Gen 2 回环延迟与稳定性调优

**验证范围：Vivado 2022.2、XSim、Windows 主机模拟测试。没有对板卡编程，没有新的 USB 吞吐或长稳数据。** 上一轮实板测速和中断记录见 [PERFORMANCE](PERFORMANCE.md)。本次对照取本机修改前的 24 项回归和 10:31 完成的无 ILA 实现，不混用前一天的镜像。

## 数据路径

| 测点 | 修改前 | 本轮 |
|---|---:|---:|
| 空回环 FIFO 接收至最早可输出握手 | 2 拍 | 1 拍 |
| EP1 IN 1024 B 提前发布，首块延迟 | 49 拍 | 42 拍 |
| 同一测试关闭提前发布 | 143 拍 | 139 拍 |
| PIPE64 数字回环，4096 个双字拍 | 4345 时钟，942.69 MB/s | 4345 时钟，942.69 MB/s |
| 单块单元积压 256 项后开始消费 | 100 µs 超时，0 块 | 256 块顺序正确 |
| 主通道积压 190 项、快速通道积压 24 项，清空 156 拍 | 收到旧值 `BAD0009C` | 只收到新命令 |

满包首块节省 7 个 125 MHz 周期（56 ns，约 14.3%），**连续吞吐没有提升**。首块计时从分帧器输入开始，不能与回环 FIFO 节省的周期直接当作主机延迟。提前发布要求已缓存整包且能连续提供双字；测试中的短暂停顿仅用于检查余量，不承诺容忍任意断流。

- [回环 FIFO](../rtl/common/usb3_bulk_loopback.v) 用寄存器保存队首，只将积压数据写入 BRAM；保留容量、满时背压、尾拍和字节使能。
- [TX 分帧器](../rtl/gen2/usb3_gen2_framing.sv) 将跨域发布计数拓宽至 9 位，直接比较同步后的 Gray 码。满包提前发布点从第 20 块移至第 18 块。退出 U0 时通过双向握手复位主 FIFO、快速命令 FIFO 和预取状态，不再假定 Recovery 足够长。普通 Recovery 不丢弃用户回环队列。
- [复位同步器](../rtl/common/usb3_reset_sync.v) 保留异步失锁捕获，对系统核心和 Gen 1 桥接路径增加两级同步输出。未修改 XDC、GT 速率、信用参数或 LTSSM 超时。

## 实现和风险

| 无 ILA，xc7k325tffg900-2 | 修改前 | 本轮 |
|---|---:|---:|
| WNS / WHS | +0.717 / +0.053 ns | +0.491 / +0.039 ns |
| LUT / FF | 22,139 / 9,198 | 22,109 / 9,247 |
| RAMB36 / RAMB18 / DSP | 29 / 12 / 0 | 29 / 12 / 0 |
| 默认 `report_drc` 报告条数 | 42（包含两项报告上限） | 0 |
| `report_methodology` 报告条数 | 21 | 9 |

本轮 30,673 个 setup/hold 端点无失败，TNS/THS 均为 0；24,946/24,946 条网络全部布通，时序余量小于原版。GT 的 USRCLK/USRCLK2 为 4/8 ns，250 MHz 用户逻辑端点为 0。默认 DRC 为零不等同于所有检查无警告：方法学报告仍有 `TIMING-25` 关键告警 1 条（RXOUTCLK 自动推导 8 ns，XDC 按 Gen 2 最快 4 ns 约束，需结合动态切速核实），`LUTAR-1` 4 条、`PDRC-190` 3 条和 `TIMING-9` 1 条。没有屏蔽告警。

旧版强制 Recovery 的 ILA 记录显示，接收块对齐未丢失，但对端持续发送 TS2，重试后也未完成 Idle 握手。这个现象与本轮在分帧器中复现的残留数据和计数问题不同，**未证明实板断连已修复**。下一步在空闲和满负载两种条件下分别复测 Recovery、Gen 1 回退、冷热启动、长时间双向回环。断连、重枚举、超时、内容错误均计作失败，保留首个失败块号和系统事件。

本机本轮独立输出：`sim/tune_sync/sim/vivado_xc7k/usb_10g_device_xc7k.bit`。常规构建仍输出到 `sim/vivado_xc7k/`，本轮没有覆盖其中的旧镜像。

- bit SHA-256：`100119f390a0e88b984a6910e75bffc5fd2176a017dfa9b23e283edf72f7ce2d`
- 单文件 RTL SHA-256：`4895c40fc87a8b27f0559b82ef4807025b3c9ef83ba7421ba2061bf58a7e9ee8`

## 主机校验与复测

[WinUSB 测试程序](../scripts/host_winusb_bench.py) 用 `memcmp` 原位比较已完成的接收缓冲和不可变的参考字节串，仍检查 64 位块序号和全部载荷。失败时报告第一个不同字节，并在退出前取消和回收未完成的请求。模拟测试覆盖序号与数据损坏、队列复用、超时、失败回收和事件分配失败。

在本机 Python 3.10 上，8 个 1 MiB 缓冲循环使用，每轮验证 256 块，交替运行旧复制比较与新原位校验各 9 轮。每块校验耗时中位数为 245.60 → 42.42 µs。此测试不包含 USB I/O、设备或队列等待时间。

从工程根目录执行，Vivado `bin` 已在 PATH 时：

```powershell
python scripts/make_clean.py
.\scripts\run_sim.ps1
.\scripts\run_sim.ps1 -SingleFile
python -m unittest -v tb.test_winusb_bench
```

[XSim 结果摘录](results/tuning/regression.txt) · [设计约定](SPEC.md) · [实板操作步骤](../README.md)
