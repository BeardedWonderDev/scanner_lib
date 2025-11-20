import Foundation
import CInateckScannerCMD

private func string(from pointer: UnsafePointer<CChar>?) -> String? {
    guard let pointer else { return nil }
    return String(cString: pointer)
}

/// Swift wrapper around the command-only Inateck scanner library.
public enum ScannerCMD {
    @discardableResult
    public static func notifyDataResult(_ data: Data) -> String? {
        data.withUnsafeBytes { buffer in
            string(from: inateck_scanner_cmd_notify_data_result(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count)))
        }
    }

    @discardableResult
    public static func auth() -> String? {
        string(from: inateck_scanner_cmd_auth())
    }

    public static func checkAuthResult(_ data: Data) -> Int32 {
        data.withUnsafeBytes { buffer in
            inateck_scanner_cmd_check_auth_result(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count))
        }
    }

    public static func softwareVersion() -> String? {
        string(from: inateck_scanner_cmd_software_version())
    }

    @discardableResult
    public static func softwareResult(_ data: Data) -> String? {
        data.withUnsafeBytes { buffer in
            string(from: inateck_scanner_cmd_software_result(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count)))
        }
    }

    @discardableResult
    public static func setBee(voiceTime: UInt8, silentTime: UInt8, count: UInt8) -> String? {
        string(from: inateck_scanner_cmd_set_bee(voiceTime, silentTime, count))
    }

    public static func checkResult(_ data: Data) -> UInt8 {
        data.withUnsafeBytes { buffer in
            inateck_scanner_cmd_check_result(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count))
        }
    }

    @discardableResult
    public static func setLED(color: UInt8, lightTime: UInt8, darkTime: UInt8, count: UInt8) -> String? {
        string(from: inateck_scanner_cmd_set_led(color, lightTime, darkTime, count))
    }

    @discardableResult
    public static func setName(_ name: String) -> String? {
        name.withCString { string(from: inateck_scanner_cmd_set_name($0)) }
    }

    @discardableResult
    public static func setTime(_ time: String) -> String? {
        time.withCString { string(from: inateck_scanner_cmd_set_time($0)) }
    }

    public static func getSettings() -> String? {
        string(from: inateck_scanner_cmd_get_settings())
    }

    @discardableResult
    public static func getSettingsResult(deviceType: Int32, data: Data) -> String? {
        data.withUnsafeBytes { buffer in
            string(from: inateck_scanner_cmd_get_settings_result(deviceType, buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count)))
        }
    }

    @discardableResult
    public static func setSettings(deviceType: Int32, readData: Data, command: String) -> String? {
        readData.withUnsafeBytes { buffer in
            command.withCString { cmdPtr in
                string(from: inateck_scanner_cmd_set_settings(deviceType, buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count), cmdPtr))
            }
        }
    }

    @discardableResult
    public static func openAllCode() -> String? {
        string(from: inateck_scanner_cmd_open_all_code())
    }

    @discardableResult
    public static func closeAllCode() -> String? {
        string(from: inateck_scanner_cmd_close_all_code())
    }

    @discardableResult
    public static func resetAllCode() -> String? {
        string(from: inateck_scanner_cmd_reset_all_code())
    }

    public static func prefix() -> String? {
        string(from: inateck_scanner_cmd_get_prefix())
    }

    @discardableResult
    public static func setPrefix(_ data: Data) -> String? {
        data.withUnsafeBytes { buffer in
            string(from: inateck_scanner_cmd_set_prefix(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count)))
        }
    }

    public static func suffix() -> String? {
        string(from: inateck_scanner_cmd_get_suffix())
    }

    @discardableResult
    public static func setSuffix(_ data: Data) -> String? {
        data.withUnsafeBytes { buffer in
            string(from: inateck_scanner_cmd_set_suffix(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count)))
        }
    }

    @discardableResult
    public static func affixResult(_ data: Data) -> String? {
        data.withUnsafeBytes { buffer in
            string(from: inateck_scanner_cmd_get_affix_result(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count)))
        }
    }

    public static func resetCommand() -> String? {
        string(from: inateck_scanner_cmd_get_reset())
    }

    public static func restartCommand() -> String? {
        string(from: inateck_scanner_cmd_get_restart())
    }

    public static func inventoryUploadCache() -> String? {
        string(from: inateck_scanner_cmd_get_inventory_upload_cache())
    }

    public static func inventoryUploadCount() -> String? {
        string(from: inateck_scanner_cmd_get_inventory_upload_count())
    }

    public static func inventoryClearCache() -> String? {
        string(from: inateck_scanner_cmd_get_inventory_clear_cache())
    }

    public static func macAddress() -> String? {
        string(from: inateck_scanner_cmd_get_mac())
    }

    @discardableResult
    public static func macAddressResult(_ data: Data) -> String? {
        data.withUnsafeBytes { buffer in
            string(from: inateck_scanner_cmd_get_mac_result(buffer.bindMemory(to: UInt8.self).baseAddress, UInt(buffer.count)))
        }
    }

    public static func version() -> String? {
        string(from: inateck_scanner_cmd_get_version())
    }

    @discardableResult
    public static func hidOutput(_ outputType: UInt8) -> String? {
        string(from: inateck_scanner_cmd_get_hid_output(outputType))
    }
}
