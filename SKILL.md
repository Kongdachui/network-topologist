---
name: network-topologist
description: 扫描本地网络、识别硬件/服务并生成可视化的网络拓扑图。当用户需要梳理内网设备分布、识别路由器、NAS 或智能家居设备并导出图片格式的拓扑结构时使用此技能。
---

# 网络拓扑分析专家 (Network Topologist)

本技能用于自动化执行本地网络扫描，并生成基于 Graphviz 的拓扑图。

## 核心工作流

1.  **环境检查**:
    *   确保已安装 `nmap` 和 `graphviz` (`dot`)。
    *   识别当前机器的本地网段（如 `192.168.31.0/24`）。

2.  **存活探测**:
    *   使用 `ping` 循环或 `nmap -sn` 快速填充 ARP/Neighbor 表。
    *   获取所有处于 `REACHABLE` 或 `STALE` 状态的活跃 IP。

3.  **深度扫描与指纹识别**:
    *   使用 `sudo nmap -A` 对活跃 IP 进行扫描，重点探测以下端口：
        *   `22` (SSH), `53` (DNS), `80/443/8080` (Web 管理), `5000` (NAS/AirPlay), `8123` (Home Assistant), `32400` (Plex)。
    *   识别设备品牌（如 Xiaomi, Apple, Nintendo, Sony, Roborock）。

4.  **生成拓扑图**:
    *   根据扫描结果编写 `topology.dot` 文件。
    *   使用 `dot -Tpng topology.dot -o topology.png` 渲染成图片。

## 资源使用

*   **脚本**: `scripts/scan_and_map.sh` 可作为自动化执行的参考。
*   **DOT 模板**:
    ```dot
    digraph G {
        rankdir=LR;
        Internet [shape=cloud];
        Gateway [label="Router\n192.168.1.1", color=orange];
        Internet -> Gateway;
        Gateway -> "Device 1";
        ...
    }
    ```

## 注意事项

*   **权限**: `nmap` 的 OS 指纹识别和某些扫描需要 `sudo` 权限。
*   **准确性**: 无线设备的 MAC 地址可能会随机化，指纹识别依赖于开放端口和响应特征，仅供参考。
*   **隐私**: 严禁在未经授权的网络上运行扫描。
