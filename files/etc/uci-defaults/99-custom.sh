#!/bin/sh
# 旁路由：N1 挂在 192.168.123.0/24 局域网里，上级路由是 192.168.123.1
uci set network.lan.proto='static'
uci set network.lan.ipaddr='192.168.123.99'
uci set network.lan.netmask='255.255.255.0'
uci set network.lan.gateway='192.168.123.1'
uci -q delete network.lan.dns
uci add_list network.lan.dns='192.168.123.1'
uci commit network

# 旁路由不当 DHCP / IPv6 路由通告服务器：这些都由上级路由负责，
# 否则会和上级路由抢地址，或者让客户端把 N1 当成 IPv6 网关。
uci set dhcp.lan.ignore='1'
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ra='disabled'
uci commit dhcp
exit 0
