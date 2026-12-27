import CoreAudio
import Foundation

guard CommandLine.arguments.count == 2 else {
    print("usage: forcemic <microphone name>")
    exit(1)
}
let mic = CommandLine.arguments[1]
let system = AudioObjectID(kAudioObjectSystemObject)

func address(_ selector: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
    .init(mSelector: selector, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
}

func number(_ id: AudioObjectID, _ selector: AudioObjectPropertySelector) -> UInt32 {
    var addr = address(selector), value: UInt32 = 0, size = UInt32(MemoryLayout<UInt32>.size)
    AudioObjectGetPropertyData(id, &addr, 0, nil, &size, &value)
    return value
}

func name(_ id: AudioObjectID) -> String {
    var addr = address(kAudioObjectPropertyName), value: Unmanaged<CFString>?
    var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    AudioObjectGetPropertyData(id, &addr, 0, nil, &size, &value)
    return value?.takeRetainedValue() as String? ?? ""
}

func devices() -> [AudioObjectID] {
    var addr = address(kAudioHardwarePropertyDevices), size: UInt32 = 0
    AudioObjectGetPropertyDataSize(system, &addr, 0, nil, &size)
    var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
    AudioObjectGetPropertyData(system, &addr, 0, nil, &size, &ids)
    return ids
}

func fix() {
    let current = number(system, kAudioHardwarePropertyDefaultInputDevice)
    guard number(current, kAudioDevicePropertyTransportType) == kAudioDeviceTransportTypeBluetooth,
          var target = devices().first(where: { name($0) == mic })
    else { return }
    var addr = address(kAudioHardwarePropertyDefaultInputDevice)
    AudioObjectSetPropertyData(system, &addr, 0, nil, UInt32(MemoryLayout<AudioObjectID>.size), &target)
}

for selector in [kAudioHardwarePropertyDefaultInputDevice, kAudioHardwarePropertyDevices] {
    var addr = address(selector)
    AudioObjectAddPropertyListenerBlock(system, &addr, .main) { _, _ in fix() }
}
fix()
dispatchMain()
