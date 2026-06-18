#!/bin/bash
# 局域网设备发现脚本
# 使用 arp-scan 快速发现局域网设备，支持备用方案

C_TITLE='\033[1;36m'
C_HEAD='\033[1;34m'
C_OK='\033[0;32m'
C_WARN='\033[0;33m'
C_ERR='\033[0;31m'
C_INFO='\033[0;37m'
C_IP='\033[0;33m'
C_HOST='\033[0;36m'
C_LINE='\033[1;30m'
C_RESET='\033[0m'

echo -e "${C_TITLE}╔══════════════════════════════════════════╗${C_RESET}"
echo -e "${C_TITLE}║       📡 局域网设备发现                  ║${C_RESET}"
echo -e "${C_TITLE}╚══════════════════════════════════════════╝${C_RESET}"
echo -e "${C_INFO}扫描时间：$(date '+%Y-%m-%d %H:%M:%S')${C_RESET}"
echo ""

# 检测本机网络信息
MY_IPS=$(ip -4 addr 2>/dev/null | grep -oP 'inet \K[\d.]+' | grep -v '127.0.0.1')
echo -e "${C_HEAD}ℹ️  本机 IP：${C_RESET}${MY_IPS}"
echo ""

# 方法 1：arp-scan（快速准确）
if command -v arp-scan &>/dev/null; then
    echo -e "${C_HEAD}[方法] arp-scan${C_RESET}"
    echo -e "${C_INFO}正在扫描局域网，请稍候...${C_RESET}"
    sudo arp-scan --localnet 2>/dev/null
    SCAN_RESULT=$?
    if [ $SCAN_RESULT -eq 0 ]; then
        echo ""
        echo -e "${C_OK}✅ 扫描完成${C_RESET}"
        exit 0
    fi
fi

# 方法 2：ARP 缓存 + Ping 扫描（备用方案）
echo -e "${C_HEAD}[方法] ARP 缓存 + Ping 扫描${C_RESET}"

# 读取 ARP 缓存
echo -e "${C_INFO}ARP 缓存中的设备：${C_RESET}"
arp -a 2>/dev/null | grep -v incomplete
echo ""

# 检测当前子网
FOUND_SUBNET=""
for subnet in $(ip -4 addr 2>/dev/null | grep -oP 'inet \K[\d.]+' | grep -v '127.0.0.1' | sed 's/\.[0-9]*$//'); do
    FOUND_SUBNET="$subnet"
done

if [ -n "$FOUND_SUBNET" ]; then
    echo -e "${C_HEAD}[方法] Ping 扫描 ${FOUND_SUBNET}.0/24${C_RESET}"
    echo -e "${C_INFO}正在 Ping 扫描，请稍候...${C_RESET}"
    UP_COUNT=0
    for i in $(seq 1 254); do
        ping -c 1 -W 1 ${FOUND_SUBNET}.$i >/dev/null 2>&1 && {
            echo -e "${C_OK}🟢 ${C_IP}${FOUND_SUBNET}.$i${C_RESET}${C_OK} 在线${C_RESET}"
            UP_COUNT=$((UP_COUNT + 1))
        } &
    done
    wait
    echo ""
    echo -e "${C_OK}✅ 扫描完成，共发现 ${UP_COUNT} 台在线设备${C_RESET}"
fi
