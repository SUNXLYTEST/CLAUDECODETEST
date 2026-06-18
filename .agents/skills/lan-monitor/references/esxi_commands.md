# ESXi 命令参考

> 用于通过 SSH 或 Web API 收集 VMware ESXi 宿主机信息。

---

## 🖥 系统信息

```bash
# 版本
vmware -v
esxcli system version get

# 硬件
esxcli hardware cpu list
esxcli hardware memory get
esxcli hardware platform get

# 存储
esxcli storage filesystem list
esxcli storage vmfs extent list
esxcli storage core device list
ls -la /vmfs/volumes/

# 网络
esxcli network ip interface list
esxcli network ip route list
esxcli network nic list

# 虚拟机（通过 vim-cmd）
vim-cmd vmsvc/getallvms
vim-cmd vmsvc/get.summary <vmid>
vim-cmd vmsvc/get.runtime <vmid>

# 资源
esxcli system process list | head -30
esxtop -b -d 2 -n 1 2>/dev/null | head -30

# 日志
tail -20 /var/log/vmkernel.log 2>/dev/null
tail -20 /var/log/hostd.log 2>/dev/null

# 许可
esxcli software vib list | head -20
esxcli system maintenanceMode get
```

## 🌐 REST API（vSphere API）

```bash
# 登录获取 session ID
curl -k -X POST "https://<esxi-ip>/rest/com/vmware/cis/session" \
  -u "用户名:密码" \
  -H "Content-Type: application/json"

# 获取宿主机信息
curl -k -H "vmware-api-session-id: <session-id>" \
  "https://<esxi-ip>/rest/vcenter/host"

# 获取虚拟机列表
curl -k -H "vmware-api-session-id: <session-id>" \
  "https://<esxi-ip>/rest/vcenter/vm"
```

## ⚠️ 默认凭据

| 项目 | 内容 |
|------|------|
| 用户名 | `root` |
| 密码 | 空密码（或安装时设置） |
| SSH | 需通过 DCUI 或 ESXi Shell 启用 |
| Web 界面 | 端口 **443**（HTTPS） |

## 💡 颜色输出建议

在展示 ESXi 信息时使用：

- `🖥 **系统：**` — ESXi 版本和构建号
- `🔲 **CPU：**` — 型号、核心数、超线程
- `🧠 **内存：**` — 总量和 NUMA 分布
- `💾 **存储：**` — VMFS 数据存储列表
- `📦 **虚拟机：**` — 运行中的 VM 列表（含状态、IP）
- `🌐 **网络：**` — vSwitch、端口组、VMkernel 适配器
