# The TARGET variable determines what target system the application is
# compiled for. It either refers to an XN file in the source directories
# or a valid argument for the --target option when compiling.

TARGET = usb_i2s_dsd_board.xn
APP_NAME =

# The flags passed to xcc when building the application
# The EXTRA_BUILD_FLAGS variable can be used on the xmake command line to add options
BUILD_FLAGS    = $(EXTRA_BUILD_FLAGS) -fcomment-asm -Xmapper --map -Xmapper MAPFILE -Wall -O3 -report \
				 -lquadflash -g -fxscope -DXSCOPE \
				 -DADAT_TX_USE_SHARED_BUFF=1

# The USED_MODULES variable lists other module used by the application. These
# modules will extend the SOURCE_DIRS, INCLUDE_DIRS and LIB_DIRS variables.
# Modules are expected to be in the directory above the BASE_DIR directory.
USED_MODULES = lib_xua lib_i2c lib_board_support

# Build config naming scheme:

# Audio Class:  1 or 2
# Sync Mode     A(sync), S(ync) or (a)D(aptive)
# I2S           M(aster), S(lave) or X (I2S disabled)
# Input         enabled: i (channelcount)
# Output        enabled: o (channelcount)
# MIDI          enabled: m, disabled: x
# SPDIF in      enabled: s, disabled: x
# SPDIF out     enabled: s, disabled: x
# ADAT in       enabled: a, disabled: x
# ADAT out      enabled: a, disabled: x
# DSD out       enabled: d, disabled: x
# e.g. 2AMx2o2xxxxxd: Audio class 2.0, Asynchronous, I2S Master, no input, 2xOutput, DSD enabled

# ============================================================================
# 主配置: USB-I2S/DSD 输出 (高分辨率)
# 支持: PCM 最高 768kHz/32-bit, DSD 最高 DSD512, DoP
# ============================================================================
XCC_FLAGS_2AMx2o2xxxxxd_hibw = $(BUILD_FLAGS) -DNUM_USB_CHAN_IN=0 -DNUM_USB_CHAN_OUT=2 \
							   -DI2S_CHANS_DAC=2 -DI2S_CHANS_ADC=0 -DDSD_CHANS_DAC=2 \
							   -DNATIVE_DSD=1 -DMAX_FREQ=768000 -DMIN_FREQ=44100 \
							   -DXUA_I2S_N_BITS=32 -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2 \
							   -DMIXER=0
INCLUDE_ONLY_IN_2AMx2o2xxxxxd_hibw =

# ============================================================================
# 实验性配置: DSD1024 支持
# 支持: PCM 最高 768kHz/32-bit, DSD 最高 DSD1024 (仅原生模式)
# 警告: 需要 USB 主机支持 1411.2kHz 采样率
# ============================================================================
XCC_FLAGS_2AMx2o2xxxxxd_dsd1024 = $(BUILD_FLAGS) -DNUM_USB_CHAN_IN=0 -DNUM_USB_CHAN_OUT=2 \
								   -DI2S_CHANS_DAC=2 -DI2S_CHANS_ADC=0 -DDSD_CHANS_DAC=2 \
								   -DNATIVE_DSD=1 -DMAX_FREQ=1411200 -DMIN_FREQ=44100 \
								   -DXUA_I2S_N_BITS=32 -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2 \
								   -DMIXER=0
INCLUDE_ONLY_IN_2AMx2o2xxxxxd_dsd1024 =

# ============================================================================
# 标准配置: USB-I2S/DSD 输出 (最高 384kHz)
# 支持: PCM 最高 384kHz/32-bit, DSD 最高 DSD128
# ============================================================================
XCC_FLAGS_2AMx2o2xxxxxd = $(BUILD_FLAGS) -DNUM_USB_CHAN_IN=0 -DNUM_USB_CHAN_OUT=2 \
						  -DI2S_CHANS_DAC=2 -DI2S_CHANS_ADC=0 -DDSD_CHANS_DAC=2 \
						  -DNATIVE_DSD=1 -DMAX_FREQ=384000 -DMIN_FREQ=44100 \
						  -DXUA_I2S_N_BITS=32 -DMIXER=0
INCLUDE_ONLY_IN_2AMx2o2xxxxxd =

# ============================================================================
# DoP 专用配置: USB-I2S/DSD 输出 (仅 DoP 模式)
# 支持: PCM 最高 768kHz/32-bit, DSD 通过 DoP 协议
# ============================================================================
XCC_FLAGS_2AMx2o2xxxxxd_dop = $(BUILD_FLAGS) -DNUM_USB_CHAN_IN=0 -DNUM_USB_CHAN_OUT=2 \
							   -DI2S_CHANS_DAC=2 -DI2S_CHANS_ADC=0 -DDSD_CHANS_DAC=2 \
							   -DNATIVE_DSD=0 -DMAX_FREQ=768000 -DMIN_FREQ=44100 \
							   -DXUA_I2S_N_BITS=32 -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2 \
							   -DMIXER=0
INCLUDE_ONLY_IN_2AMx2o2xxxxxd_dop =

# ============================================================================
# I2S 从机配置: USB-I2S/DSD 输出 (外部时钟主机)
# 外部 DAC 提供主时钟和位时钟
# ============================================================================
XCC_FLAGS_2ASx2o2xxxxxd = $(BUILD_FLAGS) -DNUM_USB_CHAN_IN=0 -DNUM_USB_CHAN_OUT=2 \
						  -DI2S_CHANS_DAC=2 -DI2S_CHANS_ADC=0 -DCODEC_MASTER=1 \
						  -DDSD_CHANS_DAC=2 -DNATIVE_DSD=1 -DMAX_FREQ=384000 -DMIN_FREQ=44100 \
						  -DXUA_I2S_N_BITS=32 -DMIXER=0
INCLUDE_ONLY_IN_2ASx2o2xxxxxd =

# ============================================================================
# 纯 PCM 配置: USB-I2S 输出 (无 DSD)
# 支持: PCM 最高 768kHz/32-bit
# ============================================================================
XCC_FLAGS_2AMx2o2xxxxxx_hibw = $(BUILD_FLAGS) -DNUM_USB_CHAN_IN=0 -DNUM_USB_CHAN_OUT=2 \
							    -DI2S_CHANS_DAC=2 -DI2S_CHANS_ADC=0 -DDSD_CHANS_DAC=0 \
							    -DMAX_FREQ=768000 -DMIN_FREQ=44100 -DXUA_I2S_N_BITS=32 \
							    -DXUD_USB_ISO_MAX_TXNS_PER_MICROFRAME=2 -DMIXER=0
INCLUDE_ONLY_IN_2AMx2o2xxxxxx_hibw =

#=============================================================================
# The following part of the Makefile includes the common build infrastructure
# for compiling XMOS applications. You should not need to edit below here.

XMOS_MAKE_PATH ?= ../..
include $(XMOS_MAKE_PATH)/xcommon/module_xcommon/build/Makefile.common
