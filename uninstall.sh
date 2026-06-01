#!/bin/bash
set -e

echo "DevCrh EcoPrint ECO-5890 CUPS driver uninstaller"
echo "-----------------------------------------"
echo ""

if [ "$(id -u)" -ne 0 ]; then
    echo "This script requires root user access."
    echo "Re-run as root user."
    exit 1
fi

PRINTER_NAME="${PRINTER_NAME:-ECO-5890}"
CUPSD_CONF="/etc/cups/cupsd.conf"

SERVERROOT=$(grep '^ServerRoot' "$CUPSD_CONF" 2>/dev/null | awk '{print $2}')
SERVERBIN=$(grep '^ServerBin' "$CUPSD_CONF" 2>/dev/null | awk '{print $2}')
DATADIR=$(grep '^DataDir' "$CUPSD_CONF" 2>/dev/null | awk '{print $2}')

if [ -z "$SERVERROOT" ]; then
    SERVERROOT="/etc/cups"
fi

if [ -z "$FILTERDIR" ]; then
    if [ -z "$SERVERBIN" ]; then
        FILTERDIR="/usr/lib/cups/filter"
    elif [ "${SERVERBIN:0:1}" = "/" ]; then
        FILTERDIR="$SERVERBIN/filter"
    else
        FILTERDIR="$SERVERROOT/$SERVERBIN/filter"
    fi
fi

if [ -z "$PPDDIR" ]; then
    if [ -z "$DATADIR" ]; then
        PPDDIR="/usr/share/cups/model/EcoPrint"
    elif [ "${DATADIR:0:1}" = "/" ]; then
        PPDDIR="$DATADIR/model/EcoPrint"
    else
        PPDDIR="$SERVERROOT/$DATADIR/model/EcoPrint"
    fi
fi

echo "Printer queue = $PRINTER_NAME"
echo "FILTERDIR     = $FILTERDIR"
echo "PPDDIR        = $PPDDIR"
echo ""

echo "Removing printer queue if it exists..."
if lpstat -p "$PRINTER_NAME" >/dev/null 2>&1; then
    lpadmin -x "$PRINTER_NAME"
    echo "Removed printer queue: $PRINTER_NAME"
else
    echo "Printer queue not found: $PRINTER_NAME"
fi
echo ""

echo "Removing filter driver..."
if [ -f "$FILTERDIR/rastertotmir" ]; then
    rm -f "$FILTERDIR/rastertotmir"
    echo "Removed: $FILTERDIR/rastertotmir"
else
    echo "Filter not found: $FILTERDIR/rastertotmir"
fi
echo ""

echo "Removing PPD files..."
if [ -d "$PPDDIR" ]; then
    rm -f "$PPDDIR"/*.ppd

    if [ -z "$(find "$PPDDIR" -mindepth 1 -print -quit 2>/dev/null)" ]; then
        rmdir "$PPDDIR"
        echo "Removed empty directory: $PPDDIR"
    else
        echo "PPD directory not empty, kept: $PPDDIR"
    fi
else
    echo "PPD directory not found: $PPDDIR"
fi
echo ""

echo "Restarting CUPS..."
if command -v systemctl >/dev/null 2>&1; then
    systemctl restart cups 2>/dev/null || systemctl restart org.cups.cupsd 2>/dev/null || true
elif [ -x /etc/init.d/cups ]; then
    /etc/init.d/cups restart
elif [ -x /etc/init.d/cupsys ]; then
    /etc/init.d/cupsys restart
else
    echo "Could not restart CUPS. Please restart it manually."
fi
echo ""

echo "Uninstallation completed."
