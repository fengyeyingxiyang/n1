#!/bin/sh
# N1 做有线旁路由，不需要无线：首次启动时去掉 WiFi/蓝牙驱动的自动加载项和固件。
# ophub 内核把各类 USB/SDIO 无线驱动写进了 /etc/modules.d/，这里按驱动名匹配清理，
# 不依赖具体文件名。有线网卡驱动（如 ax88179_178a）不在匹配范围内。

WIFI_DRV='brcmfmac|brcmutil|ath9k|ath9k_htc|ath10k|ath10k_usb|ath10k_core|ath11k|mt76|mt7601u|mt7663u|mt76x0u|mt76x2u|mt76x02|rt2500usb|rt2800usb|rt2800lib|rt2x00|rtl8xxxu|rtl8192|rtl8188|rtw88|rtw89|r8188|r8189|r8712|r8723|r8812|r8821|88x2|8821|8812|mac80211|cfg80211|lib80211|btbcm|hci_uart'

for f in /etc/modules.d/*; do
	[ -f "$f" ] || continue
	grep -qE "^(${WIFI_DRV})" "$f" || continue
	sed -i -E "/^(${WIFI_DRV})/d" "$f"
	# 文件里没有剩余内容就整个删掉
	grep -qE '[^[:space:]]' "$f" || rm -f "$f"
done

# WiFi/蓝牙固件，节省 rootfs 空间
for d in brcm ath10k ath11k mediatek rtlwifi rtw88 rtw89; do
	rm -rf "/lib/firmware/$d"
done
rm -f /lib/firmware/rt2870.bin /lib/firmware/rt3070.bin /lib/firmware/htc_*.fw

# 没有无线网卡，清掉可能生成的空无线配置
rm -f /etc/config/wireless

exit 0
