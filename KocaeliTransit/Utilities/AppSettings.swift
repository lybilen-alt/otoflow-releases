//
//  AppSettings.swift
//  KocaeliTransit
//
//  Kullanıcı tercihlerini (tema, yazı tipi boyutu, bildirimler, veri yenileme)
//  `UserDefaults` üzerinde kalıcı olarak saklayan gözlemlenebilir ayar deposu.
//

import Foundation
import SwiftUI
import Observation

/// Uygulama genelindeki kullanıcı tercihleri.
@MainActor
@Observable
final class AppSettings {

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.themePreference = ThemePreference(
            rawValue: defaults.string(forKey: Keys.theme) ?? ""
        ) ?? .system
        self.fontSizePreference = FontSizePreference(
            rawValue: defaults.string(forKey: Keys.fontSize) ?? ""
        ) ?? .medium
        self.notificationsEnabled = defaults.object(forKey: Keys.notifications) as? Bool ?? false
        self.autoRefreshEnabled = defaults.object(forKey: Keys.autoRefresh) as? Bool ?? true
    }

    /// Açık / koyu / sistem tema tercihi.
    var themePreference: ThemePreference {
        didSet { defaults.set(themePreference.rawValue, forKey: Keys.theme) }
    }

    /// Metin ölçeklendirme tercihi (Dynamic Type ile birlikte çalışır).
    var fontSizePreference: FontSizePreference {
        didSet { defaults.set(fontSizePreference.rawValue, forKey: Keys.fontSize) }
    }

    /// Bildirim tercihinin açık olup olmadığı.
    var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Keys.notifications) }
    }

    /// Uygulama açıldığında verilerin otomatik yenilenip yenilenmeyeceği.
    var autoRefreshEnabled: Bool {
        didSet { defaults.set(autoRefreshEnabled, forKey: Keys.autoRefresh) }
    }

    private enum Keys {
        static let theme = "settings.theme"
        static let fontSize = "settings.fontSize"
        static let notifications = "settings.notifications"
        static let autoRefresh = "settings.autoRefresh"
    }
}

/// Tema tercihi.
enum ThemePreference: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: "Sistem"
        case .light: "Açık"
        case .dark: "Koyu"
        }
    }

    /// SwiftUI `preferredColorScheme` için karşılık.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Yazı tipi boyutu tercihi. Dynamic Type'ı taban alır, üzerine küçük bir
/// ölçek ekler.
enum FontSizePreference: String, CaseIterable, Identifiable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .small: "Küçük"
        case .medium: "Orta"
        case .large: "Büyük"
        }
    }

    /// İçeriğe uygulanacak dinamik tip boyutu.
    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .small: .small
        case .medium: .large
        case .large: .xxLarge
        }
    }
}
