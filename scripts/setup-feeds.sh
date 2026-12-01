#!/bin/sh

set -eu

if [ $# -ne 1 ]; then
	echo "usage: $0 <istoreos-dir>" >&2
	exit 1
fi

TREE=$1
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)

cd "$TREE"

rm -rf feeds/luci/applications/luci-app-dockerman \
	feeds/luci/libs/luci-lib-docker \
	feeds/luci/applications/luci-app-ttyd \
	feeds/luci/applications/luci-app-hd-idle \
	feeds/luci/applications/luci-app-samba4 \
	feeds/luci/applications/luci-app-smartdns \
	feeds/luci/applications/luci-app-adguardhome \
	feeds/luci/themes/luci-theme-argon \
	feeds/luci/applications/luci-app-argon-config
rm -rf feeds/packages/net/smartdns feeds/packages/net/tailscale feeds/packages/lang/golang/golang1.26

rm -rf feeds/packages/lang/golang/golang1.27
mv package/lang/golang/golang1.27 feeds/packages/lang/golang/

rm -rf package/luci/luci-app-adguardhome
GIT_TERMINAL_PROMPT=0 git clone --depth 1 \
	https://github.com/wzdddyy/luci-app-adguardhome.git \
	package/luci/luci-app-adguardhome
rm -rf package/luci/luci-app-adguardhome/.git \
	package/luci/luci-app-adguardhome/.github \
	package/luci/luci-app-adguardhome/assets

rm -rf package/ghboost
GIT_TERMINAL_PROMPT=0 git clone --depth 1 \
	https://github.com/wzdddyy/luci-app-ghboost.git \
	package/ghboost
rm -rf package/ghboost/.git package/ghboost/.github

rm -rf package/luci/luci-app-wzupdate
GIT_TERMINAL_PROMPT=0 git clone --depth 1 \
	https://github.com/wzdddyy/luci-app-wzupdate.git \
	package/luci/luci-app-wzupdate
rm -rf package/luci/luci-app-wzupdate/.git package/luci/luci-app-wzupdate/.github

rm -rf package/luci/luci-theme-argon
GIT_TERMINAL_PROMPT=0 git clone --depth 1 \
	https://github.com/jerrykuku/luci-theme-argon.git \
	package/luci/luci-theme-argon
rm -rf package/luci/luci-theme-argon/.git package/luci/luci-theme-argon/.github

rm -rf package/luci/luci-app-argon-config
cp -r package/luci/luci-theme-argon/compat/luci-app-argon-config \
      package/luci/luci-app-argon-config

for p in "$REPO_DIR"/patches/*.patch; do
	patch -p1 -i "$p"
done


LUCI_ZH_PO=feeds/luci/modules/luci-base/po/zh_Hans/base.po
if [ -f "$LUCI_ZH_PO" ]; then
	for _pair in 'About|关于' 'Temperature|温度' 'Donation QR Code|赞赏码'; do
		_msgid=${_pair%%|*}
		_msgstr=${_pair#*|}
		if ! grep -qxF "msgid \"$_msgid\"" "$LUCI_ZH_PO"; then
			printf '\nmsgid "%s"\nmsgstr "%s"\n' "$_msgid" "$_msgstr" >> "$LUCI_ZH_PO"
		fi
	done
fi

UPNP_ZH_PO=feeds/luci/applications/luci-app-upnp/po/zh_Hans/upnp.po
if [ -f "$UPNP_ZH_PO" ]; then
	sed -i '/^msgid "UPnP IGD & PCP"$/,/^msgstr /s/^msgstr .*/msgstr "端口映射"/' "$UPNP_ZH_PO"
fi
