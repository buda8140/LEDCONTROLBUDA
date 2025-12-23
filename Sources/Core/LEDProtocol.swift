import Foundation

/// Unified Protocol for BLEDDM / BLEDOM / Lotus Lantern Controllers
/// Supports both short (3-8 byte) and long (9-byte) command formats.
struct LEDProtocol {
    
    enum CommandType: UInt8 {
        case power = 0x04
        case brightness = 0x01
        case speed = 0x02
        case color = 0x05
        case mode = 0x06
    }
    
    // MARK: - Power
    static func power(_ on: Bool) -> [[UInt8]] {
        return [
            // Format 1: Short (CC2333 / CC2433) - Most reliable for BLEDDM
            on ? [0xCC, 0x23, 0x33] : [0xCC, 0x24, 0x33],
            // Format 2: 9-byte fallback
            [0x7E, 0x00, 0x04, on ? 0x01 : 0x00, 0x00, 0x00, 0x00, 0x00, 0xEF]
        ]
    }
    
    // MARK: - Color
    static func color(r: Int, g: Int, b: Int) -> [[UInt8]] {
        let r = UInt8(clamping: r)
        let g = UInt8(clamping: g)
        let b = UInt8(clamping: b)
        
        return [
            // Format 1: 7-byte (56 RR GG BB 00 F0 AA)
            [0x56, r, g, b, 0x00, 0xF0, 0xAA],
            // Format 2: 9-byte (7E 00 05 03 RR GG BB 00 EF)
            [0x7E, 0x00, 0x05, 0x03, r, g, b, 0x00, 0xEF]
        ]
    }
    
    // MARK: - Brightness
    static func brightness(_ value: Int) -> [[UInt8]] {
        let val = UInt8(clamping: value)
        return [
            // Format 1: 4-byte (31 BB 00 00)
            [0x31, val, 0x00, 0x00],
            // Format 2: 9-byte
            [0x7E, 0x00, 0x01, val, 0x00, 0x00, 0x00, 0x00, 0xEF]
        ]
    }
    
    // MARK: - Speed
    static func speed(_ value: Int) -> [[UInt8]] {
        let val = UInt8(clamping: value)
        return [
            // Format 1: (32 SS 00 00)
            [0x32, val, 0x00, 0x00],
            // Format 2: 9-byte
            [0x7E, 0x00, 0x02, val, 0x00, 0x00, 0x00, 0x00, 0xEF]
        ]
    }
    
    // MARK: - Mode
    static func mode(_ value: UInt8) -> [[UInt8]] {
        return [
            // Format 1: (BB MV 00 00) - Some controllers use BB for mode
            [0xBB, value, 0x00, 0x00],
            // Format 2: 9-byte
            [0x7E, 0x00, 0x06, value, 0x00, 0x00, 0x00, 0x00, 0xEF]
        ]
    }
}
