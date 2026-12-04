require ${@bb.utils.contains('DISTRO_FEATURES', 'rauc', '${BPN}_rauc.inc', '', d)}

# rauc-conf comes from meta-rauc, so conf/layervars.conf of this layer does
# not apply to it
RAUC_KEYRING_FILE ?= "${LAYERDIR_meta-rauc-genericx86-64}/../files/rauc-example-keys/ca.cert.pem"
