/**
 * @file       audiostream.xc
 * @brief      USB-I2S/DSD 输出设备音频流状态处理
 */

/**
 * @brief 音频流状态变化回调
 * @param inputActive  输入流活动状态 (1=活动, 0=停止)
 * @param outputActive 输出流活动状态 (1=活动, 0=停止)
 */
void UserAudioStreamState(int inputActive, int outputActive)
{
    /* 可根据需要添加流状态处理 */
}
