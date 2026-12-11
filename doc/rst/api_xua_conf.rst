
.. _sec_xua_conf_api:

Configuration defines
=====================

An application using the USB audio framework provided by ``lib_xua``  needs to be configured via
defines. Defaults for these defines are found in ``lib_xua`` in ``xua_conf_default.h``.

An application should override these defines in an optional ``xua_conf.h`` file or in the
``CMakeLists.txt`` for the relevant build configuration.

This section documents commonly used defines, for full listings and documentation see the ``lib_xua``.

Code location (tile)
--------------------

.. doxygendefine:: XUA_AUDIO_IO_TILE_NUM
.. doxygendefine:: XUA_XUD_TILE_NUM
.. doxygendefine:: XUA_MIDI_TILE_NUM
.. doxygendefine:: XUA_PLL_REF_TILE_NUM
.. doxygendefine:: XUA_SPDIF_TX_TILE_NUM

Channel counts
--------------

.. doxygendefine:: NUM_USB_CHAN_OUT
.. doxygendefine:: NUM_USB_CHAN_IN
.. doxygendefine:: I2S_CHANS_DAC
.. doxygendefine:: I2S_CHANS_ADC
.. doxygendefine:: DSD_CHANS_DAC

Frequencies and clocks
----------------------

.. doxygendefine:: MAX_FREQ
.. doxygendefine:: MIN_FREQ
.. doxygendefine:: MCLK_441
.. doxygendefine:: MCLK_48

Audio Class
-----------

.. doxygendefine:: AUDIO_CLASS

System feature configuration
----------------------------

MIDI
^^^^

.. doxygendefine:: MIDI
.. doxygendefine:: MIDI_RX_PORT_WIDTH

S/PDIF
^^^^^^

.. doxygendefine:: XUA_SPDIF_TX_EN
.. doxygendefine:: SPDIF_TX_INDEX
.. doxygendefine:: XUA_SPDIF_RX_EN
.. doxygendefine:: SPDIF_RX_INDEX

ADAT
^^^^

.. doxygendefine:: XUA_ADAT_TX_EN
.. doxygendefine:: ADAT_TX_INDEX
.. doxygendefine:: XUA_ADAT_RX_EN
.. doxygendefine:: ADAT_RX_INDEX

PDM Microphones
^^^^^^^^^^^^^^^

.. doxygendefine:: XUA_NUM_PDM_MICS

DFU
^^^

.. doxygendefine:: XUA_DFU_EN

HID
^^^

.. doxygendefine:: HID_CONTROLS


CODEC Interface
^^^^^^^^^^^^^^^

.. doxygendefine:: CODEC_MASTER

USB device configuration
------------------------

.. doxygendefine:: VENDOR_STR
.. doxygendefine:: VENDOR_ID
.. doxygendefine:: PRODUCT_STR
.. doxygendefine:: PRODUCT_STR_A2
.. doxygendefine:: PRODUCT_STR_A1
.. doxygendefine:: PID_AUDIO_1
.. doxygendefine:: PID_AUDIO_2
.. doxygendefine:: BCD_DEVICE

Volume control
--------------

.. doxygendefine:: OUTPUT_VOLUME_CONTROL
.. doxygendefine:: INPUT_VOLUME_CONTROL

Mixing parameters
-----------------

.. doxygendefine:: XUA_MIXER_EN
.. doxygendefine:: XUA_MAX_MIX_COUNT
.. doxygendefine:: XUA_MIX_INPUTS

Power
-----

.. doxygendefine:: XUA_POWERMODE
.. doxygendefine:: XUA_CHAN_BUFF_CTRL
.. doxygendefine:: XUA_LOW_POWER_NON_STREAMING
