#!/bin/sh
# 首次开机：在设备上生成 OpenVPN 证书，配置服务端、网络接口和防火墙，并生成一个默认客户端 client1。
# 证书生成失败时 exit 1，uci-defaults 不会删除本脚本，下次开机会重试。

chmod +x /usr/sbin/ovpn-pki-init /usr/sbin/ovpn-newclient 2>/dev/null

/usr/sbin/ovpn-pki-init || exit 1

# 默认客户端；还没有 DDNS 域名时 remote 是占位符，之后用 ovpn-newclient client1 <域名> 重新导出
/usr/sbin/ovpn-newclient client1 >/dev/null 2>&1 || true

# 服务端配置（直接用 .conf 文件，避免依赖 uci 选项到 openvpn 参数的映射）
cat > /etc/openvpn/n1_server.conf <<'EOF'
dev tun0
dev-type tun
proto udp
port 1194
server 10.8.0.0 255.255.255.0
topology subnet
keepalive 10 60
ca /etc/openvpn/pki/ca.crt
cert /etc/openvpn/pki/server.crt
key /etc/openvpn/pki/server.key
dh none
tls-crypt /etc/openvpn/pki/ta.key
remote-cert-tls client
tls-version-min 1.2
data-ciphers AES-256-GCM:AES-128-GCM:CHACHA20-POLY1305
persist-key
persist-tun
push "route 192.168.123.0 255.255.255.0"
# 全局代理：客户端的所有流量都走 VPN，经 N1 从 LAN 口转给上级路由 192.168.123.1 出网
push "redirect-gateway def1"
# 客户端的 DNS 也走 VPN，避免 DNS 泄漏；指向 N1 自己，这样 passwall 的 DNS 劫持规则
# 无论 dns_redirect 是否开启都会生效（该选项关闭时只劫持目的地址是本机的 DNS 查询）
push "dhcp-option DNS 192.168.123.99"
mssfix 1400
ifconfig-pool-persist /tmp/openvpn-n1-ipp.txt
status /tmp/openvpn-n1-status.log
verb 3
EOF

uci -q batch <<'EOF'
set openvpn.n1_server=openvpn
set openvpn.n1_server.enabled='1'
set openvpn.n1_server.config='/etc/openvpn/n1_server.conf'
commit openvpn

set network.vpn=interface
set network.vpn.proto='none'
set network.vpn.device='tun0'
commit network

set firewall.vpn=zone
set firewall.vpn.name='vpn'
delete firewall.vpn.network
add_list firewall.vpn.network='vpn'
set firewall.vpn.input='ACCEPT'
set firewall.vpn.output='ACCEPT'
set firewall.vpn.forward='ACCEPT'
set firewall.vpn_lan=forwarding
set firewall.vpn_lan.src='vpn'
set firewall.vpn_lan.dest='lan'
set firewall.lan_vpn=forwarding
set firewall.lan_vpn.src='lan'
set firewall.lan_vpn.dest='vpn'
set firewall.lan.masq='1'
set firewall.lan.masq_src='10.8.0.0/24'
commit firewall
EOF
# 上面 lan.masq 的原因：N1 是旁路由，局域网里的设备默认网关是上级路由 192.168.123.1，
# 不把 VPN 客户端(10.8.0.0/24)的源地址换成 N1 的地址，回包会走上级路由而丢失。

/etc/init.d/openvpn enable
exit 0
