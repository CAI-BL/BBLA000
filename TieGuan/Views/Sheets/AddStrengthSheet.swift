import SwiftUI

struct AddStrengthSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private var items: [ExerciseItem] { ExerciseLibrary.strengthItems() }

    @State private var selected: ExerciseItem?
    @State private var weight: Double = 30
    @State private var sets: Int = 4
    @State private var reps: Int = 12
    @State private var heartAvg: Double = 144

    private var entry: WorkoutEntry {
        let it = selected ?? items.first!
        return WorkoutEntry(date: Date(), isCardio: false, name: it.name,
                            muscle: it.muscle, icon: it.icon,
                            weight: weight, sets: sets, reps: reps, topWeight: weight,
                            heartAvg: Int(heartAvg), heartMax: Int(heartAvg + 33))
    }

    private let columns = [GridItem(.adaptive(minimum: 92), spacing: 10)]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("看图选器械")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.sub)

                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(items) { it in
                                Button {
                                    selected = it
                                    weight = it.defaultWeight
                                    reps = it.defaultReps
                                    sets = it.defaultSets
                                } label: {
                                    VStack(spacing: 6) {
                                        ExerciseThumb(icon: it.icon, size: 58, radius: 16)
                                        Text(it.name)
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(selected?.id == it.id ? Theme.green : Theme.sub)
                                            .lineLimit(1)
                                        Text(it.muscle.title)
                                            .font(.system(size: 9.5))
                                            .foregroundStyle(it.muscle.color.opacity(0.9))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .fill(selected?.id == it.id ? Theme.green.opacity(0.12) : Color.white.opacity(0.04))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(selected?.id == it.id ? Theme.green.opacity(0.6) : Color.clear, lineWidth: 1.2)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if let it = selected, !it.tip.isEmpty {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "lightbulb.fill")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.gold)
                                Text(it.tip)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.sub)
                                    .lineSpacing(2)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .glassCard(radius: 16, fill: Theme.gold.opacity(0.07))
                        }

                        // 重量 / 组数 / 次数
                        VStack(spacing: 16) {
                            VStack(spacing: 8) {
                                HStack {
                                    Text("重量").font(.system(size: 13)).foregroundStyle(Theme.sub)
                                    Spacer()
                                    Text("\(Fmt.oneDecimal(weight)) kg")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(Theme.green)
                                }
                                Slider(value: $weight, in: 2...200, step: 2).tint(Theme.green)
                            }

                            HStack(spacing: 12) {
                                stepper(title: "组数", value: "\(sets)", unit: "组") {
                                    sets = max(1, sets - 1)
                                } plus: {
                                    sets = min(20, sets + 1)
                                }
                                stepper(title: "每组次数", value: "\(reps)", unit: "次") {
                                    reps = max(1, reps - 1)
                                } plus: {
                                    reps = min(50, reps + 1)
                                }
                            }

                            VStack(spacing: 6) {
                                HStack {
                                    Text("平均心率").font(.system(size: 13)).foregroundStyle(Theme.sub)
                                    Spacer()
                                    Text("\(Int(heartAvg)) bpm")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(Theme.pink)
                                }
                                Slider(value: $heartAvg, in: 80...185, step: 1).tint(Theme.pink)
                            }
                        }
                        .padding(16)
                        .glassCard()

                        HStack(spacing: 12) {
                            predictCard(title: "总容量", value: Fmt.volume(entry.volume), color: Theme.green)
                            predictCard(title: "估算 1RM", value: "\(Int(entry.estOneRM.rounded())) kg", color: Theme.blue)
                            predictCard(title: "总次数", value: "\(entry.totalReps) 次", color: Theme.purple)
                        }

                        Button {
                            store.add(entry)
                            dismiss()
                        } label: {
                            Text(selected == nil ? "请先选一个动作" : "保存这组 \(entry.name)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color(hex: "06301E"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.strength))
                        }
                        .buttonStyle(.plain)
                        .disabled(selected == nil)
                        .opacity(selected == nil ? 0.5 : 1)
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("记力量器械")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                        .foregroundStyle(Theme.sub)
                }
            }
        }
    }

    private func predictCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 11)).foregroundStyle(Theme.subDim)
            Text(value).font(.system(size: 15, weight: .bold)).foregroundStyle(color)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .glassCard(radius: 18)
    }

    private func stepper(title: String, value: String, unit: String,
                         minus: @escaping () -> Void, plus: @escaping () -> Void) -> some View {
        VStack(spacing: 8) {
            Text(title).font(.system(size: 12)).foregroundStyle(Theme.sub)
            HStack(spacing: 10) {
                Button(action: minus) {
                    Image(systemName: "minus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.green)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color.white.opacity(0.07)))
                }
                .buttonStyle(.plain)
                VStack(spacing: 0) {
                    Text(value).font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.text)
                    Text(unit).font(.system(size: 9)).foregroundStyle(Theme.subDim)
                }
                .frame(minWidth: 34)
                Button(action: plus) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.green)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color.white.opacity(0.07)))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.white.opacity(0.03)))
    }
}
