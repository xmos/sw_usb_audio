// Copyright 2012-2025 XMOS LIMITED.
// This Software is subject to the terms of the XMOS Public Licence: Version 1.

/**
 * @file       xua_conf.h
 * @brief      USB-I2S/DSD 输出设备配置
 *
 * 硬件平台:
 *   - 芯片: XU316-1024-QF60B-C32 (QF60B封装, 60-pin QFN, 7x7mm, 1024KB SRAM)
 *   - 系统时钟: 24MHz OCXO (XIN引脚)
 *   - 音频时钟: 49.152MHz OCXO (48kHz系列)
 *   - 音频时钟: 45.1584MHz OCXO (44.1kHz系列)
 *
 * 功能特性:
 *   - PCM: 最高 768kHz, 32位
 *   - DSD: DSD64 ~ DSD512 (原生 + DoP)
 *   - DoP: DSD over PCM 协议支持
 *
 * DSD1024 限制说明:
 *   原生 DSD1024 需要 1411.2kHz USB 采样率,接近 USB 2.0 高速带宽极限。
 *   实际支持取决于:
 *   1. USB 主机控制器带宽分配
 *   2. 外部 DAC 的 DSD 时钟处理能力
 *   3. Windows 需要 XMOS 官方驱动 (Thesycon) 支持 768kHz+
 */

#ifndef _XUA_CONF_H_
#define _XUA_CONF_H_

#include "../../../shared/version.h"

/*
 * 设备配置选项,用于覆盖 lib_xua/api/xua_conf_default.h 中的默认定义
 *
 * 可以通过修改此文件来自定义构建配置
 */

/* ============================================================
 * 基本功能配置
 * ============================================================ */

/* 启用/禁用 MIDI - 默认禁用 */
#ifndef MIDI
#define MIDI               (0)
#endif

/* 启用/禁用 S/PDIF 输出 - 默认禁用 */
#ifndef XUA_SPDIF_TX_EN
#define XUA_SPDIF_TX_EN    (0)
#endif

/* 启用/禁用 S/PDIF 输入 - 默认禁用 */
#ifndef XUA_SPDIF_RX_EN
#define XUA_SPDIF_RX_EN    (0)
#endif

/* 启用/禁用 ADAT 输出 - 默认禁用 */
#ifndef XUA_ADAT_TX_EN
#define XUA_ADAT_TX_EN     (0)
#endif

/* 启用/禁用 ADAT 输入 - 默认禁用 */
#ifndef XUA_ADAT_RX_EN
#define XUA_ADAT_RX_EN     (0)
#endif

/* 启用/禁用 混音器 - 纯输出设备默认禁用 */
#ifndef MIXER
#define MIXER              (0)
#endif

/* 混音器混音数量 - 默认为0 (禁用) */
#ifndef MAX_MIX_COUNT
#define MAX_MIX_COUNT      (0)
#endif

/* 音频类版本 - 默认 2.0 (支持高分辨率) */
#ifndef AUDIO_CLASS
#define AUDIO_CLASS        (2)
#endif

/* ============================================================
 * 通道数配置
 * ============================================================ */

/* I2S DAC 输出通道数 - 2通道立体声输出 */
#ifndef I2S_CHANS_DAC
#define I2S_CHANS_DAC      (2)
#endif

/* I2S ADC 输入通道数 - 纯输出设备为0 */
#ifndef I2S_CHANS_ADC
#define I2S_CHANS_ADC      (0)
#endif

/* USB 流通道数 - 仅输出设备 */
#ifndef NUM_USB_CHAN_IN
#define NUM_USB_CHAN_IN    (0)  /* 设备到主机 - 无输入 */
#endif

#ifndef NUM_USB_CHAN_OUT
#define NUM_USB_CHAN_OUT   (I2S_CHANS_DAC)  /* 主机到设备 */
#endif

/* ============================================================
 * DSD 输出配置
 * ============================================================ */

/* DSD DAC 输出通道数 - 2通道立体声 DSD 输出 */
#ifndef DSD_CHANS_DAC
#define DSD_CHANS_DAC      (2)
#endif

/* 原生 DSD 模式 - 设为1启用原生DSD, 设为0仅使用DoP
 * 注意: 当 DSD_CHANS_DAC > 0 时 DoP 始终启用 */
#ifndef NATIVE_DSD
#define NATIVE_DSD         (1)
#endif

/* ============================================================
 * 音频频率配置
 * ============================================================ */

/*
 * 外部 OCXO 时钟配置
 *
 * 硬件使用两颗高精度 OCXO:
 *   - 49.1520 MHz  -> 48kHz 系列 (48, 96, 192, 384, 768 kHz)
 *   - 45.1584 MHz  -> 44.1kHz 系列 (44.1, 88.2, 176.4, 352.8, 705.6 kHz)
 *
 * 时钟选择通过非门电路切换,由软件控制
 */

/* 主时钟频率定义 (Hz) */
/* 48kHz 系列主时钟: 49.152 MHz */
#ifndef MCLK_48
#define MCLK_48            (49152000)
#endif

/* 44.1kHz 系列主时钟: 45.1584 MHz */
#ifndef MCLK_441
#define MCLK_441           (45158400)
#endif

/* 最低采样频率 */
#ifndef MIN_FREQ
#define MIN_FREQ           (44100)
#endif

/* 最高采样频率 - 768kHz 高分辨率 PCM */
#ifndef MAX_FREQ
#define MAX_FREQ           (768000)
#endif

/* ============================================================
 * I2S 位深配置
 * ============================================================ */

/* I2S 每采样位数 - 32位支持 */
#ifndef XUA_I2S_N_BITS
#define XUA_I2S_N_BITS     (32)
#endif

/* ============================================================
 * 功能 Tile 分配
 * ============================================================ */

#define XUA_XUD_TILE_NUM           (0)   /* USB 运行的 Tile */
#define XUA_PLL_REF_TILE_NUM       (0)   /* PLL 参考 Tile */

#define XUA_AUDIO_IO_TILE_NUM      (1)   /* 音频 I/O Tile */
#define XUA_MIDI_TILE_NUM          (1)   /* MIDI Tile (未使用) */

/* ============================================================
 * USB 描述符字符串和 ID 配置
 * ============================================================ */

#define VENDOR_ID          (0x20B1)       /* XMOS VID */
#ifndef PID_AUDIO_2
#define PID_AUDIO_2        (0x0001)       /* 自定义 PID - UAC2.0 */
#endif
#ifndef PID_AUDIO_1
#define PID_AUDIO_1        (0x0002)       /* 自定义 PID - UAC1.0 */
#endif

#ifndef DFU_PID
#if (AUDIO_CLASS == 1)
#define DFU_PID             (0xD000 + PID_AUDIO_1)
#else
#define DFU_PID             (0xD000 + PID_AUDIO_2)
#endif
#endif

/* 产品描述字符串 */
#define PRODUCT_STR_A2     "USB-I2S/DSD Output (UAC2.0)"
#define PRODUCT_STR_A1     "USB-I2S/DSD Output (UAC1.0)"

/* ============================================================
 * 电源配置
 * ============================================================ */

/* 板卡电源来源 - 默认总线供电 */
#ifndef XUA_POWERMODE
#define XUA_POWERMODE      XUA_POWERMODE_BUS
#endif

/* ============================================================
 * HID 控制
 * ============================================================ */

/* 启用/禁用 示例 HID 代码 - 默认禁用 */
#ifndef HID_CONTROLS
#define HID_CONTROLS       (0)
#endif

/* ============================================================
 * 高带宽配置 (768kHz 和 DSD1024 支持)
 * ============================================================ */

/* 启用高带宽 ISO 端点以支持 768kHz PCM 和 DSD1024 */
#ifndef XUD_USB_ISO_MAX_TXNS_PER_MICROFRAME
#define XUD_USB_ISO_MAX_TXNS_PER_MICROFRAME (2)
#endif

/* ============================================================
 * 外部时钟配置
 * ============================================================ */

/* 标记使用外部可切换时钟源 */
#define XUA_EXTERNAL_CLK_SELECT    (1)

#endif /* _XUA_CONF_H_ */
