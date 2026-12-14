import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    var goToRecords: () -> Void

    @State private var showLibrary = false
    @State private var showAddCardio = false
    @State private var showAddStrength = false

    private var target: Int { max(store.settings.weeklyTargetDays, 1) }
    private var progress: Double { Double(store.weekCheckedDays) / Double(target) }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    heroCard
                    statRow
                    weekCard
                    contentCard
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }
            .background(Color.clear)
            .navigationDestination(isPresented: $showLibrary) {
                ExerciseLibraryView()
            }
            .sheet(isPresented: $showAddCardio) {
                AddCardioSheet()
            }
            .sheet(isPresented: $showAddStrength) {
                AddStrengthSheet()
            }
        }
    }

    // MARK: - 顶部

    private var header: some View {
        HStack(spacing: 10) {
            Text("铁馆健身")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.text)

            Spacer()

            HStack(spacing: 14) {
                Button {
                    showAddCardio = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .semibold))
                }
                Button {
                    showAddStrength = true
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .semibold))
                }
                Button {
                    showLibrary = true
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 15, weight: .semibold))
                }
            }
            .foregroundStyle(Theme.green)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(Capsule().fill(Color.white.opacity(0.05)))
            .overlay(Capsule().stroke(Theme.green.opacity(0.28), lineWidth: 1))
        }
        .padding(.top, 8)
    }

    // MARK: - 主卡

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "drop.fill").font(.system(size: 10, weight: .bold))
                    Text("减脂塑形").font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.95))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.white.opacity(0.18)))

                Spacer()

                HStack(spacing: 5) {
                    Image(systemName: "bolt.fill").font(.system(size: 10, weight: .bold))
                    Text("动能 \(min(100, store.weekCheckedDays * 25 + 25))")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.95))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.white.opacity(0.18)))
            }

            HStack(spacing: 16) {
                ZStack {
                    ProgressRing(progress: progress, lineWidth: 13,
                                 gradient: LinearGradient(colors: [.white, Color(hex: "EAFFD8")],
                                                          startPoint: .top, endPoint: .bottom))
                        .frame(width: 104, height: 104)
                    VStack(spacing: 0) {
                        Text("\(store.streak)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("/\(target) 天")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("本周能量环")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                    Text("已连续打卡 \(store.streak) 天")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(.white)
                    Text("连续投入是最强的复利，今天的状态很稳。")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.82))
                        .lineSpacing(2)
                }
                Spacer(minLength: 0)
            }

            Button {
                showLibrary = true
            } label: {
                HStack {
                    Image(systemName: "sparkles").font(.system(size: 11, weight: .semibold))
                    Text("\(store.entries.count) 项正向突破，点开查看")
                        .font(.system(size: 12, weight: .medium))
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.88))
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Theme.hero)
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(LinearGradient(colors: [.white.opacity(0.18), .clear],
                                         startPoint: .topLeading, endPoint: .center))
            }
        )
        .shadow(color: Theme.green.opacity(0.25), radius: 18, y: 8)
    }

    // MARK: - 两张小卡

    private var statRow: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    ZStack {
                        Circle().fill(Theme.orange.opacity(0.18)).frame(width: 34, height: 34)
                        Image(systemName: "flame.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.orange)
                    }
                    Spacer()
                    Text("连胜火焰")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Theme.gold.opacity(0.12)))
                        .overlay(Capsule().stroke(Theme.gold.opacity(0.35), lineWidth: 0.8))
                }
                Text("已连续打卡 \(store.streak) 天")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.sub)
                Text("\(max(store.longestStreak, store.streak)) 连胜")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.gold)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(radius: 22, fill: Color(hex: "2A2118").opacity(0.92))

            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    Circle().fill(Theme.blue.opacity(0.18)).frame(width: 34, height: 34)
                    Image(systemName: "arrow.down.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.blue)
                }
                Text("体脂率近 7 日")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.sub)
                Text(store.bodyFatDelta7Days.map { Fmt.delta($0, unit: "%") } ?? "--")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.blue)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(radius: 22, fill: Color(hex: "152530").opacity(0.92))
        }
    }

    // MARK: - 本周打卡

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("本周打卡")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Spacer()
                Button {
                    goToRecords()
                } label: {
                    HStack(spacing: 4) {
                        Text("本周到店 \(store.weekCheckedDays)/\(target) 天")
                            .font(.system(size: 12.5, weight: .medium))
                        Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold))
                    }
                    .foregroundStyle(Theme.green)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 0) {
                ForEach(store.currentWeekDays.indices, id: \.self) { index in
                    let day = store.currentWeekDays[index]
                    let done = store.hasEntry(on: day)
                    VStack(spacing: 8) {
                        Text(weekdayLabel(day))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(done ? Theme.green : Theme.subDim)
                        ZStack {
                            Circle()
                                .fill(done
                                      ? AnyShapeStyle(LinearGradient(colors: [Color(hex: "3BE38B"), Color(hex: "12C9AE")],
                                                                     startPoint: .top, endPoint: .bottom))
                                      : AnyShapeStyle(Color.white.opacity(0.05)))
                                .frame(width: 34, height: 34)
                            if done {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(Color(hex: "06301E"))
                            }
                        }
                        .shadow(color: done ? Theme.green.opacity(0.35) : .clear, radius: 6)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            HStack(spacing: 8) {
                if store.streak > 0 {
                    miniChip(icon: "flame.fill", text: "连胜 \(store.streak) 天", color: Theme.orange)
                }
                miniChip(icon: "crown.fill", text: "最长 \(store.longestStreak) 天", color: Theme.purple)
                if store.checkedToday {
                    miniChip(icon: "checkmark.circle.fill", text: "今天已练", color: Theme.blue)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(16)
        .glassCard()
    }

    private func miniChip(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 9, weight: .semibold))
            Text(text).font(.system(size: 11, weight: .medium))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(color.opacity(0.14)))
    }

    private func weekdayLabel(_ date: Date) -> String {
        let index = AppStore.calendar.component(.weekday, from: date)
        return ["日", "一", "二", "三", "四", "五", "六"][index - 1]
    }

    // MARK: - 训练内容记录

    private var contentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "dumbbell.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Text("训练内容记录")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Spacer()
                Button {
                    showLibrary = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "square.grid.2x2").font(.system(size: 11, weight: .semibold))
                        Text("器械图鉴").font(.system(size: 12.5, weight: .medium))
                    }
                    .foregroundStyle(Theme.blue)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 16) {
                inlineStat(title: "本周已记", value: "\(store.weekEntries.count)", unit: "项", color: Theme.green)
                inlineStat(title: "有氧", value: "\(store.weekCardioMinutes)", unit: "分", color: Theme.orange)
                inlineStat(title: "力量", value: "\(store.weekSets)", unit: "组", color: Theme.blue)
                Spacer(minLength: 0)
            }

            Divider().overlay(Theme.divider)

            HStack(spacing: 10) {
                quickButton(title: "记有氧", icon: "figure.walk", gradient: Theme.cardio) {
                    showAddCardio = true
                }
                quickButton(title: "记力量", icon: "dumbbell.fill", gradient: Theme.strength) {
                    showAddStrength = true
                }
            }
        }
        .padding(16)
        .glassCard()
    }

    private func inlineStat(title: String, value: String, unit: String, color: Color) -> some View {
        HStack(spacing: 3) {
            Text(title).font(.system(size: 12)).foregroundStyle(Theme.subDim)
            Text(value).font(.system(size: 15, weight: .bold)).foregroundStyle(color)
            Text(unit).font(.system(size: 11)).foregroundStyle(Theme.subDim)
        }
    }

    private func quickButton(title: String, icon: String, gradient: LinearGradient,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 12, weight: .semibold))
                Text(title).font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(gradient))
        }
        .buttonStyle(.plain)
    }
}
