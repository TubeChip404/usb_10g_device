# AX7325 USB 3.2 Gen 2x1 设计规格

[项目首页](../README.md) · [验证结果](VERIFICATION.md) · [调试说明](AX7325_NATIVE80.md)

## 数据路径

```text
SFP1 / GTX Quad 117 Ch0
     │  80-bit raw，最低位先传
     ├─ Gen 2：块对齐 → 解扰 → 16 B 接收窗口 → 主包 FIFO / 快链路命令 FIFO
     └─ Gen 1：8b/10b 解码 → 去 SKP → 配对跨时钟 FIFO → 单字展开
                  ↓
       usb3_link：包头、信用、CRC 和重传
                  ↓
       usb3_device_core：EP0、EP2 OUT、EP1 IN、可选 CDC 通知
                  ↓
       Bulk OUT → 32 KiB 回环 FIFO → Bulk IN
                  ↓
       Link → TX 分帧 / 编码 → GTX → SFP1
```

顶层为 [usb_10g_device_xc7k](../rtl/phy/xc7k/usb_10g_device_xc7k.sv)，器件 `xc7k325tffg900-2`。默认 `ENABLE_CDC=0`，VID:PID 为 `1D50:605A`，最大包长 1024 B，`MAX_BURST=16`。`ENABLE_CDC=1` 选择 `1D50:605C`。SSP 构建使用 42 B BOS，包含 20 B SuperSpeedPlus capability。描述符表示设备能力，不保证连接时的实际协商速率。

## 时钟与收发器

- `clk200_p/n`（AE10/AF10）经 PLLE2_ADV 产生 125 MHz `sys_clk` 和 15.625 MHz `oob_clk`。默认 `ref125_p/n`（C8/C7）经 IBUFDS_GTE2 接入 QPLL，参考时钟来自 Bank 118，收发器使用 Quad 117。引脚见 [top_ax7325.xdc](../constraints/xc7k/top_ax7325.xdc)。
- `GTXE2_COMMON` 使用 QPLL Upper Band：`QPLL_CFG=27'h0680181`，`QPLL_FBDIV=10'b0100100000`（N=80），`QPLL_FBDIV_RATIO=1`、`QPLL_REFCLK_DIV=1`，VCO 为 10 GHz。`TXSYSCLKSEL` 与 `RXSYSCLKSEL` 均为 `2'b11`。
- `TX/RX_DATA_WIDTH=80`、`TX/RX_INT_DATAWIDTH=1`，内部为 40 位 PCS，GT 的 8b/10b 旁路。每个 10 位组通过 8 位数据及两位侧带信号传输。GTX 的 TX、RX 各自使用独立 MMCM，从对应 OUTCLK 产生同相 USRCLK 和 USRCLK2。RX 使用恢复时钟，不共用系统时钟。

| 模式 | 线路编码 | TXRATE | DRP `088[2:0]` | USRCLK（仅 GT） | USRCLK2（用户接口） |
|---|---|---|---|---:|---:|
| Gen 1x1，5 Gbps | 8b/10b | `010` | `001`，/2 | 125 MHz | 62.5 MHz |
| Gen 2x1，10 Gbps | 128b/132b | `001` | `000`，/1 | 250 MHz | 125 MHz |

`RXRATE` 固定为 `000`，接收分频由 DRP 更新，并非直接切换 RXRATE。每次改变速率，先执行 RX 初始化及 DRP 读改写，等待时钟稳定。时钟约束以最快的 Gen 2 为准，保留 MMCM 输出间的频率与相位关系。系统时钟、TX 时钟和 RX 时钟彼此异步；使用 Gray 指针 FIFO、事件同步器及状态同步器传递数据与控制。见 [内部时钟约束](../constraints/xc7k/usb_10g_device_int.xdc) 和 [时钟检查脚本](../scripts/check_gt80.tcl)。

系统核心和 Gen 1 桥接 FIFO 的本地复位采用 [SYNC_OUTPUT](../rtl/common/usb3_reset_sync.v)。前两级异步捕获失锁，后两级只在本域上升沿更新，避免异步置位直接控制 BRAM。若失锁期间停钟，复位请求保留，恢复时钟后第二个上升沿同步输出有效；重新锁定后经过四个本域上升沿释放。需要异步断言的其它实例仍沿用默认两级模式。

## 速率协商、均衡和训练

[SSP Polling](../rtl/gen2/usb3_ssp_lfps.sv) 实现 SCD1、SCD2 及 LBPM PortMatch/PortConfig，配合 [LTSSM](../rtl/common/usb3_ltssm.sv) 选择速率。Gen 1 采用 8 符号并行接收、去 SKP 与跨域展开；发送端将两个编码后的四符号字配对，按标记补齐 TSEQ 和 SKP。

| 参数 | Gen 1 | Gen 2 |
|---|---|---|
| `RXCDR_CFG` | `72'h0388008BFF40200008` | `72'h0380008BFF10200010` |
| `RXOUT_DIV`，DRP `088[2:0]` | ÷2，`001` | ÷1，`000` |
| `TXRATE` | `010` | `001` |
| 均衡 | LPM，`029=0904` | DFE，`029=0954` |
| `TXDIFFCTRL` | 12 | 12 |
| `TXPRECURSOR` | 0 | 3 |
| `TXPOSTCURSOR` | 0 | 10 |

发送抽头采用 GTXE2 的十进制控制编码。两个抽头与 `TXRATE` 共用同步后的速率选择信号。仅在切速时切换，U0 数据传输期间不在线扫描。Gen 2 的 3/10 组合与链路层修复一起通过了[连续 1 TiB 实测](results/gen2-stability-20261230/README.md)。

[GT 初始化](../rtl/phy/xc7k/usb3_gtx10g_init.sv) 在启动及速率改变时锁存目标速率，保持 RX 复位，先读改写 `088` 的接收分频字段，再通过 `0A8…0AC` 加载 72 位 CDR 配置，保留 `0AC[15:8]`，最后写均衡寄存器 `029`。在此期间再次切速会重新开始配置。正常镜像关闭手动 DRP 覆盖。发送端由 `TXRATE` 切换分频。仅在 Gen 2 Polling.RxEQ、RX 初始化完成后，经过 65,536 个稳定系统周期发出 16 拍 RXBUFRESET，不在 U0 中周期性清缓存。当前设置是板上试验基线，不是已认证的 USB SSC 参数。参考 [AMD UG476](https://docs.amd.com/v/u/en-US/ug476_7Series_Transceivers) 和 [AMD AR 53364](https://adaptivesupport.amd.com/s/article/53364?language=en_US)；后者针对 SATA，而非 10 Gbps USB。

## Gen 2 帧处理

- [TX/RX 数据通路](../rtl/gen2/usb3_gen2_datapath.sv) 使用 23 位 LFSR，种子 `1DBFBC`、抽头 `210125`。训练按 SYNC、TSEQ、TS1/TS2、SDS 切换。发送端对训练序列第 14/15 号符号做 DC 平衡，Gearbox 输出连续 80 位字。
- [块对齐器](../rtl/gen2/usb3_gen2_block_aligner.sv) 并行搜索 80 个位偏移，支持相反极性。Data Header 为 `0011`，Control Header 为 `1100`；距离有效头 1 位时纠错、距离两个有效头都为 2 位时失步。TX SKP 为 20 个 `CC`、`33` 及 3 字节 LFSR，RX 覆盖 0 至 36 个 SKP 符号，步进 4。
- [分帧器](../rtl/gen2/usb3_gen2_framing.sv) 在 RX 恢复时钟域解析 16 B 窗口，可跨块对齐，完成帧头 3/4 匹配和 DPH 长度副本检查。宽模式输入缓冲为 128 块。主数据 FIFO 每项最多 4 个 36 位字，另带流代号、双字标志和末字索引。快通道 `LGOOD/LCRD/LBAD` 独立跨域，`LRTY` 留在主流中保持顺序。TX 累加器最多保存 28 B，合并 SHP 与 DW0，以及长度副本与 SDP/EDB。除下述满包外，仍在完整单元就绪后才发送。
- [链路层](../rtl/common/usb3_link.sv) 在 Gen 2 使用 4 位头序号、独立的 Type 1/2 信用和 8 个 RX 头槽，TX 头缓存为 4 槽。等待 LRTY 时不提交已在途的后续头；普通 Recovery 保留应用数据，真正的 link reset 清空回环缓存。
- 接到 LBAD 的当拍及进入重发前，在途包头完成发送时不再扣减对端信用，重发时只扣一次。链路层独立记录是否还有待释放的发送载荷，退出 U0 时即使队首为 TP 也会释放其后的载荷。Bulk IN 有效 Retry ACK 回退序号的当拍，取消旧 DPH 的握手，避免旧包进入发送队列。

### 满包发送与接收信用

- 以下 18 块策略用于默认双字回环。[单向测试版](STREAM.md) 的 EP1 IN 满包使用 `QUAD_TX=1`，连续 64 拍、每拍四个 DWORD。前 28 B 协议字段留下 12 B 余量，每个四字拍拼成一块并保留下一块的 12 B。第 6 拍后可提交第 7 个块并提前发布。只允许已缓存的完整 1024 B 包在整个负载期间使用四字拍，不支持包中任意切换宽度。`quad_valid` 与 `hi_valid` 和低字 `valid` 同时有效，所有通道共用 `ready`；数据从低到高为低字、第二字和额外两个字。控制及尾部不使用额外通道。
- `EARLY_BULK_IN=1` 时，1024 B 的 EP1 IN 满包已在端点 RAM 中完整缓存。经过 33 个双字拍，分帧器写入第 18 个完整块，提前通过 Gray 计数器发布一次；末块只结束当前单元，不再重复发布。结尾尚需 95 个双字拍及 CRC、END 和填充，共约 98 拍；首块到末块的线上间隔约 109 拍。该优化以 80 位 GT、125 MHz 连续双字供数为前提。替换为可能在包中间断流的数据源时必须关闭。裸 PIPE 与分帧器实例默认关闭。
- TX 单元计数采用 9 位 Gray 码，覆盖 256 块 FIFO 和两项预取。`flush` 后暂停主流和快速链路命令写入，通过请求、应答、撤销请求、撤销应答四步跨域清空计数、读写指针和预取状态，不依赖逐项排空。TX 停钟时保持背压，直到 TX 恢复并完成应答。此操作只清除分帧器临时数据，不清除应用层回环 FIFO。
- `BULK_T2_HOLD=3` 时，连续收到 1024 B EP2 OUT 包头后，在本地暂存最多三个待发的 Type 2 信用。只对宽模式 Vendor Bulk、Gen 2 快链路命令通道有效。首次 U0 广告、Type 1 信用、LGOOD 和 LBAD 不限速，NumP 不修改。512 个系统周期（4.096 μs）没有新满包头，或收到其它 Type 2 头时，解除暂缓；U0 重新进入时按实际空闲槽重新广告。设为 `0` 可恢复即时归还。

## 64 位 Bulk 接口约定

板级 `WIDE_BULK=1`；直接例化 `usb3_device_core` 或 `usb3_gen2_pipe` 时须显式启用。两端必须选择相同模式。

- 用户接口为 `data[63:0]`、`keep[7:0]`、`valid/ready/last`。只在 `valid && ready` 时转移，低字节在前。非尾拍 8 字节有效，尾拍 keep 从最低位连续置位，空包另行处理。回环 FIFO 深度 4096 拍，数据容量 32 KiB；窄模式为 8192 拍。队首寄存器计入总深度。空队列首次写入或仅剩一拍且同时读写时，下一拍直接从寄存器输出，无须访问 BRAM。
- PHY 与 Link 间保留 32 位低字和 K 标志，`hi_valid` 只在 Gen 2 Bulk 完整双字拍有效。高字是额外的 4 字节纯负载，与低字共用握手；字节计数描述低字，`last` 覆盖本拍。尾部剩 5–7 字节时先发 4 字节再发 1–3 字节。包头、链路命令、CRC 尾部、EP0 和 Gen 1 不使用高字。
- [设备核心](../rtl/common/usb3_device_core.sv) 的 OUT RAM 按 DWORD 奇偶分组。单向版 IN RAM 交替写入两个 64 位存储体，同时读出同一行的两半，不额外复制数据。DPP FIFO 宽模式 71 位，窄模式 38 位。CRC32 按低字到高字顺序计算，参见 [CRC 包](../rtl/common/usb3_crc_pkg.sv)。
- 每个 1024 B 负载需 128 个双字有效拍；这不含包头、CRC、控制命令和等待时间。总线理论上限 1000 MB/s，主机端实际吞吐见[验证记录](VERIFICATION.md)。
