#!/bin/sh
# 旁路由：N1 挂在 192.168.123.0/24 局域网里，上级路由是 192.168.123.1
uci set network.lan.proto='static'
uci set network.lan.ipaddr='192.168.123.99'
uci set network.lan.netmask='255.255.255.0'
uci set network.lan.gateway='192.168.123.1'
uci -q delete network.lan.dns
uci add_list network.lan.dns='192.168.123.1'
uci commit network

# 旁路由不发 DHCP，避免和上级路由的 DHCP 冲突
uci set dhcp.lan.ignore='1'
uci commit dhcp
exit 0
