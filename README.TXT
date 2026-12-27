forcemic - switches the Mac's mic back when Bluetooth headphones take over.

build    swiftc -O forcemic.swift -o forcemic
mic      set the name in forcemic.swift, then rebuild
runs     ~/Library/LaunchAgents/local.forcemic.plist
stop     launchctl bootout gui/$(id -u)/local.forcemic
