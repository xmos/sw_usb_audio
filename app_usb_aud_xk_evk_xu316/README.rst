XMOS XCORE.AI USB Audio
=======================

:scope: Example
:description: USB Audio application for the XCORE.AI Evaluation Kit
:keywords: USB, UAC
:boards: XK-EVK-XU316 (rev 2.0)

Overview
........

The firmware provides USB Audio Class 1.0 and 2.0 build configurations for the XMOS XCORE.AI device.

Note, this project only functions on revision 2 of the XK-EVK-XU316 board.
Early versions of the hardware require modifications to both the hardware and software to operate
correctly.

Key Features
............

The app_usb_aud_xk_evk_xu316 application is designed to run on the XK-EVK-XU316 XCORE.AI Evaluation Kit.
It uses the XMOS USB Audio framework to implement a USB Audio device with the following key features:

- USB Audio Class 1.0/2.0 compliant

- Fully Asynchronous operation

- 2 channels analogue input and 2 channels analogue output (Via I2S to 1 x Stereo CODECs)

- Supports for the following sample frequencies: 44.1, 48, 88.2, 96, 176.4, 192kHz

- Option for low power operation

Known Issues
............

- None.

See README in sw_usb_audio for general issues.

Support
.......

For all support issues please visit http://www.xmos.com/support

