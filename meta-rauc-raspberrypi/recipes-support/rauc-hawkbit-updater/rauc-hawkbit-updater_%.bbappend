FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://config.conf"

# Host and port of the GooseBit (hawkBit DDI) server,
# overwrite in local.conf if needed
HAWKBIT_SERVER ?= "goosebit.local:60053"
HAWKBIT_TARGET_NAME ?= "${MACHINE}"

do_install:append() {
    sed -e "s|@@HAWKBIT_SERVER@@|${HAWKBIT_SERVER}|g" \
        -e "s|@@HAWKBIT_TARGET_NAME@@|${HAWKBIT_TARGET_NAME}|g" \
        -e "s|@@MACHINE@@|${MACHINE}|g" \
        ${UNPACKDIR}/config.conf > ${D}${sysconfdir}/${BPN}/config.conf
}
