import SwiftUI
import AppKit
import IOKit.hid

@main
struct M170ControlCenterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 720, minHeight: 540)
        }
        .windowStyle(HiddenTitleBarWindowStyle())
    }
}

struct ContentView: View {
    @State private var trackingSpeed = SettingsStore.readFloat("com.apple.mouse.scaling", fallback: 3.0)
    @State private var scrollSpeed = SettingsStore.readFloat("com.apple.scrollwheel.scaling", fallback: 1.0)
    @State private var reverseScroll = SettingsStore.readBool("com.apple.swipescrolldirection", fallback: true)
    @State private var launchAtLogin = LoginItemManager.isEnabled()
    @State private var mouseConnected = HIDMouseDetector.isMouseConnected()
    @State private var status = "Готово"
    @State private var profileName = "Стандартный"
    @State private var profiles = ProfileStore.load()

    private let accent = Color(red: 0.18, green: 0.55, blue: 0.92)

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            VStack(alignment: .leading, spacing: 22) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        deviceCard
                        settingCard
                        profileCard
                    }
                    .padding(.bottom, 20)
                }
                HStack {
                    Text(status).font(.system(size: 12)).foregroundColor(.secondary)
                    Spacer()
                    Button("Обновить состояние") { refresh() }
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(NSColor.windowBackgroundColor))
        }
        .preferredColorScheme(.dark)
        .onAppear { refresh() }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 10) {
                Image(systemName: "computermouse.fill")
                    .font(.system(size: 25))
                    .foregroundColor(accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("M170").font(.system(size: 17, weight: .bold))
                    Text("CONTROL CENTER").font(.system(size: 9, weight: .semibold)).foregroundColor(.secondary)
                }
            }
            Divider()
            Label("Обзор", systemImage: "square.grid.2x2.fill")
                .foregroundColor(.white)
                .padding(.vertical, 8)
            Spacer()
            Text("Версия 1.0.0").font(.caption2).foregroundColor(.secondary)
        }
        .padding(22)
        .frame(width: 190)
        .background(Color(red: 0.075, green: 0.085, blue: 0.105))
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Настройки мыши").font(.system(size: 27, weight: .bold))
                Text("Управление системными параметрами macOS").foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "gearshape.fill")
                .font(.system(size: 22))
                .foregroundColor(.secondary)
        }
    }

    private var deviceCard: some View {
        HStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06))
                    .frame(width: 92, height: 92)
                Image(systemName: "computermouse.fill")
                    .font(.system(size: 43))
                    .foregroundColor(accent)
            }
            VStack(alignment: .leading, spacing: 7) {
                Text("Logitech M170").font(.system(size: 19, weight: .semibold))
                HStack(spacing: 7) {
                    Circle().fill(mouseConnected ? Color.green : Color.orange).frame(width: 7, height: 7)
                    Text(mouseConnected ? "Мышь обнаружена" : "Мышь не обнаружена")
                        .font(.system(size: 12)).foregroundColor(.secondary)
                }
                Text("Определение выполняется по HID-устройствам.").font(.system(size: 11)).foregroundColor(.secondary)
            }
            Spacer()
            Button(action: refresh) {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.bordered)
        }
        .padding(18)
        .background(cardBackground)
    }

    private var settingCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Параметры указателя").font(.system(size: 17, weight: .semibold))
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text("Скорость курсора")
                    Spacer()
                    Text(String(format: "%.1f", trackingSpeed)).monospacedDigit().foregroundColor(.secondary)
                }
                Slider(value: $trackingSpeed, in: 0.0...10.0, step: 0.1, onEditingChanged: { editing in
                    if !editing { applyMouseSpeed() }
                })
                Text("Изменяет системную скорость движения указателя.").font(.caption).foregroundColor(.secondary)
            }
            Divider()
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text("Скорость прокрутки")
                    Spacer()
                    Text(String(format: "%.1f", scrollSpeed)).monospacedDigit().foregroundColor(.secondary)
                }
                Slider(value: $scrollSpeed, in: 0.1...5.0, step: 0.1, onEditingChanged: { editing in
                    if !editing { applyScrollSpeed() }
                })
                Text("Меняет системную скорость прокрутки колёсиком.").font(.caption).foregroundColor(.secondary)
            }
            Divider()
            Toggle("Естественная прокрутка", isOn: $reverseScroll)
                .onChange(of: reverseScroll) { _ in applyNaturalScroll() }
            HStack {
                Button("Применить настройки") { applyAll() }
                    .buttonStyle(.borderedProminent)
                    .tint(accent)
                Button("Сбросить") {
                    trackingSpeed = 3.0
                    scrollSpeed = 1.0
                    reverseScroll = true
                    applyAll()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .background(cardBackground)
    }

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Профили").font(.system(size: 17, weight: .semibold))
            HStack {
                Picker("Профиль", selection: $profileName) {
                    ForEach(profiles.keys.sorted(), id: \.self) { Text($0).tag($0) }
                }
                .frame(width: 220)
                Button("Загрузить") { loadProfile() }
                Button("Сохранить текущий") { saveProfile() }
            }
            Text("Профили сохраняются на этом Mac.").font(.caption).foregroundColor(.secondary)
        }
        .padding(20)
        .background(cardBackground)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(NSColor.controlBackgroundColor).opacity(0.65))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    private func applyMouseSpeed() {
        let ok = SettingsStore.writeFloat("com.apple.mouse.scaling", value: trackingSpeed)
        status = ok ? "Скорость курсора сохранена. Возможно, потребуется переподключить мышь." : "Не удалось изменить скорость курсора."
    }

    private func applyScrollSpeed() {
        let ok = SettingsStore.writeFloat("com.apple.scrollwheel.scaling", value: scrollSpeed)
        status = ok ? "Скорость прокрутки сохранена." : "Не удалось изменить скорость прокрутки."
    }

    private func applyNaturalScroll() {
        let ok = SettingsStore.writeBool("com.apple.swipescrolldirection", value: reverseScroll)
        status = ok ? "Настройка прокрутки сохранена." : "Не удалось изменить прокрутку."
    }

    private func applyAll() {
        let a = SettingsStore.writeFloat("com.apple.mouse.scaling", value: trackingSpeed)
        let b = SettingsStore.writeFloat("com.apple.scrollwheel.scaling", value: scrollSpeed)
        let c = SettingsStore.writeBool("com.apple.swipescrolldirection", value: reverseScroll)
        status = (a && b && c) ? "Все доступные настройки сохранены." : "Часть настроек не удалось сохранить."
    }

    private func refresh() {
        mouseConnected = HIDMouseDetector.isMouseConnected()
        trackingSpeed = SettingsStore.readFloat("com.apple.mouse.scaling", fallback: trackingSpeed)
        scrollSpeed = SettingsStore.readFloat("com.apple.scrollwheel.scaling", fallback: scrollSpeed)
        reverseScroll = SettingsStore.readBool("com.apple.swipescrolldirection", fallback: reverseScroll)
        status = "Состояние обновлено."
    }

    private func saveProfile() {
        profiles[profileName] = MouseProfile(mouseSpeed: trackingSpeed, scrollSpeed: scrollSpeed, naturalScroll: reverseScroll)
        ProfileStore.save(profiles)
        status = "Профиль «\(profileName)» сохранён."
    }

    private func loadProfile() {
        guard let p = profiles[profileName] else { status = "Профиль не найден."; return }
        trackingSpeed = p.mouseSpeed
        scrollSpeed = p.scrollSpeed
        reverseScroll = p.naturalScroll
        applyAll()
    }
}

enum SettingsStore {
    static func readFloat(_ key: String, fallback: Double) -> Double {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        task.arguments = ["read", "-g", key]
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = Pipe()
        do {
            try task.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            task.waitUntilExit()
            if task.terminationStatus == 0, let value = Double(String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "") {
                return value
            }
        } catch {}
        return fallback
    }

    static func readBool(_ key: String, fallback: Bool) -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        task.arguments = ["read", "-g", key]
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = Pipe()
        do {
            try task.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            task.waitUntilExit()
            if task.terminationStatus == 0 {
                let value = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
                return value == "1" || value == "true" || value == "yes"
            }
        } catch {}
        return fallback
    }

    static func writeFloat(_ key: String, value: Double) -> Bool {
        return runDefaults(["write", "-g", key, "-float", String(value)])
    }

    static func writeBool(_ key: String, value: Bool) -> Bool {
        return runDefaults(["write", "-g", key, "-bool", value ? "true" : "false"])
    }

    private static func runDefaults(_ args: [String]) -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        task.arguments = args
        task.standardOutput = Pipe()
        task.standardError = Pipe()
        do {
            try task.run()
            task.waitUntilExit()
            return task.terminationStatus == 0
        } catch { return false }
    }
}

struct MouseProfile: Codable {
    var mouseSpeed: Double
    var scrollSpeed: Double
    var naturalScroll: Bool
}

enum ProfileStore {
    static var url: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("M170ControlCenter", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("profiles.json")
    }

    static func load() -> [String: MouseProfile] {
        if let data = try? Data(contentsOf: url),
           let value = try? JSONDecoder().decode([String: MouseProfile].self, from: data) {
            return value
        }
        return ["Стандартный": MouseProfile(mouseSpeed: 3.0, scrollSpeed: 1.0, naturalScroll: true)]
    }

    static func save(_ profiles: [String: MouseProfile]) {
        guard let data = try? JSONEncoder().encode(profiles) else { return }
        try? data.write(to: url, options: .atomic)
    }
}

enum HIDMouseDetector {
    static func isMouseConnected() -> Bool {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let matching: [String: Any] = [
            kIOHIDDeviceUsagePageKey as String: kHIDPage_GenericDesktop,
            kIOHIDDeviceUsageKey as String: kHIDUsage_GD_Mouse
        ]
        IOHIDManagerSetDeviceMatching(manager, matching as CFDictionary)
        guard IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess else { return false }
        let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> ?? []
        IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        return !devices.isEmpty
    }
}

enum LoginItemManager {
    static func isEnabled() -> Bool { false }
}
