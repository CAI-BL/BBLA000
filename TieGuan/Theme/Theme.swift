import SwiftUI

extension Color {
    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        var value: UInt64 = 0
        Scanner(string: s).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self = Color(red: r, green: g, blue: b)
    }
}

enum Theme {
    static let bgTop = Color(hex: "10241A")
    static let bgMid = Color(hex: "0A1710")
    static let bgBottom = Color(hex: "050C08")

    static let card = Color(hex: "18211D")
    static let cardSoft = Color(hex: "1E2A24")

    static let green = Color(hex: "3BE38B")
    static let mint = Color(hex: "7BF7C6")
    static let teal = Color(hex: "17D2C2")
    static let lime = Color(hex: "B4F461")

    static let orange = Color(hex: "FF7A45")
    static let coral = Color(hex: "FF6B6B")
    static let pink = Color(hex: "FF6E8F")
    static let blue = Color(hex: "4CC2FF")
    static let purple = Color(hex: "B98BFF")
    static let gold = Color(hex: "FFC24B")

    static let text = Color.white
    static let sub = Color(hex: "94A79D")
    static let subDim = Color(hex: "6C7F76")
    static let divider = Color.white.opacity(0.07)

    static let hero = LinearGradient(colors: [Color(hex: "3AE08C"), Color(hex: "0FC9B4")],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)
    static let cardio = LinearGradient(colors: [Color(hex: "FF5F6D"), Color(hex: "FF9B3D")],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
    static let strength = LinearGradient(colors: [Color(hex: "18D6A8"), Color(hex: "12AEF0")],
                                         startPoint: .topLeading, endPoint: .bottomTrailing)
    static let ring = LinearGradient(colors: [Color(hex: "E9FFD0"), Color(hex: "3BE38B")],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)
}

extension MuscleGroup {
    var color: Color {
        switch self {
        case .chest:    return Theme.coral
        case .back:     return Theme.blue
        case .legs:     return Theme.green
        case .shoulder: return Theme.gold
        case .arm:      return Theme.purple
        case .cardio:   return Theme.orange
        }
    }
}

// MARK: - 背景

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.bgTop, Theme.bgMid, Theme.bgBottom],
                           startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Color(hex: "2BE08B").opacity(0.20), .clear],
                           center: .init(x: 0.5, y: -0.05), startRadius: 10, endRadius: 460)
            RadialGradient(colors: [Color(hex: "0FC9B4").opacity(0.10), .clear],
                           center: .init(x: 1.05, y: 0.45), startRadius: 10, endRadius: 380)
        }
        .ignoresSafeArea()
    }
}
