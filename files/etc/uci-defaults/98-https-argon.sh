#!/bin/sh
# HTTP 自动跳转 HTTPS
uci set uhttpd.main.redirect_https='1'
uci commit uhttpd

# 默认使用 Argon 主题
if [ -d /www/luci-static/argon ]; then
  uci set luci.main.mediaurlbase='/luci-static/argon'
  uci commit luci
fi
exit 0
