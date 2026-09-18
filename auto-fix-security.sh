#!/bin/bash

# ==========================================
# AUTO MAINTENANCE SCRIPT (LINUX MINT & TERMUX)
# ==========================================

# 1. DETEKSI LINGKUNGAN
if [ -d "/data/data/com.termux" ]; then
    ENV="TERMUX"
else
    ENV="LINUX"
fi

echo "=========================================="
echo " Running Auto Maintenance ($ENV Mode)"
echo "=========================================="

# 2. CEK KONEKSI INTERNET
ping -c 1 1.1.1.1 > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "[!] Error: Tidak ada koneksi internet!"
    exit 1
fi

# 3. EKSEKUSI SESUAI LINGKUNGAN
if [ "$ENV" = "TERMUX" ]; then
    echo "[1/2] Memperbarui paket internal Termux..."
    pkg update -y && pkg upgrade -y

    echo "[2/2] Membersihkan cache Termux..."
    pkg clean
    
    echo "=========================================="
    echo "[OK] Pemeliharaan Termux Selesai!"
    echo "=========================================="

else
    # CEK BATAS AMAN BATERAI (LINUX LAPTOP)
    if [ -d "/sys/class/power_supply/BAT0" ]; then
        CAPACITY=$(cat /sys/class/power_supply/BAT0/capacity)
        STATUS=$(cat /sys/class/power_supply/BAT1/status 2>/dev/null || cat /sys/class/power_supply/BAT0/status)
        
        if [ "$STATUS" = "Discharging" ] && [ "$CAPACITY" -lt 20 ]; then
            echo "[!] Baterai di bawah 20% ($CAPACITY%). Batalkan update demi keamanan!"
            exit 1
        fi
    fi

    echo "[1/4] Memperbarui daftar paket sistem..."
    sudo apt-get update -y

    echo "[2/4] Mengunduh & menginstal pembaruan..."
    sudo DEBIAN_FRONTEND=noninteractive apt-get dist-upgrade -y

    echo "[3/4] Membersihkan paket tua & log sampah..."
    sudo apt-get autoremove -y
    sudo apt-get autoclean -y
    sudo journalctl --vacuum-size=100M > /dev/null 2>&1

    echo "[4/4] Memastikan Firewall (UFW) Aktif..."
    if command -v ufw > /dev/null 2>&1; then
        sudo ufw --force enable > /dev/null 2>&1
        echo "Firewall status: Aktif"
    fi

    echo "=========================================="
    echo "[OK] Pemeliharaan Linux Mint Selesai!"
    echo "=========================================="
fi
