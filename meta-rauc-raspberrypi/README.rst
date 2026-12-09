This README file contains information on the contents of the meta-rauc-raspberrypi layer.

Please see the corresponding sections below for details.

Dependencies
============

* URI: https://git.openembedded.org/bitbake (branch: 2.18)
* URI: https://git.openembedded.org/openembedded-core
* URI: https://git.yoctoproject.org/meta-yocto (meta-poky)
* URI: https://git.openembedded.org/meta-openembedded
  (meta-oe, meta-python, meta-networking, meta-filesystems)
* URI: https://github.com/rauc/meta-rauc
* URI: https://github.com/agherzan/meta-raspberrypi

Unless stated otherwise, use the ``wrynose`` branch of each layer.

Patches
=======

Please submit any patches against the meta-rauc-raspberrypi layer via GitHub
pull request on https://github.com/rauc/meta-rauc-community.

Maintainer: Leon Anavi <leon.anavi@konsulko.com>

Disclaimer
==========

Note that this is just an example layer that shows a few possible configuration
options how RAUC can be used.
Actual requirements may differ from project to projects and will probably need
a much different RAUC/bootloader/system configuration.

Also note that this layer is for demo purpose only and does not care about
migratability between different layer revision.

I. Quick Start With bitbake-setup
=================================

The easiest way to build the demo for Raspberry Pi 5 is bitbake-setup. The
configuration in ``bitbake-setup/rauc-raspberrypi.conf.json`` fetches
all required layers and creates a ready-to-use build directory::

   $ mkdir rauc-rpi
   $ cd rauc-rpi
   $ git clone -b 2.18 https://git.openembedded.org/bitbake
   $ ./bitbake/bin/bitbake-setup init --non-interactive \
       https://raw.githubusercontent.com/rauc/meta-rauc-community/wrynose/meta-rauc-raspberrypi/bitbake-setup/rauc-raspberrypi.conf.json \
       rauc-raspberrypi5
   $ . bitbake-builds/rauc-raspberrypi5/build/init-build-env
   $ bitbake core-image-base update-bundle

The build is configured with the following configuration fragments:

* ``machine/raspberrypi5``: sets ``MACHINE``
* ``distro/poky``: the Yocto Project reference distro
* ``meta-rauc-raspberrypi/rauc-demo``: the RAUC demo settings, including systemd
  (see ``conf/fragments/rauc-demo.conf``)
* ``core/yocto/root-login-with-empty-password``: allows root login without
  a password on the serial console and over ssh, for development only. Turn it
  off with ``bitbake-config-build disable-fragment
  core/yocto/root-login-with-empty-password``

The ``local.conf`` comes from the ``conf/templates/demo`` template of this
layer. It stops the build when disk space is low and sets
``LICENSE_FLAGS_ACCEPTED = "synaptics-killswitch commercial"``.
``synaptics-killswitch`` is required by the Raspberry Pi Wi-Fi/Bluetooth
firmware (see ``docs/ipcompliance.md`` in meta-raspberrypi) and
``commercial`` allows recipes with commercial license flags. Edit this line in
``conf/local.conf`` if you do not accept these licenses.

To build for another Raspberry Pi, switch the machine fragment, e.g.::

   $ bitbake-config-build enable-fragment machine/raspberrypi4-64

To update the layers later, run ``bitbake-setup update``.

II. Manual Setup
================

Alternatively, clone the dependencies listed above and add the layers::

   $ source oe-init-build-env
   $ bitbake-layers add-layer ../meta-openembedded/meta-oe \
       ../meta-openembedded/meta-python ../meta-openembedded/meta-networking \
       ../meta-openembedded/meta-filesystems ../meta-raspberrypi ../meta-rauc \
       ../meta-rauc-community/meta-rauc-raspberrypi

Set the ``MACHINE``, the distro and the demo settings of this layer with
configuration fragments::

   $ bitbake-config-build enable-fragment machine/raspberrypi5 \
       distro/poky meta-rauc-raspberrypi/rauc-demo

Accept the licenses of the Wi-Fi/Bluetooth firmware and of commercial
recipes in ``conf/local.conf``::

   LICENSE_FLAGS_ACCEPTED = "synaptics-killswitch commercial"

Build the image and the update bundle::

   $ bitbake core-image-base update-bundle

III. Flash & Run The Demo System
================================

You can either flash using bmaptool (recommended)::

  $ bmaptool copy /path/to/core-image-base-raspberrypi5.rootfs.wic.bz2 /dev/sdX

or bzcat::

  $ bzcat /path/to/core-image-base-raspberrypi5.rootfs.wic.bz2 | dd of=/dev/sdb

Then power-on the board and log in.
To see that RAUC is configured correctly and can interact with the bootloader,
run::

  # rauc status

IV. Build and Install The Demo Bundle
=====================================

To build the bundle, run::

  $ bitbake update-bundle

Copy the generated bundle to the target system via nc, scp or an attached USB stick.

On the target, you can then install the bundle::

  # rauc install /path/to/bundle.raucb

V. Over-the-Air Updates With GooseBit
=====================================

``core-image-base`` includes ``rauc-hawkbit-updater``, which polls a
`GooseBit <https://github.com/UpstreamDataInc/goosebit>`_ server through the
hawkBit DDI API and installs bundles with RAUC HTTP streaming. The updater
only ships a systemd unit, so it requires ``INIT_MANAGER = "systemd"`` (see
section II).

Start a GooseBit server (it listens on port 60053 by default) and point the
image at it in ``local.conf``::

  HAWKBIT_SERVER = "192.168.1.10:60053"

The device registers as ``${MACHINE}`` and reports ``hw_boardname =
${MACHINE}``, which GooseBit matches against the bundle's ``compatible``.
``HAWKBIT_TARGET_NAME`` overrides the device name.

To roll out an update, increase ``RAUC_BUNDLE_VERSION`` (SemVer, e.g.
``1.0.1``), run ``bitbake update-bundle``, upload
``update-bundle-${MACHINE}.raucb`` to GooseBit and assign it to the device.
The updater reboots right after installation (``post_update_reboot``); check
the active slot with::

  # rauc status
