# 群晖 Synology DSM 命令参考

> 用于通过 SSH 或 Web API 收集群晖 NAS 信息。

---

## 🔐 SSH 信息收集

### 系统信息

```bash
# DSM 版本
cat /etc.defaults/synoinfo.conf | grep -E "^(version|upnpmodelname|product_name|buildnumber)"
cat /etc/VERSION 2>/dev/null

# 硬件
uname -a
cat /proc/cpuinfo | grep "model name" | head -1
cat /proc/meminfo | grep -E "MemTotal|MemFree|SwapTotal"

# 存储
cat /proc/mdstat
synodisk --enum 2>/dev/null || ls /dev/sd* 2>/dev/null
df -h
btrfs filesystem show 2>/dev/null

# 卷管理
synospace --show 2>/dev/null || ls /volume* 2>/dev/null

# 网络
cat /etc.defaults/synoinfo.conf | grep -i mac 2>/dev/null
ip addr 2>/dev/null || ifconfig 2>/dev/null

# 服务状态
synoservice --status 2>/dev/null || /usr/syno/sbin/synoservice --status 2>/dev/null
cat /etc.defaults/synoinfo.conf | grep -i "package" 2>/dev/null | head -20

# 已安装的套件（含 Docker）
ls -la /var/packages/ 2>/dev/null | grep -v "@"
sudo -u admin synopkg list --name 2>/dev/null || synopkg list 2>/dev/null

# 活动连接
netstat -an 2>/dev/null | grep ESTABLISHED | head -20
```

### 群晖上的 Docker

```bash
# 群晖可能安装了 Docker 套件
docker info 2>/dev/null
docker ps -a 2>/dev/null
docker images 2>/dev/null
# Docker Compose 文件
find /volume*/docker -name "docker-compose*" -type f 2>/dev/null
```

## 🌐 DSM Web API

```bash
# 1. 登录获取 SID
LOGIN_RESP=$(curl -s -k "https://<群晖-ip>:5001/webapi/auth.cgi?\
api=SYNO.API.Auth&version=6&method=login\
&account=<用户名>&passwd=<密码>&session=DSM&format=cookie")
SID=$(echo $LOGIN_RESP | grep -o '"sid":"[^"]*"' | cut -d'"' -f4)

# 2. DSM 信息
curl -s -k "https://<群晖-ip>:5001/webapi/entry.cgi?\
api=SYNO.DSM.Info&version=1&method=getinfo&_sid=$SID"

# 3. 存储信息
curl -s -k "https://<群晖-ip>:5001/webapi/entry.cgi?\
api=SYNO.Storage.CGI.Storage&version=1&method=get_info&_sid=$SID"

# 4. Download Station
curl -s -k "https://<群晖-ip>:5001/webapi/entry.cgi?\
api=SYNO.DownloadStation.Task&version=1&method=list&_sid=$SID"

# 5. 资源监视器
curl -s -k "https://<群晖-ip>:5001/webapi/entry.cgi?\
api=SYNO.Core.System.Utilization&version=1&method=get&_sid=$SID"

# 6. 登出
curl -s -k "https://<群晖-ip>:5001/webapi/auth.cgi?\
api=SYNO.API.Auth&version=6&method=logout&_sid=$SID"
```

## ⚠️ 默认凭据

| 项目 | 内容 |
|------|------|
| 用户名 | `admin` |
| 密码 | `admin`（旧版）或初始化时设置 |
| SSH | 需在 DSM → 控制面板 → 终端中启用 |
| Web 界面 | 端口 **5000**（HTTP）/ **5001**（HTTPS） |

## 💡 颜色输出建议

在展示群晖信息时使用：

- `📦 **型号：**` — 产品型号和 DSM 版本
- `🧠 **CPU：**` — 处理器型号
- `💾 **存储：**` — 磁盘、存储池和卷
- `🔲 **RAID：**` — RAID 类型和状态（`/proc/mdstat`）
- `📂 **共享文件夹：**` — 已创建的共享
- `🐳 **Docker：**` — 容器和镜像（如已安装）
- `📊 **资源使用：**` — CPU/内存/网络使用率
