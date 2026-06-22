#!/bin/bash
# Start OpenKore to connect to Laniakea Server

OPENKORE_PATH="/Users/rongmauhong/Documents/Repo/tools/openkore-for-test"
RATHENA_PATH="/Users/rongmauhong/Documents/Repo/laniakea-server"

echo "=== OpenKore Launcher for Laniakea Server ==="
echo ""

# Check if rAthena servers are running
RUNNING=$(ps aux | grep -E "login-server|char-server|map-server" | grep -v grep)
if [ -z "$RUNNING" ]; then
    echo "⚠️  Warning: rAthena servers are NOT running!"
    echo ""
    read -p "Start rAthena servers first? (y/n): " confirm
    if [[ "$confirm" == [yY] ]]; then
        echo "Starting rAthena servers..."
        cd "$RATHENA_PATH"
        ./start.sh
        echo "Waiting 5 seconds for servers to initialize..."
        sleep 5
    else
        echo "Proceeding without servers (connection will fail)..."
    fi
else
    echo "✅ rAthena servers are running"
fi

echo ""
echo "Starting OpenKore..."
echo "Server: Laniakea Server (127.0.0.1:6900)"
echo "Account: testbot / testbot123"
echo ""

# Choose interface
echo "Choose OpenKore interface:"
echo "  1) Console"
echo "  2) Tk (GUI) (default)"
echo ""

INTERFACE="Tk"
while true; do
    read -p "Interface [1-2] (Enter = 2): " choice
    choice="${choice:-2}"
    case "$choice" in
        1|console|Console) INTERFACE="Console"; break ;;
        2|tk|Tk|TK) INTERFACE="Tk"; break ;;
        *) echo "Invalid choice. Please enter 1-2 (or Console/Tk)." ;;
    esac
done

echo ""
echo "Selected interface: $INTERFACE"

cd "$OPENKORE_PATH"

# Tk on macOS uses X11 (XQuartz). Prefer DISPLAY from launchd (what XQuartz exports),
# otherwise Tk may default to ":0" and fail.
if [ "$INTERFACE" = "Tk" ]; then
    LAUNCHCTL_DISPLAY=$(launchctl getenv DISPLAY 2>/dev/null || true)
    if [ -n "$LAUNCHCTL_DISPLAY" ]; then
        export DISPLAY="$LAUNCHCTL_DISPLAY"
    else
        echo "⚠️  Tk needs XQuartz (X11) to be running. Trying to start XQuartz..."
        open -gja XQuartz || true
        sleep 2
        LAUNCHCTL_DISPLAY=$(launchctl getenv DISPLAY 2>/dev/null || true)
        if [ -n "$LAUNCHCTL_DISPLAY" ]; then
            export DISPLAY="$LAUNCHCTL_DISPLAY"
        else
            echo "⚠️  Could not detect DISPLAY from XQuartz yet."
            echo "   If you just installed XQuartz, you may need to log out and log back in, then run this again."
        fi
    fi
fi

env -u PERL5LIB -u PERL_LOCAL_LIB_ROOT -u PERL_MB_OPT -u PERL_MM_OPT -u PERL5OPT -u PERLLIB \
    /opt/homebrew/bin/perl openkore.pl --interface="$INTERFACE"
