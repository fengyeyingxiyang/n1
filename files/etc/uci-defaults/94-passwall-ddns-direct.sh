#!/bin/sh
# DDNS 的流量不走 passwall：把 DDNS 用到的域名追加进 passwall 的"直连列表"。
#
# 机制（已对照 passwall 源码核对）：
#   * /etc/passwall/rules/direct_host 里的域名解析出的 IP 会被填进 nft 集合 psw_white
#     （默认的 chinadns-ng 模式由 chinadns-ng 填充，dnsmasq 模式由 dnsmasq 填充）。
#   * passwall 的本机出站链 PSW_OUTPUT_MANGLE / PSW_OUTPUT_NAT 里，目的地址在 psw_white 的包
#     直接 return，不进代理（use_direct_list 默认为 1）。
#
# 为什么要先补默认列表：
#   passwall 自带的首次开机脚本（luci-app-passwall）只在 /etc/passwall/rules/direct_host
#   "不存在"时才复制 /usr/share/passwall/rules/direct_host。本脚本排在它前面，
#   如果直接新建文件，默认条目（Steam、Apple 等）会被跳过复制而丢失，所以这里先按同样规则复制。

DEFAULT=/usr/share/passwall/rules/direct_host
DIR=/etc/passwall/rules
FILE=$DIR/direct_host

# 没装 passwall 就什么都不做（不能凭空创建文件，否则会挡住它的默认列表）
[ -f "$DEFAULT" ] || exit 0

mkdir -p "$DIR"
[ -f "$FILE" ] || cp "$DEFAULT" "$FILE"

# 文件末尾没有换行时先补一个，避免和第一条新域名粘在一起
[ -n "$(tail -c1 "$FILE")" ] && echo >> "$FILE"

add() {
	grep -qxF "$1" "$FILE" || echo "$1" >> "$FILE"
}

grep -qxF '# ddns' "$FILE" || echo '# ddns' >> "$FILE"
# ddns-scripts-cloudflare 的更新接口（update_cloudflare_com_v4.sh 里的 __URLBASE）
add api.cloudflare.com
# 常用的"查询公网 IP"服务。国内站点的 IP 本来就在 geoip:cn 里，默认直连，不需要列在这里；
# dyndns.com（checkip.dyndns.com）已在 passwall 默认直连列表中。
# 如果 DDNS 的 ip_url 用的是别的境外服务，需要把它的域名加到 LuCI 的直连列表里。
add checkip.amazonaws.com
add api.ipify.org
add ifconfig.me
add icanhazip.com

exit 0
