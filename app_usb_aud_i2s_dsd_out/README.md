# USB-I2S/DSD 输出设备应用

## 概述

本应用基于 XMOS xcore.ai 平台实现 USB 转 I2S/DSD 输出设备，通过 HDMI 接口输出音频信号至外部 DAC。

## 硬件规格

### 芯片信息
- **型号**: XU316-1024-QF60B-C32
- **封装**: QF60B (60-pin QFN, 7x7mm, 0.4mm pitch)
- **SRAM**: 1024KB (512KB per tile)
- **Flash**: W25Q16JVSSIQ (16Mbit SPI Flash)

### 时钟配置
| 时钟源 | 频率 | 用途 | 连接引脚 |
|--------|------|------|----------|
| OCXO 1 | 24 MHz | 系统时钟 (XIN) | XIN |
| OCXO 2 | 49.1520 MHz | 48kHz系列采样率 | 引脚11 (通过非门) |
| OCXO 3 | 45.1584 MHz | 44.1kHz系列采样率 | 引脚11 (通过非门) |

### 输出接口
- **HDMI**: I2S/DSD 信号输出至外部 DAC
- 外部 DAC 自动检测输入格式和采样率

## 功能特性

### PCM 支持
| 特性 | 规格 |
|------|------|
| 采样率 | 44.1kHz ~ 768kHz |
| 位深 | 16/24/32-bit |
| 格式 | I2S |

### DSD 支持

#### 原生 DSD (Native DSD)
| DSD 速率 | USB 采样率 | DSD bit clock | 状态 |
|----------|------------|---------------|------|
| DSD64 | 88.2 kHz | 2.8224 MHz | ✓ 稳定支持 |
| DSD128 | 176.4 kHz | 5.6448 MHz | ✓ 稳定支持 |
| DSD256 | 352.8 kHz | 11.2896 MHz | ✓ 稳定支持 |
| DSD512 | 705.6 kHz | 22.5792 MHz | ✓ 稳定支持 |
| DSD1024 | 1411.2 kHz | 45.1584 MHz | ⚠ 实验性 |

#### DoP (DSD over PCM)
| DSD 速率 | USB 采样率 | 有效载荷 | 状态 |
|----------|------------|----------|------|
| DSD64 | 176.4 kHz | 16-bit/样本 | ✓ 支持 |
| DSD128 | 352.8 kHz | 16-bit/样本 | ✓ 支持 |
| DSD256 | 705.6 kHz | 16-bit/样本 | ✓ 支持 |
| DSD512 | 1411.2 kHz | 16-bit/样本 | ⚠ 实验性 |

### DSD1024 限制说明

DSD1024 是实验性功能，存在以下限制：

1. **USB 带宽限制**
   - 原生 DSD1024 需要 1411.2kHz USB 采样率
   - 接近 USB 2.0 高速 ISO 端点带宽极限
   - 需要高质量 USB 主机控制器

2. **驱动支持**
   - Windows: 需要 XMOS/Thesycon 官方驱动 (支持 768kHz+)
   - macOS: 原生不支持 1411.2kHz，需要专用驱动
   - Linux: 需要配置支持高采样率

3. **外部 DAC 要求**
   - DAC 必须支持 45.1584MHz DSD 时钟输入
   - DSD 数据线带宽需满足 45MHz+

### 其他特性
- USB 音频类 2.0 (UAC2.0)
- 异步模式 (Async Mode)
- 高带宽 USB ISO 端点

## 引脚配置

### Tile[0] 端口
| 端口名称 | XS1端口 | 功能说明 |
|----------|---------|----------|
| PORT_CLK_SEL | 1E | 时钟选择输出 |
| PORT_CLK_LOCK_441 | 1F | 44.1kHz时钟锁定 (可选) |
| PORT_CLK_LOCK_48 | 1G | 48kHz时钟锁定 (可选) |

### Tile[1] 端口
| 端口名称 | XS1端口 | 功能说明 | HDMI引脚 |
|----------|---------|----------|----------|
| PORT_MCLK_IN | 1D | 主时钟输入 | - |
| PORT_I2S_LRCLK | 1B | I2S 左右时钟 | HDMI数据线 |
| PORT_I2S_BCLK | 1C | I2S 位时钟 | HDMI数据线 |
| PORT_I2S_DAC0 | 1P | 数据输出0 | HDMI数据线 |
| PORT_I2S_DAC1 | 1O | 数据输出1 | HDMI数据线 |
| PORT_MUTE | 1I | 硬件静音 | - |

**注意**: 请根据实际 PCB 布局确认端口映射。QF60B 封装引脚定义请参考 XU316-1024-QF60B 数据手册。

## 构建配置

### 主配置 (推荐)
```
2AMx2o2xxxxxd_hibw
```
- 音频类 2.0, 异步, I2S 主机
- 2通道输出
- PCM 最高 768kHz, 32-bit
- DSD 最高 DSD512 (原生 + DoP)
- 高带宽 USB

### DSD1024 实验性配置
```
2AMx2o2xxxxxd_dsd1024
```
- 音频类 2.0, 异步, I2S 主机
- 2通道输出
- PCM 最高 768kHz, 32-bit
- DSD 最高 DSD1024 (仅原生模式)
- **警告**: 需要专用驱动和 DAC 支持

### 其他配置
| 配置名 | 说明 |
|--------|------|
| `2AMx2o2xxxxxd` | 标准配置, PCM 384kHz, DSD128 |
| `2AMx2o2xxxxxd_dop` | 仅 DoP 模式 |
| `2ASx2o2xxxxxd` | I2S 从机模式 |

## 编译方法

```bash
export XMOS_CMAKE_PATH=/path/to/xmos_cmake
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
cmake --build . --config 2AMx2o2xxxxxd_hibw
```

## 时钟切换说明

```
                    +-----+
49.152MHz OCXO ----|     |
                   | 非  |---- 引脚11 (PORT_MCLK_IN)
45.1584MHz OCXO ---| 门  |
                    +-----+
                       ↑
                       |
              PORT_CLK_SEL
```

- `PORT_CLK_SEL = 0`: 选择 49.152MHz (48kHz系列)
- `PORT_CLK_SEL = 1`: 选择 45.1584MHz (44.1kHz系列/DSD)

## 文件结构

```
app_usb_aud_i2s_dsd_out/
├── CMakeLists.txt              # 构建配置
├── README.md                   # 本文档
└── src/
    ├── core/
    │   ├── xua_conf.h          # 主配置
    │   ├── xua_conf_globals.h  # 全局声明
    │   └── usb_i2s_dsd_board.xn # 硬件描述
    └── extensions/
        ├── audiohw.xc          # 时钟切换
        └── audiostream.xc      # 流状态回调
```

## 许可证

Copyright 2022-2025 XMOS LIMITED
本软件受 XMOS 公共许可证版本 1 的条款约束。
