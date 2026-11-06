#!/bin/sh
# 开启 HTTPS 监听（首次启动时 uhttpd 会用 px5g 自动生成自签名证书）
uci -q delete uhttpd.main.listen_https
uci add_list uhttpd.main.listen_https='0.0.0.0:443'
uci add_list uhttpd.main.listen_https='[::]:443'

# HTTP 自动跳转 HTTPS
uci set uhttpd.main.redirect_https='1'
uci commit uhttpd

# 默认使用 Argon 主题
if [ -d /www/luci-static/argon ]; then
  uci set luci.main.mediaurlbase='/luci-static/argon'
  uci commit luci
fi
exit 0
