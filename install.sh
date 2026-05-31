#!/bin/bash
set -e

echo "DevCrh EcoPrint ECO-5890 CUPS driver installer"
echo "---------------------------------------"
echo ""

if [ "$(id -u)" -ne 0 ]; then
    echo "This script requires root user access."
    echo "Re-run as root user."
    exit 1
fi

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

echo "FILTERDIR = $FILTERDIR"
echo "PPDDIR    = $PPDDIR"
echo ""

INSTALL="/usr/bin/install"

if [ ! -x ./build/rastertotmir ]; then
    echo "Filter ./build/rastertotmir not found or not executable."
    echo "Run ./build.sh first."
    exit 1
fi

echo "Installing filter driver..."
$INSTALL -m 755 -d "$FILTERDIR"
$INSTALL -m 755 ./build/rastertotmir "$FILTERDIR/rastertotmir"
echo ""

echo "Installing PPD files..."
$INSTALL -m 755 -d "$PPDDIR"
$INSTALL -m 644 ./ppd/*.ppd "$PPDDIR"
echo ""

if [ -z "$RPMBUILD" ]; then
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
fi

echo "Installation completed."
echo "Add a printer queue using your OS printer tool, http://localhost:631, or http://127.0.0.1:631"
echo ""
