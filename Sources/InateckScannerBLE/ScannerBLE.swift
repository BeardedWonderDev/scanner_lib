import Foundation
import CInateckScannerBLE

private func string(from pointer: UnsafePointer<CChar>?) -> String? {
    guard let pointer else { return nil }
    return String(cString: pointer)
}

/// Swift wrapper around the Bluetooth-enabled Inateck scanner library.
public enum ScannerBLE {
    public typealias Callback = (String) -> Void

    private static var discoverCallback: Callback?
    private static var codeCallbacks: [String: Callback] = [:]
    private static var disconnectCallbacks: [String: Callback] = [:]
    private static let callbackQueue = DispatchQueue(label: "com.inateck.scanner.ble.callback")

    private static let discoverTrampoline: @convention(c) (UnsafePointer<CChar>?) -> Void = { deviceCString in
        guard let deviceCString else { return }
        let deviceId = String(cString: deviceCString)
        callbackQueue.async {
            discoverCallback?(deviceId)
        }
    }

    private static let codeTrampoline: @convention(c) (UnsafePointer<CChar>?) -> Void = { codeCString in
        guard let codeCString else { return }
        let payload = String(cString: codeCString)
        callbackQueue.async {
            codeCallbacks.values.forEach { $0(payload) }
        }
    }

    private static let disconnectTrampoline: @convention(c) (UnsafePointer<CChar>?) -> Void = { deviceCString in
        guard let deviceCString else { return }
        let deviceId = String(cString: deviceCString)
        callbackQueue.async {
            disconnectCallbacks[deviceId]?(deviceId)
        }
    }

    @discardableResult
    public static func initialize() -> String? {
        string(from: inateck_scanner_ble_init())
    }

    @discardableResult
    public static func setDiscoverCallback(_ callback: @escaping Callback) -> String? {
        callbackQueue.sync {
            discoverCallback = callback
        }
        return string(from: inateck_scanner_ble_set_discover_callback(discoverTrampoline))
    }

    @discardableResult
    public static func waitAvailable() -> String? {
        string(from: inateck_scanner_ble_wait_available())
    }

    @discardableResult
    public static func startDiscover() -> String? {
        string(from: inateck_scanner_ble_start_discover())
    }

    @discardableResult
    public static func stopDiscover() -> String? {
        string(from: inateck_scanner_ble_stop_discover())
    }

    @discardableResult
    public static func devices() -> String? {
        string(from: inateck_scanner_ble_get_devices())
    }

    @discardableResult
    public static func connect(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_connect($0)) }
    }

    @discardableResult
    public static func checkCommunication(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_check_communication($0)) }
    }

    @discardableResult
    public static func auth(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_auth($0)) }
    }

    @discardableResult
    public static func setCodeCallback(deviceID: String, callback: @escaping Callback) -> String? {
        callbackQueue.sync {
            codeCallbacks[deviceID] = callback
        }
        return deviceID.withCString { idPtr in
            string(from: inateck_scanner_ble_set_code_callback(idPtr, codeTrampoline))
        }
    }

    @discardableResult
    public static func setDisconnectCallback(deviceID: String, callback: @escaping Callback) -> String? {
        callbackQueue.sync {
            disconnectCallbacks[deviceID] = callback
        }
        return deviceID.withCString { idPtr in
            string(from: inateck_scanner_ble_set_disconnect_callback(idPtr, disconnectTrampoline))
        }
    }

    @discardableResult
    public static func disconnect(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_disconnect($0)) }
    }

    @discardableResult
    public static func battery(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_get_battery($0)) }
    }

    @discardableResult
    public static func hardwareVersion(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_get_hardware_version($0)) }
    }

    @discardableResult
    public static func beeOrShake(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_bee_or_shake($0)) }
    }

    @discardableResult
    public static func setBee(deviceID: String, voiceTime: UInt8, silentTime: UInt8, count: UInt8) -> String? {
        deviceID.withCString { idPtr in
            string(from: inateck_scanner_set_bee(idPtr, voiceTime, silentTime, count))
        }
    }

    @discardableResult
    public static func setLED(deviceID: String, color: UInt8, lightTime: UInt8, darkTime: UInt8, count: UInt8) -> String? {
        deviceID.withCString { idPtr in
            string(from: inateck_scanner_set_led(idPtr, color, lightTime, darkTime, count))
        }
    }

    @discardableResult
    public static func softwareVersion(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_get_software_version($0)) }
    }

    @discardableResult
    public static func macAddress(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_get_mac($0)) }
    }

    @discardableResult
    public static func settingInfo(deviceID: String, deviceType: Int32) -> String? {
        deviceID.withCString { idPtr in
            string(from: inateck_scanner_ble_get_setting_info(idPtr, deviceType))
        }
    }

    @discardableResult
    public static func setSettingInfo(deviceID: String, command: String, deviceType: Int32) -> String? {
        deviceID.withCString { idPtr in
            command.withCString { cmdPtr in
                string(from: inateck_scanner_ble_set_setting_info(idPtr, cmdPtr, deviceType))
            }
        }
    }

    @discardableResult
    public static func setName(deviceID: String, name: String) -> String? {
        deviceID.withCString { idPtr in
            name.withCString { namePtr in
                string(from: inateck_scanner_ble_set_name(idPtr, namePtr))
            }
        }
    }

    @discardableResult
    public static func setTime(deviceID: String, hour: Int32, minute: Int32, second: Int32, year: Int32, month: Int32, day: Int32) -> String? {
        deviceID.withCString { idPtr in
            string(from: inateck_scanner_ble_set_time(idPtr, hour, minute, second, year, month, day))
        }
    }

    @discardableResult
    public static func inventoryClearCache(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_inventory_clear_cache($0)) }
    }

    @discardableResult
    public static func inventoryUploadCache(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_inventory_upload_cache($0)) }
    }

    @discardableResult
    public static func inventoryUploadCacheNumber(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_inventory_upload_cache_number($0)) }
    }

    @discardableResult
    public static func reset(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_reset($0)) }
    }

    @discardableResult
    public static func restart(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_restart($0)) }
    }

    @discardableResult
    public static func closeAllCode(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_close_all_code($0)) }
    }

    @discardableResult
    public static func openAllCode(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_open_all_code($0)) }
    }

    @discardableResult
    public static func resetAllCode(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_reset_all_code($0)) }
    }

    @discardableResult
    public static func prefix(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_get_prefix($0)) }
    }

    @discardableResult
    public static func setPrefix(deviceID: String, prefix: [UInt8]) -> String? {
        deviceID.withCString { idPtr in
            prefix.withUnsafeBufferPointer { buffer in
                string(from: inateck_scanner_ble_set_prefix(idPtr, buffer.baseAddress, UInt(prefix.count)))
            }
        }
    }

    @discardableResult
    public static func suffix(deviceID: String) -> String? {
        deviceID.withCString { string(from: inateck_scanner_ble_get_suffix($0)) }
    }

    @discardableResult
    public static func setSuffix(deviceID: String, suffix: [UInt8]) -> String? {
        deviceID.withCString { idPtr in
            suffix.withUnsafeBufferPointer { buffer in
                string(from: inateck_scanner_ble_set_suffix(idPtr, buffer.baseAddress, UInt(suffix.count)))
            }
        }
    }

    public static func sdkVersion() -> String? {
        string(from: inateck_scanner_ble_sdk_version())
    }

    @discardableResult
    public static func setDebug(isDebug: Bool) -> Int32 {
        inateck_scanner_ble_set_debug(isDebug ? 1 : 0)
    }

    @discardableResult
    public static func sendHIDText(_ text: String) -> Int32 {
        text.withCString { inateck_scanner_ble_send_hid_text($0) }
    }

    @discardableResult
    public static func setHIDOutput(deviceID: String, outputType: Int32) -> String? {
        deviceID.withCString { idPtr in
            string(from: inateck_scanner_ble_set_hid_output(idPtr, outputType))
        }
    }
}
