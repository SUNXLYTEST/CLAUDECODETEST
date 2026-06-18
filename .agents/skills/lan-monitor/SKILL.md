---
name: lan-monitor
description: "LAN device monitoring and detailed information gathering for network devices. Use this skill whenever the user asks to: scan their local network, monitor devices on their LAN, check what devices are online, get details about a specific device (Linux, Ubuntu, Docker host, ESXi, Synology), investigate network-attached systems, or audit devices on their subnet. Also use when the user mentions IP addresses on their local network, wants to know what's running on their network, or needs to diagnose/explore devices connected to their LAN. The skill can discover devices via ARP scan, identify device types, connect via SSH for deep inspection, and query APIs (Docker, ESXi, Synology) for comprehensive device information."
---

# 📡 LAN Monitor — 局域网设备监控

用于发现、识别和收集局域网设备详细信息的工具。

> **输出规范：** 所有用户可见的输出**必须使用中文**，并采用以下配色方案。

---

## 🎨 配色方案

所有输出（Shell 命令输出 + Markdown 报告）使用以下颜色标记：

### Shell ANSI 颜色（用于脚本输出）

| 用途 | ANSI 代码 | 效果 |
|------|-----------|------|
| 标题/区段头 | `\033[1;36m` | **亮青色** 加粗 |
| 状态头/标记 | `\033[1;34m` | **亮蓝色** 加粗 |
| ✅ 成功/在线 | `\033[0;32m` | **绿色** |
| ⚠️ 警告/异常 | `\033[0;33m` | **黄色** |
| ❌ 失败/离线 | `\033[0;31m` | **红色** |
| ℹ️ 信息/详情 | `\033[0;37m` | **白色/浅灰** |
| 🔗 IP 地址 | `\033[0;33m` | **黄色** |
| 💻 主机名 | `\033[0;36m` | **青色** |
| 分隔线 | `\033[1;30m` | **深灰** 加粗 |
| 结束 | `\033[0m` | 重置 |

在脚本中定义常量：
```bash
C_TITLE='\033[1;36m'    # 亮青 — 大标题
C_HEAD='\033[1;34m'     # 亮蓝 — 区段头
C_OK='\033[0;32m'       # 绿色 — 成功
C_WARN='\033[0;33m'     # 黄色 — 警告
C_ERR='\033[0;31m'      # 红色 — 错误
C_INFO='\033[0;37m'     # 白色 — 信息
C_IP='\033[0;33m'       # 黄色 — IP
C_HOST='\033[0;36m'     # 青色 — 主机名
C_LINE='\033[1;30m'     # 深灰 — 分隔线
C_RESET='\033[0m'       # 重置
```

### Markdown 输出格式（报告中使用）

| 用途 | 格式 |
|------|------|
| 区段标题 | `### 🟦 **标题**` |
| 子标题 | `**标签：**` 加粗 |
| 值 | 普通文字 |
| 状态标签 | `🟢 在线 / 🟡 未知 / 🔴 离线` |
| 高亮 IP | `` `192.168.1.1` `` |
| 表格 | 标准 Markdown 表格，表头用中文 |

---

## 工作流程

### 阶段 1：设备发现

扫描局域网查找活跃设备：

```bash
# ARP 扫描（快速，不需要 nmap）
sudo arp-scan --localnet 2>/dev/null || sudo arp-scan 192.168.1.0/24 2>/dev/null

# 备用方案
arp -a 2>/dev/null
ip neigh 2>/dev/null
```

MAC 地址厂商查询（用于设备类型识别）：
```bash
curl -s "https://api.macvendors.com/<MAC前缀>" 2>/dev/null
```

向用户展示发现结果，并询问：
- 哪些设备需要查看详细信息
- 是否有 SSH 凭据
- 是否需要添加已知但未扫描到的 IP

**设备类型识别线索：**

| 线索 | 可能类型 |
|------|---------|
| 主机名含 `esxi`、`vmware` | ESXi 宿主机 |
| 主机名含 `dsm`、`synology`、`diskstation` | 群晖 NAS |
| 端口 22 开放 + 端口 2375/2376 开放 | Docker 宿主机 |
| 端口 22 开放 + Linux 行为 | Linux/Ubuntu 服务器 |
| 443 端口自签名证书含 `vmware` | ESXi Web 界面 |
| 端口 5000/5001（DSM 界面） | 群晖 NAS |

### 阶段 2：SSH 信息收集

用户提供 SSH 凭据后，连接并收集信息。

详见脚本 `scripts/collect_via_ssh.sh`——脚本已有中文彩色输出。

**要求输出以下信息（已整合到脚本中）：**
- OS 版本和内核
- 运行时间
- CPU 型号和核心数
- 内存总量和使用量
- 磁盘分区和使用量
- 网络接口和 IP
- 监听端口
- 运行中的服务
- 登录用户
- Docker 信息（如安装）

#### ESXi 特有信息

参考 `references/esxi_commands.md`，输出必须高亮 VMware 特有信息。

#### 群晖 Synology 特有信息

参考 `references/synology_commands.md`，输出必须高亮存储和卷信息。

### 阶段 3：报告生成

所有数据收集完毕后，按以下格式呈现：

```markdown
## 📡 局域网设备报告

### 📋 设备概览
| IP 地址 | 主机名 | 类型 | 状态 | 最后在线 |
|---------|--------|------|------|---------|
| `192.168.1.x` | server-01 | Ubuntu 22.04 | 🟢 在线 | 2026-06-20 10:30 |

---

### 🔍 详情：设备名称（`IP`）

**🖥 系统：**
- 操作系统：Ubuntu 22.04.4 LTS（内核 6.8.0-x）
- 运行时间：45 天
- CPU：Intel Xeon E-2388G（8 核 16 线程）@ 3.2GHz
- 内存：64 GB（已用 42.3 GB，占 65%）
- 磁盘：2 TB SSD（已用 1.2 TB，占 60%）

**🌐 网络：**
- IP 地址：`192.168.1.x/24`
- MAC 地址：`xx:xx:xx:xx:xx:xx`
- 网关：`192.168.1.1`
- 开放端口：22（SSH）、80、443、2375（Docker）

**🐳 Docker（如适用）：**
- 运行中容器：5 个
- 镜像数：12 个
- Docker 版本：26.1.4

**⚙️ 关键服务：**
- nginx（运行中）
- docker（运行中）
- sshd（运行中）

**📊 资源使用：**
- CPU 负载：0.5 / 0.3 / 0.1
- 内存使用率：65%
- 磁盘 I/O：正常

---

### 🔍 详情：[下一台设备]
...
```

如果无法连接设备或没有凭据，需要明确标注：
- 🟢 **在线**（已连接并获取信息）
- 🟡 **未知**（发现设备但未连接）
- 🔴 **离线**（之前在线但现在无法连接）

### 阶段 4：凭据管理

询问用户凭据时：
1. 始终先询问**再连接**
2. 针对已知设备类型提供常用默认凭据（如 ESXi 的 `root` 空密码，群晖的 `admin/admin`）
3. 绝不存储凭据——每次会话都重新询问
4. SSH 密钥询问路径（如 `~/.ssh/id_rsa`）

---

## 设备类型参考

### Linux/Ubuntu
- **默认 SSH：** 端口 22
- **信息来源：** `/etc/os-release`、`lscpu`、`free -h`、`df -h`、`systemctl`
- **包管理器：** apt（Debian/Ubuntu）、yum/dnf（RHEL/CentOS）

### Docker 宿主机
- **识别：** 有 Docker CLI 或端口 2375/2376 开放
- **关键信息：** `docker info`、`docker ps -a`、Docker Compose 文件
- **注意：** 如果 Docker 套接字可访问，不一定要 SSH

### ESXi
- **默认 SSH：** 端口 22（需在 ESXi 设置中启用）
- **Web 界面：** 端口 443（HTTPS）
- **默认凭据：** root:空密码 或自定义
- **信息来源：** `esxcli`、`vim-cmd`、vmware -v
- **注意：** ESXi 命令集有限，与完整 Linux 不同

### 群晖 Synology DSM
- **默认 SSH：** 端口 22（需在 DSM 控制面板 > 终端中启用）
- **Web 界面：** 端口 5000（HTTP）或 5001（HTTPS）
- **默认凭据：** admin:admin（旧版）或安装时设置
- **信息来源：** `/etc.defaults/synoinfo.conf`、`synodisk`
- **注意：** 群晖使用 BusyBox，命令集有限

---

## 安全注意事项

1. 所有 SSH 连接使用用户的凭据——绝不在 skill 中硬编码密码
2. 在尝试连接任何设备前必须获得明确许可
3. 对于 ESXi 和群晖，如果仍使用默认凭据，应警告用户
4. 扫描时仅执行被动/侦察操作
5. 除非用户明确要求，否则**绝不修改**任何设备配置

## 局限性

- 设备发现仅限于本地子网
- 没有额外路由信息则无法跨 VLAN 扫描
- ESXi SSH 可能需要在宿主机上手动启用
- 群晖 SSH 默认禁用——需在 DSM 中启用
- 部分设备可能会屏蔽 ping/ARP 响应，无法被发现
