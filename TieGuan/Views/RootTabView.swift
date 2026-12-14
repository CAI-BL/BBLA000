import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case home, records, body, settings
    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home:     return "到店记录"
        case .records:  return "训练记录"
        case .body:     return "身体变化"
        case .settings: return "设置"
        }
    }

    var icon: String {
        switch self {
        case .home:     return "flame.fill"
        case .records:  return "dumbbell.fill"
        case .body:     return "chart.xyaxis.line"
        case .settings: return "gearshape.fill"
        }
    }
}

struct RootTabView: View {
    @State private var tab: AppTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            AppBackground()

            Group {
                switch tab {
                case .home:     HomeView(goToRecords: { tab = .records })
                case .records:  RecordsView()
                case .body:     BodyView()
                case .settings: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            TabBarView(current: $tab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct TabBarView: View {
    @Binding var current: AppTab

    var body: some View {
        HStack(spacing: 2) {
            ForEach(AppTab.allCases) { item in
                Button {
                    withAnimation(.easeInOut(duration: 0.16)) { current = item }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 19, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundStyle(current == item ? Theme.green : Color(hex: "7E9187"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(current == item ? Color.white.opacity(0.07) : Color.clear)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Color(hex: "131C18").opacity(0.97))
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
        )
        .padding(.horizontal, 12)
        .padding(.bottom, 2)
    }
}
