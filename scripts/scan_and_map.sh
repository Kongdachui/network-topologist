#!/bin/bash
# scan_and_map.sh - Scans local network and generates topology

SUBNET=$(ip addr | grep -w "inet" | grep -v "127.0.0.1" | awk '{print $2}' | cut -d/ -f1 | cut -d. -f1-3)".0/24"
OUTPUT_DOT="topology.dot"
OUTPUT_PNG="topology.png"

echo "Scanning subnet: $SUBNET..."

# 1. Quick Ping Sweep to populate ARP/Neighbor table
for i in {1..254}; do ping -c 1 -W 1 ${SUBNET%.0/24}.$i > /dev/null 2>&1 & done
sleep 2

# 2. Get active IPs
IPS=$(ip neigh show | grep -v "INCOMPLETE" | awk '{print $1}' | tr '\n' ',' | sed 's/,$//')

if [ -z "$IPS" ]; then
    echo "No active hosts found."
    exit 1
fi

echo "Active hosts: $IPS"

# 3. Detailed Nmap Scan (requires sudo for OS detection)
echo "Performing detailed scan (may require sudo)..."
sudo nmap -A -p 22,53,80,443,5000,8080,8123,32400 $IPS -oX scan_results.xml

# 4. (Simplified) Generate DOT file based on results
# In a real skill, we might use a more robust parser, 
# but for this script we'll use the logic we established.
cat <<EOF > $OUTPUT_DOT
digraph NetworkTopology {
    rankdir=LR;
    node [shape=box, style=filled, color=lightblue];
    Internet [shape=cloud, color=lightgrey];
    
    # Static nodes for common infrastructure identified
    Router [label="Xiaomi Router\n192.168.31.1", color=orange];
    Internet -> Router;
EOF

# Append identified hosts from nmap output (simplified grep parsing)
grep "Nmap scan report for" scan_results.xml | awk '{print $NF}' | tr -d '()' | while read ip; do
    if [ "$ip" != "192.168.31.1" ]; then
        echo "    Router -> \"$ip\";" >> $OUTPUT_DOT
    fi
done

echo "}" >> $OUTPUT_DOT

# 5. Generate PNG
dot -Tpng $OUTPUT_DOT -o $OUTPUT_PNG
echo "Topology saved to $OUTPUT_PNG"
