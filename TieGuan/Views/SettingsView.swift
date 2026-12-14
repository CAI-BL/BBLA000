import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var authStatus: UNAuthorizationStatus = .notDetermined
    @State private var toast: String?

    private let weekdayNames = ["日", "一", "二", "三", "四", "五", "六"]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    reminderCard
                    goalCard
                    dataCard
                    aboutCard
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }
            .onAppear {
                ReminderManager.shared.authorizationStatus { status in
                    authStatus = status
                }
            }
            .overlay(alignment: .top) {
                if let toast {
                    Text(toast)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Color.black.opacity(0.75)))
                        .padding(.top, 8)
                        .transition(.opacity)
                }
            }
        }
    }

    private var header: some View {
        HStack {
            Text("设置")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Theme.text)
            Spacer()
            Text("v1.0.0")
                .font(.system(size: 11))
                .foregroundStyle(Theme.subDim)
        }
        .padding(.top, 8)
    }

    // MARK: - 提醒

    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.green)
                Text("训练提醒")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Spacer()
                Toggle("", isOn: reminderEnabled)
                    .labelsHidden()
                    .tint(Theme.green)
            }

            if store.settings.reminderEnabled {
                Divider().overlay(Theme.divider)

                HStack {
                    Text("提醒时间")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.sub)
                    Spacer()
                    DatePicker("", selection: reminderTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("提醒日")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.sub)
                    HStack(spacing: 8) {
                        ForEach(1...7, id: \.self) { wd in
                            let on = store.settings.weekdays.contains(wd)
                            Button {
                                var set = store.settings.weekdays
                                if on { set.remove(wd) } else { set.insert(wd) }
                                store.settings.weekdays = set
                                ReminderManager.shared.reschedule(store.settings)
                                store.save()
                            } label: {
                                Text(weekdayNames[wd - 1])
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(on ? Color(hex: "06301E") : Theme.sub)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 32)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(on ? AnyShapeStyle(Theme.hero) : AnyShapeStyle(Color.white.opacity(0.06)))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text("到点会推送「该去铁馆了」，前台锁屏都能收到。")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.subDim)
                }

                if authStatus != .authorized {
                    Button {
                        ReminderManager.shared.requestAuthorization { _ in
                            ReminderManager.shared.authorizationStatus { s in
                                authStatus = s
                                showToast(s == .authorized ? "通知权限已开启" : "请到系统设置里允许通知")
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.circle.fill").font(.system(size: 11))
                            Text("通知未授权，点此申请").font(.system(size: 12.5, weight: .medium))
                        }
                        .foregroundStyle(Theme.gold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Theme.gold.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - 目标

    private var goalCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "target")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.blue)
                Text("本周目标")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Spacer()
            }

            HStack {
                Text("每周到店天数").font(.system(size: 13)).foregroundStyle(Theme.sub)
                Spacer()
                Stepper(value: weeklyDays, in: 1...7) {
                    Text("\(store.settings.weeklyTargetDays) 天")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.green)
                }
                .labelsHidden()
                Text("\(store.settings.weeklyTargetDays) 天")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.green)
                    .frame(width: 44, alignment: .trailing)
            }

            Divider().overlay(Theme.divider)

            HStack {
                Text("每周有氧目标").font(.system(size: 13)).foregroundStyle(Theme.sub)
                Spacer()
                Stepper(value: weeklyMinutes, in: 30...600, step: 15) {
                    Text("")
                }
                .labelsHidden()
                Text("\(store.settings.weeklyTargetMinutes) 分")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.orange)
                    .frame(width: 60, alignment: .trailing)
            }

            ProgressView(value: Double(min(store.weekCardioMinutes, store.settings.weeklyTargetMinutes)),
                         total: Double(max(store.settings.weeklyTargetMinutes, 1)))
                .tint(Theme.orange)
            Text("本周已完成 \(store.weekCardioMinutes) 分 / \(store.settings.weeklyTargetMinutes) 分")
                .font(.system(size: 11))
                .foregroundStyle(Theme.subDim)
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - 数据

    private var dataCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "externaldrive.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.purple)
                Text("数据")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Spacer()
                Text("\(store.entries.count) 条记录")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.subDim)
            }

            Button {
                store.resetDemo()
                showToast("已恢复示例数据")
            } label: {
                rowLabel(icon: "arrow.counterclockwise", title: "恢复示例数据", color: Theme.green)
            }
            .buttonStyle(.plain)

            Divider().overlay(Theme.divider)

            Button {
                store.clearAll()
                showToast("已清空，从头开始练")
            } label: {
                rowLabel(icon: "trash", title: "清空所有记录", color: Theme.coral)
            }
            .buttonStyle(.plain)

            Text("所有数据只保存在这台手机的本地文件里，不上传任何服务器。")
                .font(.system(size: 11))
                .foregroundStyle(Theme.subDim)
        }
        .padding(16)
        .glassCard()
    }

    private func rowLabel(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(color)
            Text(title).font(.system(size: 13.5)).foregroundStyle(Theme.text.opacity(0.9))
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(Theme.subDim)
        }
        .padding(.vertical, 4)
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("关于")
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundStyle(Theme.text)
            Text("铁馆健身 · 自用训练记录器")
                .font(.system(size: 13))
                .foregroundStyle(Theme.sub)
            Text("动作示意图为器械动作线稿，用来快速认出是哪台器械、练的是哪块肌肉。训练重量循序渐进，动作标准优先于重量。")
                .font(.system(size: 11.5))
                .foregroundStyle(Theme.subDim)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassCard()
    }

    // MARK: - 绑定

    private var reminderEnabled: Binding<Bool> {
        Binding(
            get: { store.settings.reminderEnabled },
            set: { newValue in
                store.settings.reminderEnabled = newValue
                if newValue {
                    ReminderManager.shared.requestAuthorization { ok in
                        if ok {
                            ReminderManager.shared.reschedule(store.settings)
                        } else {
                            showToast("通知权限被拒绝，请到系统设置开启")
                        }
                    }
                } else {
                    ReminderManager.shared.cancelAll()
                }
                ReminderManager.shared.reschedule(store.settings)
                store.save()
            }
        )
    }

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                var comps = DateComponents()
                comps.hour = store.settings.hour
                comps.minute = store.settings.minute
                return AppStore.calendar.date(from: comps) ?? Date()
            },
            set: { newValue in
                let comps = AppStore.calendar.dateComponents([.hour, .minute], from: newValue)
                store.settings.hour = comps.hour ?? 19
                store.settings.minute = comps.minute ?? 30
                ReminderManager.shared.reschedule(store.settings)
                store.save()
            }
        )
    }

    private var weeklyDays: Binding<Int> {
        Binding(
            get: { store.settings.weeklyTargetDays },
            set: { store.settings.weeklyTargetDays = $0; store.save() }
        )
    }

    private var weeklyMinutes: Binding<Int> {
        Binding(
            get: { store.settings.weeklyTargetMinutes },
            set: { store.settings.weeklyTargetMinutes = $0; store.save() }
        )
    }

    private func showToast(_ text: String) {
        withAnimation { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation { toast = nil }
        }
    }
}
