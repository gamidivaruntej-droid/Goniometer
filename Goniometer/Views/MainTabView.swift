import SwiftUI
import Charts

struct MainTabView: View {
    @State private var tab = 0
    var body: some View {
        TabView(selection: $tab) {
            HomeView(tab: $tab).tabItem { Label("Home", systemImage: "house.fill") }.tag(0)
            HistoryView().tabItem { Label("History", systemImage: "chart.bar.fill") }.tag(1)
            SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }.tag(2)
        }
    }
}

struct HomeView: View {
    @Binding var tab: Int
    @EnvironmentObject var app: AppViewModel
    @StateObject private var vm = MeasureViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack {
                    Button { tab = 2 } label: { Image(systemName: "person.crop.circle").font(.largeTitle) }
                    VStack(alignment: .leading) {
                        Text("Hello, \(app.account?.name ?? "")!").font(.title3)
                        Text("Let’s measure your range of motion today.").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button { app.objectWillChange.send(); app.darkMode.toggle() } label: { Image(systemName: "moon") }
                }
                Label("Place your iPhone flat against your lower back and stand upright.", systemImage: "info.circle")
                    .padding().frame(maxWidth: .infinity).background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
                GaugeView(angle: Double(vm.wholeDegrees)).padding(.top, -6)
                Text(vm.message).font(.caption).foregroundStyle(.secondary)
                Button { vm.start() } label: { Label("Start", systemImage: "play.fill") }
                    .buttonStyle(PillStyle()).disabled(vm.phase != .calibrated)
                HStack {
                    Button { vm.calibrate() } label: { Label("Calibrate", systemImage: "scope").frame(maxWidth: .infinity) }
                        .disabled(vm.phase == .measuring)
                    Button { if let s = vm.stop() { app.add(s) } } label: { Label("Stop", systemImage: "stop.fill").frame(maxWidth: .infinity) }
                        .disabled(vm.phase != .measuring)
                }.buttonStyle(.bordered).controlSize(.large)
                if let r = vm.result {
                    HStack {
                        ForEach([("Minimum", r.minAngle), ("Max flexion", r.maxAngle), ("Range", r.range)], id: \.0) { item in
                            VStack { Text("\(item.1)°").font(.title); Text(item.0).font(.caption) }
                                .frame(maxWidth: .infinity)
                        }
                    }.padding().background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
                }
                Button { tab = 1 } label: {
                    Text(app.sessions.last.map { "Last Session · Max \($0.maxAngle)° · Range \($0.range)°" } ?? "No sessions yet")
                        .frame(maxWidth: .infinity).padding().background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
                }
            }.padding()
        }
        .page()
        .onChange(of: scenePhase) { p in
            if p == .background { vm.suspend() } else if p == .active && tab == 0 { vm.appear() }
        }
        .onAppear { vm.appear() }
        .onDisappear { vm.disappear() }
    }
}

struct HistoryView: View {
    @EnvironmentObject var app: AppViewModel
    @State private var showAll = false

    var body: some View {
        let all = app.sessions
        let average = all.isEmpty ? 0 : all.map(\.range).reduce(0, +) / all.count
        List {
            Section(all.isEmpty ? "Progress" : "Avg Range \(average)°") {
                if all.isEmpty { Text("No measurements yet.") } else {
                Chart(Array(all.suffix(7).enumerated()), id: \.element.id) { i, s in
                    LineMark(x: .value("Session", i + 1), y: .value("Range", s.range))
                    PointMark(x: .value("Session", i + 1), y: .value("Range", s.range))
                }.frame(height: 160)
                }
            }
            Section("Sessions (swipe to delete)") {
                let shown = Array(all.reversed().prefix(showAll ? all.count : 2))
                ForEach(shown) { s in
                    VStack(alignment: .leading) {
                        Text(s.date, format: .dateTime.month().day().year().hour().minute())
                        Text("Min: \(s.minAngle)° • Max: \(s.maxAngle)° • Range: \(s.range)°").foregroundStyle(.secondary)
                    }
                }
                .onDelete { $0.map { shown[$0].id }.forEach(app.delete) }
                Button(showAll ? "Show less" : "See all →") { showAll.toggle() }
            }
            Text("✦\nSmall Steps.\nBetter Posture.").multilineTextAlignment(.center).frame(maxWidth: .infinity)
        }
        .page()
    }
}

struct SettingsView: View {
    @EnvironmentObject var app: AppViewModel
    @State private var name = ""
    @State private var confirm = false

    var body: some View {
        Form {
            TextField("Your name", text: $name)
            Button("Save name") { app.rename(name) }
            Toggle("Dark mode", isOn: Binding(get: { app.darkMode }, set: { app.objectWillChange.send(); app.darkMode = $0 }))
            Button("Delete all sessions", role: .destructive) { confirm = true }
            Button("Sign out") { app.signOut() }
        }
        .page()
        .onAppear { name = app.account?.name ?? "" }
        .confirmationDialog("Delete all sessions?", isPresented: $confirm) {
            Button("Delete", role: .destructive) { app.clear() }
        }
    }
}
