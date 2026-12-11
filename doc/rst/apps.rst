
|newpage|

**********************
USB Audio applications
**********************

The reference applications supplied in ``sw_usb_audio`` use the framework provided in ``lib_xua`` and
provide qualified configurations of the framework which support, and are validated, on an accompanying
reference hardware platform.
Additionally, the ``app_usb_aud_template`` application is a minimal starting point for custom
hardware designs on XCORE.AI.

These reference design applications customise and extend this framework to provide the required functionality.
This document will now examine in detail how each of the provided applications customise and extend the framework.

The applications contained in this repo use ``lib_xua`` in a "code-less" manner. That is, they use
the ``main()`` function from ``lib_xua`` and customise the code-base as required using build time defines and by
providing implementations to the various required functions in order to support their hardware.

Refer to the `lib_xua documentation <https://www.xmos.com/libraries/lib_xua>`_
for details of the framework. For XK-EVK-XU316 hardware, see the
`lib_board_support documentation <https://www.xmos.com/libraries/lib_board_support>`_.
The ``app_usb_aud_xk_evk_xu316`` and ``app_usb_aud_xk_evk_xu316_extrai2s``
directories each contain a ``README.rst`` with application details.

.. toctree::

    app_316_mc
    app_216_mc
    app_usb_aud_template
