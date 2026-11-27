#!/bin/bash

REPORT="report.csv"

echo "ОТЧЕТ;" > "$REPORT"

echo "Параметр;Значение" >> "$REPORT"

hostname_val=$(hostname)
echo "Имя хоста;$hostname_val" >> "$REPORT"

cpu_cores=$(nproc)
cpu_model=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //')
echo "CPU (ядра, модель);$cpu_cores $cpu_model" >> "$REPORT"

ram_total=$(free -h | awk '/^Mem:/ {print $2}')
ram_type=$(sudo -n dmidecode -t 17 2>/dev/null | grep -m1 'Type:' | awk '{print $2}')
[ -z "$ram_type" ] && ram_type="N/A"
echo "ОЗУ (объём, тип);$ram_total $ram_type" >> "$REPORT"

disks=$(lsblk -o NAME,SIZE,MOUNTPOINT -l -n | tr '\n' '|')
disks=${disks%|}
echo "Диски (имя, размер, точка монтирования);$disks" >> "$REPORT"

users=$(cut -d: -f1 /etc/passwd | tr '\n' '|')
users=${users%|}
echo "Пользователи;$users" >> "$REPORT"

nic=$(ip -o link show | awk -F': ' '$2 != "lo" {print $2}' | head -1)
nic_speed=$(ethtool "$nic" 2>/dev/null | awk '/Speed:/ {print $2}')
[ -z "$nic_speed" ] && nic_speed="N/A"
echo "Сетевой адаптер (имя, скорость);$nic $nic_speed" >> "$REPORT"

echo "Отчёт сохранён в $REPORT"
echo "Параметр;Значение" > "$REPORT"

hostname_val=$(hostname)
echo "Имя хоста;$hostname_val" >> "$REPORT"

cpu_cores=$(nproc)
cpu_model=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //')
echo "CPU (ядра модель);$cpu_cores $cpu_model" >> "$REPORT"

ram_total=$(free -h | awk '/^Mem:/ {print $2}')
ram_type=$(sudo -n dmidecode -t 17 2>/dev/null | grep -m1 'Type:' | awk '{print $2}')
[ -z "$ram_type" ] && ram_type="N/A"
echo "ОЗУ (объём тип);$ram_total $ram_type" >> "$REPORT"

disks=$(lsblk -o NAME,SIZE,MOUNTPOINT -l -n | tr '\n' '|')
disks=${disks%|}
echo "Диски (имя размер точка монтирования);$disks" >> "$REPORT"

users=$(cut -d: -f1 /etc/passwd | tr '\n' '|')
users=${users%|}
echo "Пользователи;$users" >> "$REPORT"

nic=$(ip -o link show | awk -F': ' '$2 != "lo" {print $2}' | head -1)
nic_speed=$(ethtool "$nic" 2>/dev/null | awk '/Speed:/ {print $2}')
[ -z "$nic_speed" ] && nic_speed="N/A"
echo "Сетевой адаптер (имя скорость);$nic $nic_speed" >> "$REPORT"

echo "Отчёт сохранён в $REPORT"
