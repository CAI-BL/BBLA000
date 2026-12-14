import SwiftUI

struct AddCardioSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private var cardioItems: [ExerciseItem] { ExerciseLibrary.all.filter { $0.isCardio } }

    @State private var selectedIndex: Int = 0
    @State private var incline: Double = 12
    @State private var speed: Double = 5
    @State private var minutes: Double = 50
    @State private var heartAvg: Double = 123

    private var item: ExerciseItem { cardioItems[min(selectedIndex, cardioItems.count - 1)] }

    private var preview: WorkoutEntry {
        var e = WorkoutEntry(date: Date(), isCardio: true, name: item.name,
                             muscle: .cardio, icon: item.icon,
                             incline: incline, speed: speed, minutes: Int(minutes),
                             heartAvg: Int(heartAvg), heartMax: Int(heartAvg + 22))
        e.fillCardioDerived()
        return e
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // 选择器械
                        VStack(alignment: .leading, spacing: 10) {
                            Text("选器械").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.sub)
                            HStack(spacing: 10) {
                                ForEach(cardioItems.indices, id: \.self) { index in
                                    let it = cardioItems[index]
                                    Button {
                                        selectedIndex = index
                                        if it.name.contains("椭圆") { incline = 6; speed = 8; minutes = 40 }
                                    } label: {
                                        VStack(spacing: 6) {
                                            ExerciseThumb(icon: it.icon, size: 58, radius: 16)
                                            Text(it.name)
                                                .font(.system(size: 11.5, weight: .medium))
                                                .foregroundStyle(selectedIndex == index ? Theme.green : Theme.sub)
                                        }
                                        .padding(8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .fill(selectedIndex == index ? Theme.green.opacity(0.12) : Color.white.opacity(0.04))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .stroke(selectedIndex == index ? Theme.green.opacity(0.6) : Color.clear, lineWidth: 1.2)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                                Spacer()
                            }
                        }
                        .padding(16)
                        .glassCard()

                        // 参数
                        VStack(spacing: 18) {
                            sliderRow(title: "坡度", value: $incline, range: 0...20, step: 1,
                                      display: "\(Int(incline))%", color: Theme.orange)
                            sliderRow(title: "速度", value: $speed, range: 3...12, step: 0.5,
                                      display: "\(Fmt.oneDecimal(speed)) km/h", color: Theme.green)
                            sliderRow(title: "时长", value: $minutes, range: 5...120, step: 5,
                                      display: "\(Int(minutes)) 分钟", color: Theme.blue)
                            sliderRow(title: "平均心率", value: $heartAvg, range: 80...180, step: 1,
                                      display: "\(Int(heartAvg)) bpm", color: Theme.pink)
                        }
                        .padding(16)
                        .glassCard()

                        // 预估
                        HStack(spacing: 12) {
                            predictCard(title: "累计爬升", value: "\(preview.climbMeters) m", color: Theme.gold)
                            predictCard(title: "消耗热量", value: "\(preview.calories) 千卡", color: Theme.orange)
                        }

                        Button {
                            store.add(preview)
                            dismiss()
                        } label: {
                            Text("保存这次有氧")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color(hex: "06301E"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.hero))
                        }
                        .buttonStyle(.plain)
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("记有氧爬坡")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                        .foregroundStyle(Theme.sub)
                }
            }
        }
    }

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>,
                           step: Double, display: String, color: Color) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(title).font(.system(size: 13)).foregroundStyle(Theme.sub)
                Spacer()
                Text(display).font(.system(size: 14, weight: .semibold)).foregroundStyle(color)
            }
            Slider(value: value, in: range, step: step)
                .tint(color)
        }
    }

    private func predictCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 11.5)).foregroundStyle(Theme.subDim)
            Text(value).font(.system(size: 18, weight: .bold)).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .glassCard(radius: 20)
    }
}
