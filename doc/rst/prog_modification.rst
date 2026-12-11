Adding custom code
==================

The flexibility of the `XMOS USB Audio Reference Design` software is such that the reference applications
can be modified to change the feature set or add extra functionality.
Any part of the software can be altered since full source code is supplied.

.. note::

   The reference designs have been verified against a variety of host operating systems at different samples rates.
   Modifications to the code may invalidate the results of this verification and fully retesting the resulting software is strongly recommended.

.. note::

   Developers are encouraged to use a version control system, i.e. `GIT`, to track changes to the
   codebase, however, this is beyond the scope of this document.

The general steps to producing a custom codebase are as follows:

#. Make a copy of the reference application directory (e.g. ``app_usb_aud_xk_316_mc`` or ``app_usb_aud_xk_216_mc``)
   to a separate directory with a different name. For a new board, see
   :ref:`usb_audio_porting` for how to choose and adapt a starting application.

#. Set application options in ``xua_conf.h``. Add hardware initialisation, codec
   code and custom tasks in the application using the hooks described below.
   Keep the shared libraries as dependencies so they can be updated separately.

#. Rebuild and :ref:`run the firmware <quick_start_running>` for testing.

.. note::

    Whilst a developer may directly change the code in ``main.xc`` to add custom tasks this may not always
    be desirable. Doing this may make taking updates from `XMOS` non-trivial (the same can be said for any
    custom modifications to any core libraries). Since adding tasks is considered reasonably common, customisation
    defines ``USER_MAIN_TASKS``, ``USER_MAIN_DECLARATIONS`` and ``USER_MAIN_GLOBALS`` are made
    available. Alternatively "optional" headers file can be used to add custom tasks and declarations,
    these should be named as follows and placed in the application source tree:
    ``xua_conf_tasks.h``, ``xua_conf_globals.h`` and ``xua_conf_declarations.h``

    An example usage is shown in ``app_usb_aud_xk_316_mc/src/core/xua_conf_tasks.h`` and
    ``app_usb_aud_xk_316_mc/src/core/xua_conf_globals.h``
    In reality the developer must weigh up the inconvenience of using these defines or header files
    versus the inconvenience of merging updates from `XMOS` into a modified codebase.

.. _usb_audio_porting:

Porting to custom hardware
--------------------------

Choose a starting application
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Get the source as described in :ref:`quick_start_firmware`. Use the XTC Tools
version and library dependencies for that release or revision.

Start with :ref:`app_usb_aud_template` for a new XCORE.AI board. If a reference
application already matches your USB, audio and clock arrangement, adapt that
application instead. For XCORE-200, use a matching reference application;
the template targets XCORE.AI. The
`lib_board_support guide <https://www.xmos.com/libraries/lib_board_support>`_
describes the reference boards and their codecs, clocks and ports.

If you have the matching reference board, first build and run an unmodified
configuration from :ref:`quick_start_building`. Verify USB enumeration and
audio playback or capture so you have a working baseline.

Describe the target
~~~~~~~~~~~~~~~~~~~

Use the board schematic and device datasheet to set the part, package,
oscillator, boot flash and named ports in the application's XN file.
In the template, edit ``src/core/custom_board.xn``. If you rename the file,
update ``APP_HW_TARGET`` in the application's ``CMakeLists.txt``.

Place each named port on the tile that runs its task. For example, the
template puts USB on tile 0 and the audio I/O on tile 1. The beginning of
the tile 1 definition shows the audio master clock and I²S port names:

.. literalinclude:: ../../app_usb_aud_template/src/core/custom_board.xn
   :language: xml
   :start-at: <Tile Number="1"
   :end-at: Name="PORT_I2S_DAC0"
   :dedent: 10

If USB and audio run on different tiles and the feedback configuration
requires the audio master clock on the USB tile, route it there and name
that port ``PORT_MCLK_IN_USB``. Check **Code Location** and **Core hardware
resources** in the `lib_xua guide <https://www.xmos.com/libraries/lib_xua>`_,
and **Resource Usage** in the
`lib_xud guide <https://www.xmos.com/libraries/lib_xud>`_ for USB ports and
thread requirements.

Configure the application
~~~~~~~~~~~~~~~~~~~~~~~~~

Set the Audio Class, USB and I²S/TDM channel counts, master clock frequencies,
and audio interface options for the board. See :ref:`sec_xua_conf_api`.
Check both ``xua_conf.h`` and the selected build's compiler flags when
changing options. Start with the smallest configuration that exercises
the required audio paths.

Implement codec reset, configuration and sample-rate changes in the
application's ``AudioHwInit()`` and ``AudioHwConfig()`` hooks. See
:doc:`api_user_functions` and the template's
``src/extensions/audiohw.xc``. If the codec is configured over I²C, place the
I²C task on the tile with its ports and access it from the audio tile using
the application extension headers described above. Keep custom board code
in the application rather than modifying ``lib_board_support``.

Set ``XUA_POWERMODE`` to match the board. For a self-powered board, follow
**VBUS monitoring** in the lib_xud guide. Use the lib_xua guide's
**Strings and IDs** and **DFU** sections to configure the product's authorised
VID/PID and, if DFU is enabled, its DFU PID and flash settings. Follow the
DFU documentation for the library versions selected by your release.

Bring up the board
~~~~~~~~~~~~~~~~~~

#. Build and :ref:`run the application from RAM <quick_start_running>`.
   Confirm that it enumerates at the intended USB speed and Audio Class.
   The template does not initialise an external codec as supplied.
#. Test :ref:`playback and capture <quick_start_play_audio>` as applicable,
   then change sample rate. If USB enumerates but audio does not work, check
   codec initialisation and measure MCLK, BCLK and the frame clock against
   the configured audio mode.
#. Test USB disconnect and suspend/resume on the target. If the product boots
   from flash, verify standalone boot. If it supports DFU, verify a firmware
   update using the product configuration.

The following examples cover other application changes.

Example: Changing output format
-------------------------------

Customising the digital output format may be required, for example, to support a CODEC that expects sample data right-justified with respect to the word clock.

To achieve this, alter the main audio driver loop in ``xua_audiohub.xc``. After making the alteration, re-test the functionality to ensure proper operation.

Hint, a naive approach would simply include right-shifting the audio data by 7 bits before it is output to the port. This
would of course lose LSB data depending on the sample-depth.

Example: Adding DSP to the output stream
----------------------------------------

For per-sample DSP, implement ``UserBufferManagement()`` in the application.
``XUA_AudioHub()`` calls it at the USB Audio sample rate, with one sample per
channel in each array. Modify ``sampsFromUsbToAudio`` in place for playback
processing, or ``sampsFromAudioToUsb`` for capture processing.

For example, add the following C code to an application configured for
two-channel PCM playback to swap its left and right channels. If the
application already implements the callback, add the processing there.

.. code-block:: c

   #include "xua_audiohub.h"

   void UserBufferManagement(unsigned sampsFromUsbToAudio[],
                             unsigned sampsFromAudioToUsb[])
   {
       (void)sampsFromAudioToUsb;

       unsigned left = sampsFromUsbToAudio[0];
       sampsFromUsbToAudio[0] = sampsFromUsbToAudio[1];
       sampsFromUsbToAudio[1] = left;
   }

For stateful DSP, use ``UserBufferManagementInit()`` to initialise or reset
state for the supplied sample rate. See :ref:`usb_audio_sample_processing`
for both callback signatures.

The callback runs on the audio I/O task, so keep its work bounded and avoid
blocking. Check the timing at the highest sample rate and channel count the
application supports. If the processing does not fit in that budget, run it
in a separate task and account for the thread, buffer and latency costs.
The audio task still needs a processed frame by each output deadline.

