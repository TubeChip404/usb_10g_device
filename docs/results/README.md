# AX7325 实测与回归记录

[返回工程首页](../../README.md) · [双速率实测汇总 CSV](dual-rate-summary.csv) · [设计规格](../SPEC.md)

## 当前 Gen 2 稳定性版本 · 2026-12-30

[调优结果与原始记录](gen2-stability-20261230/README.md)包括两次独立通过的 1 TiB 长测、队列与空闲恢复测试、默认回环并发读写、固件 SHA-256、仿真及实现报告。两轮长测间重新配置过 FPGA。[本版 Stream 汇总 CSV](gen2-stability-20261230/summary.csv)与[逐批复核结果](gen2-stability-20261230/audit.txt)单独保存。以下双速率汇总 CSV 和时间线记录旧版试验，保留中断样本用于对比。

## 历史双速率 Stream · 2026-12-30

硬件为 AX7325 / XC7K325T，主机使用 Windows WinUSB。Gen 1 经 5 Gbps 集线器接入，Gen 2 使用主机根集线器 6 号端口。实测使用[同一份单向镜像](dual-rate-20261230/image.txt)，切换上游端口时保持 FPGA 供电。后续对照试验通过 JTAG 重新加载镜像。

| 时间（UTC+8） | 记录 | 已校验 | 结论 |
|---|---|---:|---|
| 15:05 | [Gen 1 稳定性](dual-rate-20261230/gen1/run.txt) | 160.75 GiB | 54 轮通过，4,341 次采样未见重枚举 |
| 15:17 | [Gen 2 首测](dual-rate-20261230/gen2/run.txt) | 48.75 GiB | IN 完成错误 31，未进入持续写入 |
| 15:19 | [复位 IN 后补测](dual-rate-20261230/gen2-after-reset/run.txt) | 160.75 GiB | 54 轮通过，首次中断单独保留 |
| 15:30 / 15:32 | [先前的 1 TiB 计划](gen2-1tib-20261230/README.md) | 96 / 48 GiB | 两段分别遇到 IN 错误 31，未完成计划 |
| 16:13 起 | [Gen 2 CDR 高字节对照](gen2-0b-1tib-20261230/README.md) | — | 分别加载三次，`0B` 均未枚举，`03` 均成功枚举 |
| 16:18 / 16:19 | [重载后](gen2-1tib-20261230/fresh/run.txt)与[自动重枚举后](gen2-1tib-20261230/reconnected/run.txt) | 各 8 GiB | 两次首批 OUT 均出现错误 31，随后设备消失 |
| 16:21 | [重新从零开始的 1 TiB 测试](gen2-1tib-20261230/reload/run.txt) | 1,024 GiB | 两次 IN 中断，连续完成 128、352、544 GiB，累计达量 |
| 18:41 起 | [电气空闲保持与发送端对照](gen2-tune-20261230/CDR.md#电气空闲保持与发送端对照) | 分轮记录 | 关闭保持后仍有 IN 错误，发送参数短测通过后长测仍有 OUT 中断 |
| 19:45 起 | [Gen 2 CDR 整字对照](gen2-tune-20261230/CDR.md) | 对照组 4 GiB | 五组各加载一次，仅原值通过 Gen 2 枚举和短测，结束后恢复双速率 Stream 镜像 |

### 如何核对结果

- 汇总 CSV 的 `session` 是相对此目录的日志路径。每行对应一个观测窗口，窗口之间可能共用同一次枚举。最后一行覆盖同一进程中的三段传输。不得用前面窗口的数据补足最后一行。
- IN 表示 FPGA → PC，OUT 表示 PC → FPGA。每方向的平均 MB/s 等于该方向所有成功批次的总字节数除以传输秒数，再除以 10⁶。最低、最高值取完整批次。没有完成任何批次的方向留空。
- `continuous_result` 判断该窗口的原定计划能否无中断完成。仅完整校验的批次计入 `verified_GiB`，故障批次和恢复探测不计入。每个完整批次还检查 B0 速率、错误锁存和 32 位计数器回绕。PnP 约每 100 ms 采样一次，`changed_or_missing=False` 表示未采到目标设备或上游 Hub 消失或重枚举。
- [实板测试方法与诊断](dual-rate-20261230/README.md) · [1 TiB 分段明细和复现命令](gen2-1tib-20261230/README.md) · [六次加载指纹](gen2-0b-1tib-20261230/programming.txt)

## 构建和离线回归

- [42 项构建输入的 SHA-256](dual-rate-20261230/build-inputs.sha256) · [分模块与单文件 XSim](dual-rate-20261230/simulation.txt) · [Windows 主机模拟测试](dual-rate-20261230/host-tests.txt) · [打包前复测](dual-rate-20261230/release-checks.txt)
- [双速率单向实现](dual-rate-20261230/stream-implementation.txt) · [默认回环实现](dual-rate-20261230/loop-implementation.txt) · [Gen 1 时序](dual-rate-20261230/gen1_timing.rpt) · [CDC](dual-rate-20261230/gen1_cdc.rpt) · [Gen 2 时钟告警](dual-rate-20261230/gen2_methodology.rpt)

## 早期版本与调参记录

下列文档中的默认值、镜像名和板上状态均以当时的测试为准。实验补丁只用于追溯差异，不要叠加到当前 RTL 上。

- [早期 Gen 1 测速及反复枚举](gen1-20261230/README.md) · [Gen 1 接收调参与复测](gen1-retest-20261230/README.md)
- [旧版 Stream128 吞吐](../STREAM.md) · [旧版 Gen 2 中断记录](stability-20261230/README.md) · [旧版并发回环](../VERIFICATION.md)
