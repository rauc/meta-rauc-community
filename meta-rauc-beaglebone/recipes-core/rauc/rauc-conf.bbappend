FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

do_install:prepend() {
	sed -i "s/@@MACHINE@@/${MACHINE}/g" ${UNPACKDIR}/system.conf
}

# rauc-conf comes from meta-rauc, so conf/layervars.conf of this layer does
# not apply to it
RAUC_KEYRING_FILE ?= "${LAYERDIR_meta-rauc-beaglebone}/../files/rauc-example-keys/ca.cert.pem"
