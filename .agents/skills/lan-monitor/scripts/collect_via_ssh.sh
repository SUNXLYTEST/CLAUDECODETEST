#!/bin/bash
# SSH 设备信息收集脚本
# 用法：./collect_via_ssh.sh <用户名> <主机> [端口] [密钥路径]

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

USERNAME="$1"
HOST="$2"
PORT="${3:-22}"
KEY_FILE="$4"

if [ -z "$USERNAME" ] || [ -z "$HOST" ]; then
    echo -e "${C_ERR}❌ 用法：$0 <用户名> <主机> [端口] [密钥路径]${C_RESET}"
    exit 1
fi

SSH_OPTS="-p $PORT -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
[ -n "$KEY_FILE" ] && SSH_OPTS="$SSH_OPTS -i $KEY_FILE"

echo -e "${C_TITLE}╔══════════════════════════════════════════╗${C_RESET}"
echo -e "${C_TITLE}║   🔌 正在连接远程设备                    ║${C_RESET}"
echo -e "${C_TITLE}╚══════════════════════════════════════════╝${C_RESET}"
echo -e "${C_IP}   主机：${C_RESET}$HOST"
echo -e "${C_HOST}   用户：${C_RESET}$USERNAME"
echo -e "${C_INFO}   端口：${C_RESET}$PORT"
echo ""

# 测试连接
echo -e "${C_INFO}正在测试连接...${C_RESET}"
ssh $SSH_OPTS "$USERNAME@$HOST" "echo CONNECTION_OK" 2>/dev/null
if [ $? -ne 0 ]; then
    echo -e "${C_ERR}❌ 错误：无法连接到 $HOST${C_RESET}"
    exit 1
fi
echo -e "${C_OK}✅ 连接成功！${C_RESET}"
echo ""

# 远程收集信息
ssh $SSH_OPTS "$USERNAME@$HOST" bash << 'REMOTE'
    # ---------- 颜色定义（远端也输出彩色）----------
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

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   🖥  系统信息${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"

    HOSTNAME=$(hostname)
    echo -e "${C_HOST}主机名：${C_RESET}$HOSTNAME"

    echo -e "${C_HEAD}操作系统：${C_RESET}"
    cat /etc/os-release 2>/dev/null | grep -E "^NAME|^VERSION|^ID=" | sed 's/^/  /' || cat /etc/lsb-release 2>/dev/null | sed 's/^/  /' || echo "  无法获取"
    uname -a | sed 's/^/  /'

    echo -e "${C_HEAD}运行时间：${C_RESET}"
    uptime | sed 's/^/  /'

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   💾 硬件信息${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"

    echo -e "${C_HEAD}CPU：${C_RESET}"
    lscpu 2>/dev/null | grep -E "Model name|CPU\(s\)|Thread|Core|Socket" | sed 's/^/  /' || echo "  无法获取 CPU 信息"
    echo "  核心数：$(nproc 2>/dev/null || echo 'N/A')"

    echo -e "${C_HEAD}内存：${C_RESET}"
    free -h | sed 's/^/  /'
    echo "  总量：$(awk '/MemTotal/{printf "%.0f GB", $2/1024/1024}' /proc/meminfo 2>/dev/null)"

    echo -e "${C_HEAD}磁盘：${C_RESET}"
    lsblk 2>/dev/null | sed 's/^/  /'
    echo ""
    df -h | grep -v tmpfs | sed 's/^/  /'

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   🌐 网络信息${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"

    echo -e "${C_HEAD}网络接口：${C_RESET}"
    ip -4 addr 2>/dev/null | grep -E "^[0-9]|inet" | sed 's/^/  /' || ifconfig 2>/dev/null | grep -E "^[a-z]|inet " | sed 's/^/  /'

    echo -e "${C_HEAD}路由表：${C_RESET}"
    ip route 2>/dev/null | sed 's/^/  /' || route -n 2>/dev/null | sed 's/^/  /'

    echo -e "${C_HEAD}监听端口：${C_RESET}"
    ss -tlnp 2>/dev/null | sed 's/^/  /' || netstat -tlnp 2>/dev/null | sed 's/^/  /'

    echo -e "${C_HEAD}DNS 配置：${C_RESET}"
    cat /etc/resolv.conf 2>/dev/null | sed 's/^/  /'

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   📊 进程信息（按内存排序 TOP 15）${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    ps aux --sort=-%mem 2>/dev/null | head -15 | sed 's/^/  /' || ps aux 2>/dev/null | head -15 | sed 's/^/  /'

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   👤 登录用户${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    who | sed 's/^/  /'
    echo -e "${C_HEAD}最近登录：${C_RESET}"
    last -10 2>/dev/null | sed 's/^/  /'

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   ⚙️  运行中的服务${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    if command -v systemctl &>/dev/null; then
        systemctl list-units --type=service --state=running 2>/dev/null | head -25 | sed 's/^/  /'
    elif command -v service &>/dev/null; then
        service --status-all 2>/dev/null | head -25 | sed 's/^/  /'
    else
        echo "  无法获取服务信息"
    fi

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   📦 软件包信息${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    if command -v dpkg &>/dev/null; then
        echo "  总安装包数：$(dpkg -l 2>/dev/null | wc -l)"
        echo -e "${C_HEAD}最近安装的包：${C_RESET}"
        grep " install " /var/log/dpkg.log* 2>/dev/null | tail -10 | sed 's/^/  /' || echo "  无 dpkg 日志"
    elif command -v rpm &>/dev/null; then
        echo "  总安装包数：$(rpm -qa 2>/dev/null | wc -l)"
    else
        echo "  无法获取包信息"
    fi

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   🐳 Docker 信息（如已安装）${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    if command -v docker &>/dev/null; then
        echo -e "${C_HEAD}Docker 版本：${C_RESET}"
        docker info 2>/dev/null | grep -E "Server Version|Storage Driver|Docker Root" | sed 's/^/  /'
        echo ""
        echo -e "${C_HEAD}运行中的容器：${C_RESET}"
        docker ps -a 2>/dev/null | sed 's/^/  /'
        echo ""
        echo -e "${C_HEAD}镜像列表：${C_RESET}"
        docker images 2>/dev/null | sed 's/^/  /'
        echo ""
        echo -e "${C_HEAD}磁盘使用：${C_RESET}"
        docker system df 2>/dev/null | sed 's/^/  /'
    else
        echo "  ⚠️  未安装 Docker"
    fi

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   💿 磁盘详细信息${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    if command -v lsblk &>/dev/null; then
        lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,FSTYPE,MODEL 2>/dev/null | sed 's/^/  /'
    fi
    echo ""
    fdisk -l 2>/dev/null | grep -E "^Disk /|^/dev/" | head -20 | sed 's/^/  /'

    echo ""
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    echo -e "${C_TITLE}   🛡️  存储/RAID 信息${C_RESET}"
    echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
    cat /proc/mdstat 2>/dev/null | sed 's/^/  /' || echo "  无 RAID 信息"
    if command -v zpool &>/dev/null; then
        echo -e "${C_HEAD}ZFS 存储池：${C_RESET}"
        zpool status 2>/dev/null | sed 's/^/  /'
    fi
    if command -v btrfs &>/dev/null; then
        echo -e "${C_HEAD}Btrfs 文件系统：${C_RESET}"
        btrfs filesystem show 2>/dev/null | sed 's/^/  /'
    fi
REMOTE

echo ""
echo -e "${C_OK}✅ 信息收集完成：${C_HOST}$HOST${C_RESET}"
echo -e "${C_LINE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}"
