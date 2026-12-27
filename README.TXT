forcemic switches the Mac's mic back when Bluetooth headphones take over.

build    swiftc -O forcemic.swift -o forcemic
run      ./forcemic "Razer Seiren V3 Mini"
login    ~/Library/LaunchAgents/local.forcemic.plist (set the mic name there)
stop     launchctl bootout gui/$(id -u)/local.forcemic
