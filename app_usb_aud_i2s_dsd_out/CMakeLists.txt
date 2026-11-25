cmake_minimum_required(VERSION 3.21)
include($ENV{XMOS_CMAKE_PATH}/xcommon.cmake)

set(APP_INCLUDES src src/core src/extensions)
set(XMOS_SANDBOX_DIR ${CMAKE_CURRENT_LIST_DIR}/../..)
include(${CMAKE_CURRENT_LIST_DIR}/../deps.cmake)

# USB Audio 基础编译标志
set(SW_USB_AUDIO_FLAGS ${EXTRA_BUILD_FLAGS} -O3
                                            -report
                                            -lquadflash
                                            -g
                                            -Wall
                                            -fxscope
                                            -DADAT_TX_USE_SHARED_BUFF=1)

project(app_usb_aud_i2s_dsd_out)

set(APP_HW_TARGET usb_i2s_dsd_board.xn)

#
# 构建配置命名规则:
#
# 音频类:   1 或 2
# 同步模式: A(异步) 或 S(同步)
# I2S模式:  M(主机) 或 S(从机)
# 输入:     启用: i(通道数), 禁用: x
# 输出:     启用: o(通道数)
# MIDI:     启用: m, 禁用: x
# SPDIF输入: 启用: s, 禁用: x
# SPDIF输出: 启用: s, 禁用: x
# ADAT输入:  启用: a, 禁用: x
# ADAT输出:  启用: a, 禁用: x
# DSD输出:   启用: d, 禁用: x
#
# 例如: 2AMx2o2xxxxxd = 音频类2.0, 异步, I2S主机, 无输入, 2通道输出, DSD启用
#

# ============================================================================
# 主配置: USB-I2S/DSD 输出 (高分辨率)
# 音频类 2.0, 异步, I2S主机, 2通道输出, DSD启用
# 支持: PCM 最高 768kHz/32-bit, DSD 最高 DSD512, DoP
# 使用外部 OCXO 时钟: 49.152MHz 和 45.1584MHz
# ============================================================================
set(APP_COMPILER_FLAGS_2AMx2o2xxxxxd_hibw ${SW_USB_AUDIO_FLAGS}
                                           -DNUM_USB_CHAN_IN=0
                                           -DNUM_USB_CHAN_OUT=2
                                           -DI2S_CHANS_DAC=2
                                           -DI2S_CHANS_ADC=0
                                           -DDSD_CHANS_DAC=2
                                           -DNATIVE_DSD=1
                                           -DMAX_FREQ=768000
                                           -DMIN_FREQ=44100
                                           -DXUA_I2S_N_BITS=32
                                           -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2
                                           -DMIXER=0)

# ============================================================================
# 实验性配置: DSD1024 支持
# 音频类 2.0, 异步, I2S主机, 2通道输出, DSD启用
# 支持: PCM 最高 768kHz/32-bit, DSD 最高 DSD1024 (原生)
#
# 警告: DSD1024 需要 USB 主机支持 1411.2kHz 采样率
#       需要 XMOS/Thesycon 官方驱动
#       仅支持原生 DSD, 不支持 DoP
# ============================================================================
set(APP_COMPILER_FLAGS_2AMx2o2xxxxxd_dsd1024 ${SW_USB_AUDIO_FLAGS}
                                              -DNUM_USB_CHAN_IN=0
                                              -DNUM_USB_CHAN_OUT=2
                                              -DI2S_CHANS_DAC=2
                                              -DI2S_CHANS_ADC=0
                                              -DDSD_CHANS_DAC=2
                                              -DNATIVE_DSD=1
                                              -DMAX_FREQ=1411200
                                              -DMIN_FREQ=44100
                                              -DXUA_I2S_N_BITS=32
                                              -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2
                                              -DMIXER=0)

# ============================================================================
# 标准配置: USB-I2S/DSD 输出 (最高 384kHz)
# 音频类 2.0, 异步, I2S主机, 2通道输出, DSD启用
# 支持: PCM 最高 384kHz/32-bit, DSD 最高 DSD128
# ============================================================================
set(APP_COMPILER_FLAGS_2AMx2o2xxxxxd ${SW_USB_AUDIO_FLAGS}
                                      -DNUM_USB_CHAN_IN=0
                                      -DNUM_USB_CHAN_OUT=2
                                      -DI2S_CHANS_DAC=2
                                      -DI2S_CHANS_ADC=0
                                      -DDSD_CHANS_DAC=2
                                      -DNATIVE_DSD=1
                                      -DMAX_FREQ=384000
                                      -DMIN_FREQ=44100
                                      -DXUA_I2S_N_BITS=32
                                      -DMIXER=0)

# ============================================================================
# DoP 专用配置: USB-I2S/DSD 输出 (仅 DoP 模式)
# 音频类 2.0, 异步, I2S主机, 2通道输出, 仅 DoP
# 支持: PCM 最高 768kHz/32-bit, DSD 通过 DoP 协议
# 适用于不支持原生 DSD 的 DAC
# ============================================================================
set(APP_COMPILER_FLAGS_2AMx2o2xxxxxd_dop ${SW_USB_AUDIO_FLAGS}
                                          -DNUM_USB_CHAN_IN=0
                                          -DNUM_USB_CHAN_OUT=2
                                          -DI2S_CHANS_DAC=2
                                          -DI2S_CHANS_ADC=0
                                          -DDSD_CHANS_DAC=2
                                          -DNATIVE_DSD=0
                                          -DMAX_FREQ=768000
                                          -DMIN_FREQ=44100
                                          -DXUA_I2S_N_BITS=32
                                          -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2
                                          -DMIXER=0)

# ============================================================================
# I2S 从机配置: USB-I2S/DSD 输出 (外部时钟主机)
# 音频类 2.0, 异步, I2S从机, 2通道输出, DSD启用
# 外部 DAC 提供主时钟和位时钟
# ============================================================================
set(APP_COMPILER_FLAGS_2ASx2o2xxxxxd ${SW_USB_AUDIO_FLAGS}
                                      -DNUM_USB_CHAN_IN=0
                                      -DNUM_USB_CHAN_OUT=2
                                      -DI2S_CHANS_DAC=2
                                      -DI2S_CHANS_ADC=0
                                      -DCODEC_MASTER=1
                                      -DDSD_CHANS_DAC=2
                                      -DNATIVE_DSD=1
                                      -DMAX_FREQ=384000
                                      -DMIN_FREQ=44100
                                      -DXUA_I2S_N_BITS=32
                                      -DMIXER=0)

# ============================================================================
# 4通道配置: USB-I2S/DSD 输出 (4通道)
# 音频类 2.0, 异步, I2S主机, 4通道输出, DSD启用
# 适用于双 DAC 或平衡输出配置
# ============================================================================
set(APP_COMPILER_FLAGS_2AMx4o4xxxxxd_hibw ${SW_USB_AUDIO_FLAGS}
                                           -DNUM_USB_CHAN_IN=0
                                           -DNUM_USB_CHAN_OUT=4
                                           -DI2S_CHANS_DAC=4
                                           -DI2S_CHANS_ADC=0
                                           -DDSD_CHANS_DAC=4
                                           -DNATIVE_DSD=1
                                           -DMAX_FREQ=384000
                                           -DMIN_FREQ=44100
                                           -DXUA_I2S_N_BITS=32
                                           -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2
                                           -DMIXER=0)

# ============================================================================
# 纯 PCM 配置: USB-I2S 输出 (无 DSD)
# 音频类 2.0, 异步, I2S主机, 2通道输出, 无 DSD
# 支持: PCM 最高 768kHz/32-bit
# ============================================================================
set(APP_COMPILER_FLAGS_2AMx2o2xxxxxx_hibw ${SW_USB_AUDIO_FLAGS}
                                           -DNUM_USB_CHAN_IN=0
                                           -DNUM_USB_CHAN_OUT=2
                                           -DI2S_CHANS_DAC=2
                                           -DI2S_CHANS_ADC=0
                                           -DDSD_CHANS_DAC=0
                                           -DMAX_FREQ=768000
                                           -DMIN_FREQ=44100
                                           -DXUA_I2S_N_BITS=32
                                           -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2
                                           -DMIXER=0)

XMOS_REGISTER_APP()
