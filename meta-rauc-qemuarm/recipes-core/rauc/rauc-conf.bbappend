# ---
# RAUC system configuration

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# rauc-conf comes from meta-rauc, so conf/layervars.conf of this layer does
# not apply to it
RAUC_KEYRING_FILE ?= "${LAYERDIR_meta-rauc-qemuarm}/../files/rauc-example-keys/ca.cert.pem"
