# GTXE2 RXCDR_CFG 参数说明手册

- 适用器件：7 系列 Kintex-7 / Virtex-7 GTX（`GTXE2_CHANNEL`）
- 适用工具：Vivado 2022.2，GT Wizard v3.6
- 参考文档：UG476 (v1.12.1) *7 Series FPGAs GTX/GTH Transceivers User Guide*
- 注意：GTX 的 `RXCDR_CFG` 为 72 bit；GTH 为 84 bit，GTP 为 64 bit，字段宽度和推荐表不同，不能混用

## 1. 参数定义

`RXCDR_CFG` 是 `GTXE2_CHANNEL` 的 72-bit 属性，用于配置 RX CDR（时钟数据恢复）环路。它不是 GT Wizard 界面上的用户参数，而是在 IP 生成阶段由协议模板或内部推荐表选出一个 72-bit 整字，写入生成的 `*_gt.v`：

```verilog
.RXCDR_CFG (72'h03000023ff40200020),
```

从 DRP 角度看，72 bit 由 5 个 DRP 字组成：

| 属性位 | DRP 地址 | DRP 位宽 |
|---|---|---|
| `RXCDR_CFG[15:0]`  | `9'h0A8` | 16 bit |
| `RXCDR_CFG[31:16]` | `9'h0A9` | 16 bit |
| `RXCDR_CFG[47:32]` | `9'h0AA` | 16 bit |
| `RXCDR_CFG[63:48]` | `9'h0AB` | 16 bit |
| `RXCDR_CFG[71:64]` | `9'h0AC` | 8 bit（`[7:0]`） |

该映射与 UG476 Appendix D（Table D-2）一致。动态修改 `RXCDR_CFG` 时，需要拆成 5 次 DRP 写（`0A8`～`0AC`）；其中 `0AC[15:8]` 为保留位，修改时建议先读后写、只改低 8 位。

UG476 对 `RXCDR_CFG` 的说明是：

> 72-bit Hex，CDR configuration。推荐值来自 7 Series FPGAs Transceivers Wizard。

UG476 还给出了按线速率、`RXOUT_DIV`、参考时钟 PPM、LPM/DFE 和 SSC 分类的整字推荐值（Table 4-17～4-19）。

## 2. GT Wizard 中的配置方式

GT Wizard 提供两类配置路径。

### 2.1 协议模板（Protocol Template）

选择 SATA、DisplayPort、SDI 等协议模板时，GUI 会读取对应的 `.pf` 文件，把线速率、参考时钟、`RXOUT_DIV`、LPM/DFE、编码方式等参数填入 IP；同时由 IP 内部的协议默认值表给出 `RXCDR_CFG` 的整字值。

Vivado 2022.2 的 GTX 协议模板中没有 USB3。如果工程使用 USB3，一般只能选择 `Start_from_scratch`，或者先选择 SATA/DisplayPort 模板再调整其他参数。

常见协议模板对应的 `RXCDR_CFG`：

| 协议模板 | 线速率 | `RXOUT_DIV` | LPM/DFE | `RXCDR_CFG` |
|---|---:|---:|---|---|
| `sata` | 1.5 Gbps | 4 | LPM-Auto | `72'h0380008BFF40100008` |
| `sata2` | 3.0 Gbps | 2 | LPM-Auto | `72'h0388008BFF40200008` |
| `sata3` | 6.0 Gbps | 1 | LPM-Auto | `72'h0380008BFF10200010` |
| `display_port` | 1.62 Gbps | 2 | LPM-Auto | `72'h0380008BFF40200008` |
| `display_port_HBR2` | 5.4 Gbps | 1 | DFE-Auto | `72'h038C008BFF20200010` |
| `3g_sdi` | 2.97 Gbps | 2 | LPM-Auto | `72'h03800023FF20200020` |
| `hd_sdi` | 1.485 Gbps | 4 | LPM-Auto | `72'h03800023FF20100020` |

注意：`sata`、`display_port` 等 SSC 模板的推荐值已经按 SSC 场景选定，模板中的 `gt0_val_cc` 通常为 `false`、`gt0_val_ppm_offset` 保持默认 100；这两个参数在该路径下不参与 `RXCDR_CFG` 的选择。

### 2.2 Start_from_scratch

选择 `Start_from_scratch` 时，`RXCDR_CFG` 根据以下条件从推荐表中选择：

| 条件 | 说明 |
|---|---|
| 线速率 | GTX 以 6.6 Gbps 为界：`≤6.6 Gbps` 使用 `0x03` 档，`>6.6 Gbps` 使用 `0x0B` 档 |
| `RXOUT_DIV` | 取 1、2、4、8；影响字段 `FOSSEL`、`VOTEWX` 等环路档位 |
| 参考时钟 PPM | 分 ±200、±700、±1250 三档（对应 `ppm_offset` 的 ≤200、201～700、701～1250） |
| LPM/DFE | `LPM-Auto` 与 `DFE-Auto` 在部分分频档位下选择不同的推荐值 |
| 编码方式 | 8B/10B 与 Scrambled/PRBS 使用不同推荐表（UG476 Table 4-19 与 Table 4-17） |
| SSC | 协议模板或相应推荐表，无 GUI 上的独立 SSC 开关 |

`gt0_val_ppm_offset` 位于 Clock Correction 配置项下，只有在 Clock Correction 使能时才可编辑；默认值为 100，对应 ±200 ppm 档。配置门限：

- `ppm_offset ≤ 200`：±200 档；
- `200 < ppm_offset ≤ 700`：±700 档；
- `ppm_offset > 700`：±1250 档（在 DFE、`RXOUT_DIV=1` 等组合下会改变 `FOSSEL` 等字段）。

该参数只接受非负整数，表示参考时钟频偏的幅度。

### 2.3 典型生成结果

以下为 `Start_from_scratch` 的典型结果（`ppm_offset=100`，DFE-Auto 或 LPM-Auto）：

| 线速率 | `RXOUT_DIV` | LPM/DFE | PPM 档 | 生成的 `RXCDR_CFG` |
|---:|---:|---|---|---|
| 1.0 Gbps | 4 | DFE-Auto | ≤200 | `72'h03000023FF40100020` |
| 2.0 Gbps | 2 | DFE-Auto | ≤200 | `72'h03000023FF40200020` |
| 3.125 Gbps | 2 | DFE-Auto | ≤200 | `72'h03000023FF40200020` |
| 5.0 Gbps | 1 | DFE-Auto | ≤200 | `72'h03000023FF20400020` |
| 5.0 Gbps | 1 | LPM-Auto | ≤200 | `72'h03000023FF10200020` |
| 5.0 Gbps | 1 | DFE-Auto | 201～700 | `72'h03800023FF20400020` |
| 5.0 Gbps | 1 | DFE-Auto | 701～1250 | `72'h03800023FF10200020` |
| 10.3125 Gbps | 1 | DFE-Auto | ≤200 | `72'h0B000023FF10400020` |

## 3. 位域说明

### 3.1 打包关系

72-bit 值可按如下方式拆成 5 个 CDR 寄存器。该布局与 Vivado 2022.2 的 GTF 属性数据库（`attributes_gtf.json`）中 `RXCDR_CFG0..4` 的字段定义一致：

```text
RXCDR_CFG[71:0] = { RXCDR_CFG0[7:0],
                    RXCDR_CFG1[15:0],
                    RXCDR_CFG2[15:0],
                    RXCDR_CFG3[15:0],
                    RXCDR_CFG4[15:0] }
```

| 属性位 | 打包寄存器 | DRP 地址 |
|---|---|---|
| `[71:64]` | `RXCDR_CFG0[7:0]` | `0AC[7:0]` |
| `[63:48]` | `RXCDR_CFG1[15:0]` | `0AB` |
| `[47:32]` | `RXCDR_CFG2[15:0]` | `0AA` |
| `[31:16]` | `RXCDR_CFG3[15:0]` | `0A9` |
| `[15:0]` | `RXCDR_CFG4[15:0]` | `0A8` |

这里的 `RXCDR_CFG0..4` 只是对 72-bit 打包字的 5 个 16 bit 视图，并不是 GTX 原语上独立存在的 5 个同名字符串属性；GTX 原语对外只有 `RXCDR_CFG[71:0]` 一个属性。

GTX 的 72-bit 属性只包含 `RXCDR_CFG0[7:0]`；GTF 的 `RXCDR_CFG0` 中高 8 位的 `TESTCONX[8:7]`、`TESTCONQ[10:9]`、`TESTCONF[12:11]`、`TESTCONV[15:13]` 等测试字段不在该 72-bit 中。

### 3.2 `RXCDR_CFG0`（`RXCDR_CFG[71:64]`）

| 字段 | CFG0 位 | RXCDR_CFG 全局位 | 说明 |
|---|---|---|---|
| `CDRENF` | `[0]` | `[64]` | 推荐值均为 1 |
| `CDRENP` | `[1]` | `[65]` | 推荐值均为 1 |
| `TESTEN` | `[2]` | `[66]` | 推荐值均为 0 |
| `DATARATESEL` | `[3]` | `[67]` | 置 1 表示线速率 `>6.6 Gbps` |
| `TESTCONA` | `[6:4]` | `[70:68]` | 推荐值均为 0 |
| `TESTCONX`（低 1 位） | `[7]` | `[71]` | 推荐值均为 0 |

### 3.3 `RXCDR_CFG1`（`RXCDR_CFG[63:48]`）

| 字段 | CFG1 位 | RXCDR_CFG 全局位 | 说明 |
|---|---|---|---|
| `CDRDXD` | `[8:0]` | `[56:48]` | 推荐值均为 0 |
| `INITCDRQ` | `[15:9]` | `[63:57]` | 频偏或协议相关的初始 CDR 码 |

`INITCDRQ` 在推荐值中的典型取值：

- 普通 `≤200 ppm`：0；
- `>200 ppm` 或多数协议模板：64；
- `sata2`：68；
- `display_port_HBR2`：70。

### 3.4 `RXCDR_CFG2`（`RXCDR_CFG[47:32]`）

| 字段 | CFG2 位 | RXCDR_CFG 全局位 | 说明 |
|---|---|---|---|
| `FDIVFAC` | `[3:0]` | `[35:32]` | 推荐值均为 15 |
| `PDIVFAC` | `[6:4]` | `[38:36]` | 推荐值均为 7 |
| `PMULFAC` | `[9:7]` | `[41:39]` | 推荐值均为 7 |
| `PMULFACDYNEN` | `[10]` | `[42]` | 推荐值均为 0 |
| `PMULFACDYNSEL` | `[12:11]` | `[44:43]` | SSC 协议为 1，非 SSC 为 0 |
| `STEPPSX` | `[13]` | `[45]` | 非 SSC 为 1，SSC 为 0 |
| `STEPPSQ` | `[14]` | `[46]` | 推荐值均为 0 |
| `STEPDIR` | `[15]` | `[47]` | SSC 为 1，非 SSC 为 0 |

非 SSC 与 SSC 的典型差异可以概括为：

- 非 SSC：`STEPPSX=1`、`PMULFACDYNSEL=0`、`STEPDIR=0`；
- SSC：`STEPPSX=0`、`PMULFACDYNSEL=1`、`STEPDIR=1`。

### 3.5 `RXCDR_CFG3`（`RXCDR_CFG[31:16]`）

| 字段 | CFG3 位 | RXCDR_CFG 全局位 | 说明 |
|---|---|---|---|
| `VOTEWY` | `[2:0]` | `[18:16]` | 推荐值均为 0 |
| `VOTEWX` | `[5:3]` | `[21:19]` | 取值 0 / 2 / 4 |
| `CFOKSKIP` | `[6]` | `[22]` | 部分 DFE/高速配置为 1 |
| `SELCKOK` | `[7]` | `[23]` | 推荐值均为 0 |
| `FLIPCLKTOPI` | `[8]` | `[24]` | 推荐值均为 0 |
| `XSELCOMY` | `[9]` | `[25]` | 推荐值均为 0 |
| `YSELCOMX` | `[10]` | `[26]` | 推荐值均为 0 |
| `FOSSEL` | `[14:11]` | `[30:27]` | 取值 2 / 4 / 8 |
| `FORCEFOS` | `[15]` | `[31]` | 推荐值均为 0 |

### 3.6 `RXCDR_CFG4`（`RXCDR_CFG[15:0]`）

| 字段 | CFG4 位 | RXCDR_CFG 全局位 | 说明 |
|---|---|---|---|
| `PMULFACSEQEN` | `[0]` | `[0]` | 推荐值均为 0 |
| `PMULSEQCNT0` | `[3:1]` | `[3:1]` | 部分协议（SATA1、SATA2、DisplayPort）为 4 |
| `PMULSEQFAC0` | `[5:4]` | `[5:4]` | 取值 0 / 1 / 2 |
| `PMULSEQCNT1` | `[8:6]` | `[8:6]` | 推荐值均为 0 |
| `PMULSEQFAC1` | `[10:9]` | `[10:9]` | 推荐值均为 0 |
| `PMULSEQCNT2` | `[13:11]` | `[13:11]` | 推荐值均为 0 |
| `PMULSEQFAC2` | `[15:14]` | `[15:14]` | 推荐值均为 0 |

### 3.7 字段来源说明

7 系列 GTX 的公开文档（UG476）只提供 `RXCDR_CFG` 的整字推荐值，未逐位列出字段名。本手册的逐位字段名参考 Vivado 2022.2 的 GTF 属性数据库（`gtfwizard_v1_0/data/attributes_gtf.json`），并与 UG476 推荐值逐项核对；按该布局，所有推荐值的字段取值都与线速率、`RXOUT_DIV`、PPM、LPM/DFE、SSC 条件一致。实际工程配置时，仍建议以 Vivado 生成的 wrapper 推荐值或 Xilinx 提供的整字值为准。

## 4. 典型配置的字段值

下表列出各推荐值中的非零字段，未列出的字段为 0。`CFG0` 的 `CDRENF/CDRENP` 在所有推荐值中均为 1；`CFG2` 的 `FDIVFAC/PDIVFAC/PMULFAC` 均为 `15/7/7`，表中省略。

| 配置 | CFG0 | CFG1 | CFG2 变化字段 | CFG3 | CFG4 |
|---|---|---|---|---|---|
| 3.125G, div2, DFE, ≤200ppm | — | — | `STEPPSX=1` | `VOTEWX=4`, `FOSSEL=8` | `PMULSEQFAC0=2` |
| 5G, div1, DFE, ≤200ppm | — | — | `STEPPSX=1` | `CFOKSKIP=1`, `FOSSEL=4` | `PMULSEQFAC0=2` |
| 5G, div1, LPM, ≤200ppm | — | — | `STEPPSX=1` | `VOTEWX=4`, `FOSSEL=2` | `PMULSEQFAC0=2` |
| 5G, div1, DFE, 201～700ppm | — | `INITCDRQ=64` | `STEPPSX=1` | `CFOKSKIP=1`, `FOSSEL=4` | `PMULSEQFAC0=2` |
| 10.3125G, div1, DFE, ≤200ppm | `DATARATESEL=1` | — | `STEPPSX=1` | `CFOKSKIP=1`, `FOSSEL=2` | `PMULSEQFAC0=2` |
| SATA 1.5G, div4 | — | `INITCDRQ=64` | `PMULFACDYNSEL=1`, `STEPDIR=1` | `VOTEWX=2`, `FOSSEL=8` | `PMULSEQCNT0=4` |
| SATA2 3G, div2 | — | `INITCDRQ=68` | `PMULFACDYNSEL=1`, `STEPDIR=1` | `VOTEWX=4`, `FOSSEL=8` | `PMULSEQCNT0=4` |
| SATA3 6G, div1 | — | `INITCDRQ=64` | `PMULFACDYNSEL=1`, `STEPDIR=1` | `VOTEWX=4`, `FOSSEL=2` | `PMULSEQFAC0=1` |
| DisplayPort 1.62G | — | `INITCDRQ=64` | `PMULFACDYNSEL=1`, `STEPDIR=1` | `VOTEWX=4`, `FOSSEL=8` | `PMULSEQCNT0=4` |
| DisplayPort HBR2 5.4G | — | `INITCDRQ=70` | `PMULFACDYNSEL=1`, `STEPDIR=1` | `VOTEWX=4`, `FOSSEL=4` | `PMULSEQFAC0=1` |
| 3G SDI 2.97G | — | `INITCDRQ=64` | `STEPPSX=1` | `VOTEWX=4`, `FOSSEL=4` | `PMULSEQFAC0=2` |
| HD SDI 1.485G | — | `INITCDRQ=64` | `STEPPSX=1` | `VOTEWX=2`, `FOSSEL=4` | `PMULSEQFAC0=2` |

从上表可以归纳出：

- `DATARATESEL` 是 `>6.6 Gbps` 的档位标志；
- `INITCDRQ` 对应频偏/协议相关的初始 CDR 码；
- 非 SSC 使用 `STEPPSX=1`；SSC 使用 `PMULFACDYNSEL=1` 与 `STEPDIR=1`；
- `VOTEWX`、`CFOKSKIP`、`FOSSEL`、`PMULSEQFAC0`、`PMULSEQCNT0` 共同决定速率、分频和协议对应的环路档位。

## 5. 本工程配置说明

本工程 `usb3_g5_device` 的 GTX 路径：

- `.CPLL_FBDIV(5)`、`.CPLL_FBDIV_45(4)`、`.CPLL_REFCLK_DIV(1)`，125 MHz 参考时钟对应 2.5 GHz VCO；
- `.RXOUT_DIV(1)`，线速率 5.0 Gbps；
- `.RXCDR_CFG(72'h0380008BFF40100008)`。

该值对应 GT Wizard 的 `sata` 模板（1.5 Gbps、`RXOUT_DIV=4`、LPM）。按第 3 节字段说明，它的主要字段为：

```text
INITCDRQ=64, PMULFACDYNSEL=1, STEPDIR=1, VOTEWX=2, FOSSEL=8, PMULSEQCNT0=4
```

而 5 Gbps、`RXOUT_DIV=1` 的通用 SSC 值是 `72'h0380008BFF10200010`，字段为：

```text
INITCDRQ=64, PMULFACDYNSEL=1, STEPDIR=1, VOTEWX=4, FOSSEL=2, PMULSEQFAC0=1
```

两者的 `VOTEWX`、`FOSSEL`、`PMULSEQFAC0/PMULSEQCNT0` 等环路档位不同。工程若使用 `72'h0380008BFF40100008`，应确认它是针对当前 5 Gbps/`RXOUT_DIV=1` 验证过的配置；如果希望采用 UG476 Table 4-18 中 5 Gbps、`RXOUT_DIV=1` 的通用 SSC 推荐值，可对比测试 `72'h0380008BFF10200010`。

另外，`usb_10g_device` 通过 DRP 写 `0A8`～`0AC` 来切换 `RXCDR_CFG`，与 UG476 的 5 字映射一致。动态切换时应遵循 UG476 的建议：先清空 RX 有效数据，再写 CDR 设置，随后按 RXRESET 流程复位，重新确认锁定和接收数据。

## 6. 配置建议

1. **优先使用 Wizard 推荐值**。`RXCDR_CFG` 是整字预计算的 CDR 环路配置，不建议在公式上逐位修改；需要改变 CDR 行为时，优先改变线速率、`RXOUT_DIV`、LPM/DFE、协议模板或 PPM 档位，重新生成推荐值。
2. **协议模板值应匹配线速率和 `RXOUT_DIV`**。不要把 SATA1/div4 等模板值直接套用到不同的线速率和分频比；UG476 Table 4-17～4-19 已按速率和分频给出对应行。
3. **PPM 档位与 Clock Correction 一起设置**。`Start_from_scratch` 下，`gt0_val_ppm_offset` 只有在 Clock Correction 使能时才可编辑；未使能时保持默认 100，对应 ±200 ppm 档。
4. **动态修改按 5 个字写入**。`RXCDR_CFG` 对应 `0A8`～`0AC`，其中 `0AC` 只改低 8 位，建议先读后写，保留高 8 位。
5. **修改后按流程复位并验证**。动态改 CDR 设置后，应按 UG476 的 RX 数据清空、RXRESET 流程操作，并检查 `RXCDRLOCK`、`RXRESETDONE` 和接收数据是否正确。
6. **USB3 场景**。GT Wizard v3.6 没有 USB3 协议模板；如果采用 SATA 等模板的 CDR 值，应结合具体线速率、`RXOUT_DIV` 和实测结果确认，不能仅凭协议名称判断适用性。

## 7. 参考资料

- UG476 (v1.12.1) *7 Series FPGAs GTX/GTH Transceivers User Guide*：Table 4-16（p.201）、Table 4-17（p.204）、Table 4-18（p.205）、Table 4-19（p.205–206）、Appendix D Table D-2（p.492）
- AMD/Xilinx AR 53364：*7 Series FPGA GTX/GTH Transceivers*，SATA 的推荐 `RXCDR_CFG` 值
- AMD/Xilinx AR 43244 / AR 45360：GTX silicon 更新与 `RXCDR_CFG` 设计咨询
- Vivado 2022.2 的 GTF 属性数据库：`data/ip/xilinx/gtfwizard_v1_0/data/attributes_gtf.json`
- Vivado 2022.2 GT Wizard 生成的 wrapper 中的 CDR Attributes 注释
