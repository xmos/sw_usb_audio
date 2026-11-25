/**
 * @file       audiohw.xc
 * @brief      USB-I2S/DSD 输出设备音频硬件配置
 *
 * 硬件配置:
 *   - 芯片: XU316-1024-QF60B-C32 (QF60B封装, 60-pin QFN)
 *   - Flash: W25Q16JVSSIQ (16Mbit SPI Flash)
 *   - 系统时钟: 24MHz OCXO (XIN引脚)
 *   - 音频时钟: 49.152MHz OCXO (48kHz系列)
 *   - 音频时钟: 45.1584MHz OCXO (44.1kHz系列)
 *   - 时钟切换: 通过非门电路连接到引脚11
 *   - 输出接口: HDMI (I2S/DSD 信号输出至外部 DAC)
 *
 * 支持的配置:
 *   - PCM: 44.1kHz ~ 768kHz, 最高32位
 *   - DSD: DSD64/DSD128/DSD256/DSD512 (原生和DoP)
 *   - DSD1024: 仅原生模式 (实验性,需要USB主机支持)
 */
#include "xua.h"
#include <platform.h>
#include <xs1.h>

/* DSD 模式定义 (来自 lib_xua) */
#define DSD_MODE_OFF          0    /* PCM 模式 */
#define DSD_MODE_DOP          1    /* DoP 模式 */
#define DSD_MODE_NATIVE       2    /* 原生 DSD 模式 */

/* ============================================================
 * 端口定义 (来自XN文件)
 * ============================================================ */

/* 时钟选择控制 - 选择 49.152MHz 或 45.1584MHz */
on tile[0]: out port p_clk_sel = PORT_CLK_SEL;

/* 时钟锁定指示 (可选) */
on tile[0]: in  port p_clk_lock_441 = PORT_CLK_LOCK_441;
on tile[0]: in  port p_clk_lock_48  = PORT_CLK_LOCK_48;

/* 主时钟输入 (引脚11, tile[1]) */
on tile[1]: in  port p_mclk_in = PORT_MCLK_IN;

/* 硬件静音控制 */
on tile[1]: out port p_mute = PORT_MUTE;

/* ============================================================
 * 时钟频率定义
 * ============================================================ */

#define CLK_FREQ_48K_FAMILY    (49152000)   /* 49.152 MHz */
#define CLK_FREQ_441K_FAMILY   (45158400)   /* 45.1584 MHz */

#define CLK_SEL_48K_FAMILY     (0)          /* 选择 49.152MHz 时钟 */
#define CLK_SEL_441K_FAMILY    (1)          /* 选择 45.1584MHz 时钟 */

static unsigned g_current_clk_sel = 0xFF;

/* ============================================================
 * 辅助函数
 * ============================================================ */

/**
 * @brief 根据采样率和DSD模式选择时钟源
 *
 * 时钟选择规则:
 * - DSD 模式: 始终使用 45.1584MHz (44.1kHz系列)
 * - 44.1kHz 系列PCM: 使用 45.1584MHz
 * - 48kHz 系列PCM: 使用 49.152MHz
 */
static void select_clock_source(unsigned sampleFreq, unsigned dsdMode)
{
    unsigned clk_sel;

    if (dsdMode != DSD_MODE_OFF) {
        /* DSD 始终使用 44.1kHz 系列时钟 */
        clk_sel = CLK_SEL_441K_FAMILY;
    }
    else if ((sampleFreq % 44100) == 0 || (sampleFreq % 11025) == 0) {
        clk_sel = CLK_SEL_441K_FAMILY;
    } else {
        clk_sel = CLK_SEL_48K_FAMILY;
    }

    if (clk_sel != g_current_clk_sel) {
        p_clk_sel <: clk_sel;
        g_current_clk_sel = clk_sel;
        delay_milliseconds(5);
    }
}

/**
 * @brief 获取 DSD 速率
 *
 * DSD 速率与 USB 采样率映射:
 *
 * 原生 DSD (Native):
 * | DSD 速率 | USB 采样率 | DSD bit clock |
 * |----------|------------|---------------|
 * | DSD64    | 88.2 kHz   | 2.8224 MHz    |
 * | DSD128   | 176.4 kHz  | 5.6448 MHz    |
 * | DSD256   | 352.8 kHz  | 11.2896 MHz   |
 * | DSD512   | 705.6 kHz  | 22.5792 MHz   |
 * | DSD1024  | 1411.2 kHz | 45.1584 MHz   |
 *
 * DoP (DSD over PCM):
 * | DSD 速率 | USB 采样率 | 有效载荷      |
 * |----------|------------|---------------|
 * | DSD64    | 176.4 kHz  | 16-bit/样本   |
 * | DSD128   | 352.8 kHz  | 16-bit/样本   |
 * | DSD256   | 705.6 kHz  | 16-bit/样本   |
 * | DSD512   | 1411.2 kHz | 16-bit/样本   |
 *
 * @param samFreq  USB 采样率
 * @param dsdMode  DSD 模式 (DSD_MODE_NATIVE 或 DSD_MODE_DOP)
 * @return DSD 速率 (64, 128, 256, 512, 1024), 或 0 表示不支持
 */
static unsigned get_dsd_rate(unsigned samFreq, unsigned dsdMode)
{
    if (dsdMode == DSD_MODE_OFF) {
        return 0;
    }

    if (dsdMode == DSD_MODE_NATIVE) {
        /* 原生 DSD: USB rate = DSD rate / 32 */
        switch (samFreq) {
            case 88200:   return 64;
            case 176400:  return 128;
            case 352800:  return 256;
            case 705600:  return 512;
            case 1411200: return 1024;  /* DSD1024 (实验性) */
            default:      return 0;
        }
    } else {
        /* DoP: USB rate = DSD rate / 8 */
        switch (samFreq) {
            case 176400:  return 64;
            case 352800:  return 128;
            case 705600:  return 256;
            case 1411200: return 512;   /* DoP DSD512 (实验性) */
            default:      return 0;
        }
    }
}

/* ============================================================
 * API 函数实现
 * ============================================================ */

/**
 * @brief 音频硬件初始化
 *
 * 在设备启动时调用一次
 */
void AudioHwInit()
{
    g_current_clk_sel = 0xFF;
    select_clock_source(48000, DSD_MODE_OFF);

    /* 静音状态 */
    p_mute <: 1;

    /* 外部 DAC 通过 HDMI 接口连接,无需初始化 */

    /* 延时后解除静音 */
    delay_milliseconds(50);
    p_mute <: 0;
}

/**
 * @brief 音频硬件配置
 *
 * 在采样率改变或 DSD 模式切换时调用
 *
 * @param samFreq      采样率 (Hz)
 * @param mClk         主时钟频率 (Hz)
 * @param dsdMode      DSD 模式 (DSD_MODE_OFF/NATIVE/DOP)
 * @param sampRes_DAC  DAC 采样分辨率 (bits)
 * @param sampRes_ADC  ADC 采样分辨率 (bits)
 */
void AudioHwConfig(unsigned samFreq, unsigned mClk, unsigned dsdMode,
                   unsigned sampRes_DAC, unsigned sampRes_ADC)
{
    unsigned dsd_rate;

    p_mute <: 1;
    select_clock_source(samFreq, dsdMode);

    if (dsdMode == DSD_MODE_OFF) {
        /* PCM 模式 - I2S 信号通过 HDMI 输出 */
        /* 时钟和格式由 XMOS 生成,外部 DAC 自动同步 */
    } else {
        /* DSD 模式 */
        dsd_rate = get_dsd_rate(samFreq, dsdMode);

        if (dsd_rate == 0) {
            return;
        }

        /* DSD 数据通过 HDMI 输出,外部 DAC 自动检测模式 */
        /* 注意: DSD1024 需要 DAC 支持 45.1584MHz DSD clock */
    }

    delay_milliseconds(10);
    p_mute <: 0;
}

/**
 * @brief 音频流状态变化回调
 *
 * @param inputActive   输入流活动状态 (1=活动, 0=停止)
 * @param outputActive  输出流活动状态 (1=活动, 0=停止)
 */
void UserAudioStreamState(int inputActive, int outputActive)
{
    /* 可根据需要添加流状态处理 */
}

/**
 * @brief USB 挂起时进入低功耗模式
 */
void XUA_UserSuspendPowerDown(void)
{
    p_mute <: 1;
}

/**
 * @brief USB 唤醒时退出低功耗模式
 */
void XUA_UserResumePowerUp(void)
{
    delay_milliseconds(10);
    p_mute <: 0;
}
