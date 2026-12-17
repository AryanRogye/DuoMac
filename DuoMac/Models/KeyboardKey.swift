//
//  KeyboardKey.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import SwiftUI

enum KeyboardKey: UInt8 {
    case escape = 0
    case lowerBrightness = 1
    case higherBrightness = 2
    case missionControl = 3
    case search = 4
    case siri = 5
    case doNotDisturb = 6
    case playbackBack = 7
    case playPause = 8
    case playbackForward = 9
    case mute = 10
    case lowerVolume = 11
    case higherVolume = 12
    case power = 13
    case backtick = 14
    case one = 15
    case two = 16
    case three = 17
    case four = 18
    case five = 19
    case six = 20
    case seven = 21
    case eight = 22
    case nine = 23
    case zero = 24
    case minus = 25
    case equal = 26
    case delete = 27
    case tab = 28
    case q = 29
    case w = 30
    case e = 31
    case r = 32
    case t = 33
    case y = 34
    case u = 35
    case i = 36
    case o = 37
    case p = 38
    case openBracket = 39
    case closeBracket = 40
    case backSlash = 41
    case capsLock = 42
    case a = 43
    case s = 44
    case d = 45
    case f = 46
    case g = 47
    case h = 48
    case j = 49
    case k = 50
    case l = 51
    case semiColon = 52
    case apostrophe = 53
    case returnKey = 54
    case leftShift = 55
    case z = 56
    case x = 57
    case c = 58
    case v = 59
    case b = 60
    case n = 61
    case m = 62
    case comma = 63
    case period = 64
    case forwardSlash = 65
    case rightShift = 66

    case globe = 67
    case control = 68
    case leftOption = 69
    case leftCommand = 70
    case space = 71
    case rightCommand = 72
    case rightOption = 73
    case leftArrow = 74
    case rightArrow = 75
    case topArrow = 76
    case bottomArrow = 77

    var useImage: Bool {
        switch self {
        case .lowerBrightness:  true
        case .higherBrightness: true
        case .missionControl:   true
        case .search:           true
        case .siri:             true
        case .doNotDisturb:     true
        case .playbackBack:     true
        case .playPause:        true
        case .playbackForward:  true
        case .mute:             true
        case .lowerVolume:      true
        case .higherVolume:     true
        case .globe:            true
        case .topArrow:         true
        case .rightArrow:       true
        case .bottomArrow:      true
        case .leftArrow:        true
        default:                false
        }
    }

    var image: String {
        switch self {
        case .lowerBrightness:  "sun.min"
        case .higherBrightness: "sun.max"
        case .missionControl:   "rectangle.3.offgrid"
        case .search:           "magnifyingglass"
        case .siri:             "mic"
        case .doNotDisturb:     "moon"
        case .playbackBack:     "backward"
        case .playPause:        "playpause"
        case .playbackForward:  "forward"
        case .mute:             "speaker"
        case .lowerVolume:      "speaker.1"
        case .higherVolume:     "speaker.3"
        case .globe:            "globe"
        case .topArrow:         "triangle.fill"
        case .bottomArrow:      "triangle.fill"
        case .leftArrow:        "triangle.fill"
        case .rightArrow:       "triangle.fill"
        default:                ""
        }
    }

    var rotation: CGFloat {
        switch self {
        case .topArrow: 0
        case .rightArrow: 90
        case .bottomArrow: 180
        case .leftArrow: 270
        default: 0
        }
    }

    var alignment: Alignment {
        switch self {
        case .escape: .bottomLeading
        case .delete: .bottomTrailing
        case .tab: .bottomLeading
        case .capsLock: .bottomLeading
        case .returnKey: .bottomTrailing
        case .leftShift: .bottomLeading
        case .rightShift: .bottomTrailing
        case .control: .bottom
        case .leftOption, .rightOption: .bottom
        case .leftCommand, .rightCommand: .bottom
        default: .center
        }
    }

    var label: String {
        switch self {
        case .escape: "esc"
        case .backtick: "`"
        case .one: "1"
        case .two: "2"
        case .three: "3"
        case .four: "4"
        case .five: "5"
        case .six: "6"
        case .seven: "7"
        case .eight: "8"
        case .nine: "9"
        case .zero: "0"
        case .minus: "-"
        case .equal: "="
        case .delete: "delete"
        case .tab: "tab"
        case .q: "Q"
        case .w: "W"
        case .e: "E"
        case .r: "R"
        case .t: "T"
        case .y: "Y"
        case .u: "U"
        case .i: "I"
        case .o: "O"
        case .p: "P"
        case .openBracket: "["
        case .closeBracket: "]"
        case .backSlash: "\\"
        case .capsLock: "caps lock"
        case .a: "A"
        case .s: "S"
        case .d: "D"
        case .f: "F"
        case .g: "G"
        case .h: "H"
        case .j: "J"
        case .k: "K"
        case .l: "L"
        case .semiColon: ";"
        case .apostrophe: "'"
        case .returnKey: "return"
        case .leftShift: "shift"
        case .z: "Z"
        case .x: "X"
        case .c: "C"
        case .v: "V"
        case .b: "B"
        case .n: "N"
        case .m: "M"
        case .comma: ","
        case .period: "."
        case .forwardSlash: "/"
        case .rightShift: "shift"
        case .control: "control"
        case .leftOption: "option"
        case .leftCommand: "command"
        case .rightCommand: "command"
        case .rightOption: "option"
        default: ""
        }
    }

    var name: String {
        switch self {
        case .escape: "Escape"
        case .lowerBrightness: "Lower Brightness"
        case .higherBrightness: "Higher Brightness"
        case .missionControl: "Mission Control"
        case .search: "Search"
        case .siri: "Siri"
        case .doNotDisturb: "Do Not Disturb"
        case .playbackBack: "Previous Track"
        case .playPause: "Play/Pause"
        case .playbackForward: "Next Track"
        case .mute: "Mute"
        case .lowerVolume: "Lower Volume"
        case .higherVolume: "Higher Volume"
        case .power: "Power"
        case .backtick: "Backtick"
        case .minus: "Minus"
        case .equal: "Equal"
        case .delete: "Delete"
        case .tab: "Tab"
        case .openBracket: "Open Bracket"
        case .closeBracket: "Close Bracket"
        case .backSlash: "Backslash"
        case .capsLock: "Caps Lock"
        case .semiColon: "Semicolon"
        case .apostrophe: "Apostrophe"
        case .returnKey: "Return"
        case .leftShift: "Left Shift"
        case .comma: "Comma"
        case .period: "Period"
        case .forwardSlash: "Forward Slash"
        case .rightShift: "Right Shift"
        case .globe: "Globe"
        case .control: "Control"
        case .leftOption: "Left Option"
        case .leftCommand: "Left Command"
        case .space: "Space"
        case .rightCommand: "Right Command"
        case .rightOption: "Right Option"
        case .leftArrow: "Left Arrow"
        case .rightArrow: "Right Arrow"
        case .topArrow: "Up Arrow"
        case .bottomArrow: "Down Arrow"
        case .one, .two, .three, .four, .five, .six, .seven, .eight, .nine, .zero,
             .q, .w, .e, .r, .t, .y, .u, .i, .o, .p,
             .a, .s, .d, .f, .g, .h, .j, .k, .l,
             .z, .x, .c, .v, .b, .n, .m:
            label
        }
    }

    var cgEventKey: UInt16 {
        switch self {
        case .escape: 0x35
        // Function-row positions for keys without a standard virtual key code.
        case .lowerBrightness: 0x7A // F1
        case .higherBrightness: 0x78 // F2
        case .missionControl: 0x63 // F3
        case .search: 0x76 // F4
        case .siri: 0x60 // F5
        case .doNotDisturb: 0x61 // F6
        case .playbackBack: 0x62 // F7
        case .playPause: 0x64 // F8
        case .playbackForward: 0x65 // F9
        case .mute: 0x4A
        case .lowerVolume: 0x49
        case .higherVolume: 0x48
        case .power: 0x7F // Legacy power key position
        case .backtick: 0x32
        case .one: 0x12
        case .two: 0x13
        case .three: 0x14
        case .four: 0x15
        case .five: 0x17
        case .six: 0x16
        case .seven: 0x1A
        case .eight: 0x1C
        case .nine: 0x19
        case .zero: 0x1D
        case .minus: 0x1B
        case .equal: 0x18
        case .delete: 0x33
        case .tab: 0x30
        case .q: 0x0C
        case .w: 0x0D
        case .e: 0x0E
        case .r: 0x0F
        case .t: 0x11
        case .y: 0x10
        case .u: 0x20
        case .i: 0x22
        case .o: 0x1F
        case .p: 0x23
        case .openBracket: 0x21
        case .closeBracket: 0x1E
        case .backSlash: 0x2A
        case .capsLock: 0x39
        case .a: 0x00
        case .s: 0x01
        case .d: 0x02
        case .f: 0x03
        case .g: 0x05
        case .h: 0x04
        case .j: 0x26
        case .k: 0x28
        case .l: 0x25
        case .semiColon: 0x29
        case .apostrophe: 0x27
        case .returnKey: 0x24
        case .leftShift: 0x38
        case .z: 0x06
        case .x: 0x07
        case .c: 0x08
        case .v: 0x09
        case .b: 0x0B
        case .n: 0x2D
        case .m: 0x2E
        case .comma: 0x2B
        case .period: 0x2F
        case .forwardSlash: 0x2C
        case .rightShift: 0x3C
        case .globe: 0x3F
        case .control: 0x3B
        case .leftOption: 0x3A
        case .leftCommand: 0x37
        case .space: 0x31
        case .rightCommand: 0x36
        case .rightOption: 0x3D
        case .leftArrow: 0x7B
        case .rightArrow: 0x7C
        case .topArrow: 0x7E
        case .bottomArrow: 0x7D
        }
    }

    var height: CGFloat { 476 }
    var width: CGFloat {
        switch self {
        case .escape: 734
        case .delete: 752
        case .tab: 764
        case .capsLock: 895
        case .returnKey: 905
        case .leftShift: 1175
        case .rightShift: 1182
        case .leftCommand, .rightCommand: 604
        case .space: 2720
        default: 476
        }
    }
}
