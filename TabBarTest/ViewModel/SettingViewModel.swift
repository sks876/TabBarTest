//
//  SettingViewModel.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 31/08/25.
//
import Foundation

enum Section: Int, CaseIterable {
    case preferences
    case privacy
    case general
    case about
    case account
    
    var title: String {
        switch self {
        case .preferences: return "Preferences"
        case .privacy: return "Privacy"
        case .general: return "General"
        case .about: return "About"
        case .account: return "Account"
        }
    }
}

extension String {
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
}

extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}
