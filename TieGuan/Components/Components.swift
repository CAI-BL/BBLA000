import SwiftUI
import UIKit

// MARK: - 卡片

struct GlassCard: ViewModifier {
    var radius: CGFloat = 24
    var fill: Color = Theme.card.opacity(0.92)
    var strokeOpacity: Double = 0.07

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.white.opacity(strokeOpacity), lineWidth: 1)
            )
    }
}

extension View {
    func glassCard(radius: CGFloat = 24, fill: Color = Theme.card.opacity(0.92)) -> some View {
        modifier(GlassCard(radius: radius, fill: fill))
    }
}

// MARK: - 进度环

struct ProgressRing: View {
    var progress: Double
    var lineWidth: CGFloat = 16
    var gradient: LinearGradient = Theme.ring

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.16), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.02, min(progress, 1)))
                .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: Theme.green.opacity(0.5), radius: 8)
        }
    }
}

// MARK: - 胶囊标签

struct TagChip: View {
    var text: String
    var color: Color
    var filled: Bool = true

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(filled ? Color.black.opacity(0.78) : color)
            .background(
                Capsule().fill(filled ? color.opacity(0.9) : color.opacity(0.14))
            )
    }
}

// MARK: - 圆形图标按钮

struct RoundIconButton: View {
    var systemName: String
    var size: CGFloat = 42
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(Theme.green)
                .frame(width: size, height: size)
                .background(Circle().fill(Color.white.opacity(0.06)))
                .overlay(Circle().stroke(Theme.green.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 动作示意图小方块

struct ExerciseThumb: View {
    var icon: String
    var size: CGFloat = 56
    var radius: CGFloat = 16

    var body: some View {
        Group {
            if UIImage(named: icon) != nil {
                Image(icon)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: size * 0.42, weight: .regular))
                    .foregroundStyle(Theme.green.opacity(0.85))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }
}

// MARK: - 数字格式化

enum Fmt {
    static func volume(_ v: Double) -> String {
        if v >= 1000 {
            let t = v / 1000.0
            return String(format: "%.2f 吨", t)
        }
        return "\(Int(v.rounded())) kg"
    }

    static func oneDecimal(_ v: Double) -> String {
        String(format: "%.1f", v)
    }

    static func delta(_ v: Double, unit: String) -> String {
        let sign = v > 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", v))\(unit)"
    }

    static func day(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日"
        return f.string(from: date)
    }

    static func weekday(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        return ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][AppStore.calendar.component(.weekday, from: date) - 1]
    }

    static func time(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }
}

// MARK: - 空数据占位

struct EmptyHint: View {
    var text: String
    var systemName: String = "tray"

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemName)
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(Theme.subDim)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Theme.subDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }
}
