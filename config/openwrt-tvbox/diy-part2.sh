#!/bin/bash
#========================================================================================================================
# https://github.com/ophub/amlogic-s9xxx-openwrt
# Description: Automatically Build OpenWrt for Amlogic s9xxx or tv box
# Function: Diy script (After Updating feeds, Modify the default IP, hostname, theme, add/remove packages, etc.)
# Source code repository: https://github.com/openwrt/openwrt / Branch: main
#========================================================================================================================

# ------------------------------- Main source configuration -------------------------------
#
# Modify default IP（FROM 192.168.1.1 CHANGE TO 192.168.31.4）
# sed -i 's/192.168.1.1/192.168.31.4/g' package/base-files/files/bin/config_generate

# Modify default theme（FROM uci-theme-bootstrap CHANGE TO luci-theme-material）
sed -i 's/luci-theme-bootstrap/luci-theme-material/g' ./feeds/luci/collections/luci/Makefile

# Set the default LAN IP address
default_ip="192.168.1.1"
ip_regex="^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$"
# Override default IP if a valid custom IP is provided as the first argument
[[ -n "${1}" && "${1}" != "${default_ip}" && "${1}" =~ ${ip_regex} ]] && {
    echo "Modify default IP address to: ${1}"
    sed -i "/lan) ipad=\${ipaddr:-/s/\${ipaddr:-\"[^\"]*\"}/\${ipaddr:-\"${1}\"}/" package/base-files/*/bin/config_generate
}


# Modify default root's password（FROM 'password'[$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.] CHANGE TO 'your password'）
sed -i 's/root::0:0:99999:7:::/root:$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.:0:0:99999:7:::/g' /etc/shadow
# sed -i 's/root:$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.:0:0:99999:7:::/root:$1$.q1gt4pK$9FjAkAv7TvFUyZYwWK8Td0:18923:0:99999:7:::/g' package/lean/default-settings/files/zzz-default-settings

# Add autocore support for armvirt
# sed -i 's/TARGET_rockchip/TARGET_rockchip\|\|TARGET_armvirt/g' package/lean/autocore/Makefile

# Append source repository information to etc/openwrt_release
sed -i "s|DISTRIB_REVISION='.*'|DISTRIB_REVISION='R$(date +%Y.%m.%d)'|g" package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCEREPO='github.com/openwrt/openwrt'" >>package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCECODE='openwrt'" >>package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCEBRANCH='main'" >>package/base-files/files/etc/openwrt_release

# Configure ccache for build acceleration
# Remove existing ccache settings
sed -i '/CONFIG_DEVEL/d' .config
sed -i '/CONFIG_CCACHE/d' .config
# Apply new ccache configuration
if [[ "${2}" == "true" ]]; then
    echo "CONFIG_DEVEL=y" >>.config
    echo "CONFIG_CCACHE=y" >>.config
    echo 'CONFIG_CCACHE_DIR="$(TOPDIR)/.ccache"' >>.config
else
    echo '# CONFIG_DEVEL is not set' >>.config
    echo "# CONFIG_CCACHE is not set" >>.config
    echo 'CONFIG_CCACHE_DIR=""' >>.config
fi
#
# ------------------------------- Main source configuration ends -------------------------------

# ------------------------------- Additional customizations -------------------------------
#
# 添加xray-core trojan-go
# svn co https://github.com/xiaorouji/openwrt-passwall/trunk/xray-core package/xray-core
# svn co https://github.com/xiaorouji/openwrt-passwall/trunk/trojan-go package/trojan-go

# coolsnowwolf default software package replaced with Lienol related software package
# rm -rf feeds/packages/utils/{containerd,libnetwork,runc,tini}
# svn co https://github.com/Lienol/openwrt-packages/trunk/utils/{containerd,libnetwork,runc,tini} feeds/packages/utils

# Add third-party software packages (The entire repository)
# git clone https://github.com/libremesh/lime-packages.git package/lime-packages

# Add third-party software packages (Specify the package)
# svn co https://github.com/libremesh/lime-packages/trunk/packages/{shared-state-pirania,pirania-app,pirania} package/lime-packages/packages
# Add to compile options (Add related dependencies according to the requirements of the third-party software package Makefile)
# sed -i "/DEFAULT_PACKAGES/ s/$/ pirania-app pirania ip6tables-mod-nat ipset shared-state-pirania uhttpd-mod-lua/" target/linux/armvirt/Makefile

# 删除docker无脑初始化教程
# sed -i '31,39d' package/lean/luci-app-docker/po/zh-cn/docker.po
# rm -rf lean/luci-app-docker/root/www

# 自定义miniupnpd miniupnpd-2.2.2-2, 包中已包含
# rm -rf feeds/packages/net/miniupnpd

# mv ../files ./files && rm -rf files/kuaicdn/res && mkdir files/kuaicdn/res && wget --no-check-certificate -qO files/kuaicdn/res/ipes-linux-arm64-llc-latest.tar.gz 'https://ipes-tus.iqiyi.com/update/ipes-linux-arm64-llc-latest.tar.gz' && mkdir files/kuaicdn/app && tar -zxvf files/kuaicdn/res/ipes-linux-arm64-llc-latest.tar.gz -C files/kuaicdn/app && chmod 7777 files/kuaicdn -R
# rm -rf files/kuaicdn/res && mkdir files/kuaicdn/res && wget --no-check-certificate -qO files/kuaicdn/res/ipes-linux-arm64-llc-latest.tar.gz 'https://ipes-tus.iqiyi.com/update/ipes-linux-arm64-llc-latest.tar.gz' && mkdir files/kuaicdn/app && tar -zxvf files/kuaicdn/res/ipes-linux-arm64-llc-latest.tar.gz -C files/kuaicdn/app && chmod 7777 files/kuaicdn -R
rm -rf files/kuaicdn/res && mkdir files/kuaicdn/res && wget --no-check-certificate --tries=3 --timeout=10 https://ipes-tus.iqiyi.com/update/ipes-linux-arm64-llc-latest.tar.gz -qO files/kuaicdn/res/ipes-linux-arm64-llc-latest.tar.gz && mkdir files/kuaicdn/app && tar -zxvf files/kuaicdn/res/ipes-linux-arm64-llc-latest.tar.gz -C files/kuaicdn/app && chmod 7777 files/kuaicdn -R

# 修改KuaiPan数据盘位置或添加位置
sed -i 's#\\/data\\/storage\\/#\\/mnt\\/sda1\\/#' files/kuaicdn/app/ipes/var/db/ipes/happ-conf/custom.yml
# echo -e "args:\n - '/tmp/data1'\n - '/tmp/data1'" > ipes/var/db/ipes/happ-conf/custom.yml

# 错误解决libpcre升级到libpcre2问题
sed -i 's/libpcre/libpcre2/g' feeds/telephony/net/freeswitch/Makefile

# Add third-party software packages (The entire repository)
git clone https://github.com/vpei/vpe01.git package/vpei

# Add luci-app-amlogic
# rm -rf package/luci-app-amlogic
# git clone https://github.com/vpei/luci-app-amlogic.git package/luci-app-amlogic

# 生成快捷方式
# ln -s /mnt/sda3/clash/config.yaml files/www/config.yaml
# ln -s /mnt/sda3/clash/bak/config.yaml files/www/clash.yaml

# ln -s /mnt/sda3/clash/config.yaml files/www/www2/config.yaml
# ln -s /mnt/sda3/clash/bak/config.yaml files/www/www2/clash.yaml

#
# Apply patches
# git apply ../config/patches/{0001*,0002*}.patch --directory=feeds/luci
#
# ------------------------------- Additional customizations ends -------------------------------
