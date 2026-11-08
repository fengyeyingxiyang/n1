#!/bin/sh
# N1 做有线旁路由，不需要无线。
# 主要的清理已经在编译时完成（build-n1.yml 里给 ophub 的 remake 打补丁：不写入无线驱动的
# modules.d 配置，也不把无线模块和固件放进镜像）。这个脚本只是第二道保险：
# 万一补丁没生效或以后手动升级了内核/固件，首次开机时再按驱动名清一遍。
# 有线网卡驱动（rtl8150、r8152、ax88179_178a）不在匹配范围内。

WIFI_DRV='brcmfmac|brcmutil|bcmdhd|ath9k|ath9k_htc|ath10k|ath10k_usb|ath10k_core|ath11k|mt76|mt7601u|mt7663u|mt76x0u|mt76x2u|mt76x02|rt2500usb|rt2800usb|rt2800lib|rt2x00|rtl8xxxu|rtl8192|rtl8188|rtw88|rtw89|r8188|r8189|r8712|r8723|r8812|r8821|88x2|8189fs|ssv6051|mac80211|cfg80211|lib80211|btbcm|hci_uart'

for f in /etc/modules.d/*; do
	[ -f "$f" ] || continue
	grep -qE "^(${WIFI_DRV})" "$f" || continue
	sed -i -E "/^(${WIFI_DRV})/d" "$f"
	# 文件里没有剩余内容就整个删掉
	grep -qE '[^[:space:]]' "$f" || rm -f "$f"
done

# 无线/蓝牙固件（编译时已经删过，这里只处理残留）
for d in brcm ath9k_htc ath10k ath11k ath12k mediatek rkwifi rtlwifi rtw88 rtw89 rtl_bt rtlbt qca uwe5621ds uwe5622 aic8800_sdio; do
	rm -rf "/lib/firmware/$d"
done

# 没有无线网卡，清掉可能生成的空无线配置
rm -f /etc/config/wireless

exit 0
