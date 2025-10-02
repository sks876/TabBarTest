//
//  LanguageManager.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 28/08/25.
//

import Foundation

final class LanguageManager {
    static let shared = LanguageManager()
    private init() {}
    
    var currentLanguage: String {
        get {
            UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "selectedLanguage")
            Bundle.setLanguage(newValue)   // switch bundle language
        }
    }
}

import Foundation

private var bundleKey: UInt8 = 0

extension Bundle {
    static func setLanguage(_ language: String) {
        defer {
            object_setClass(Bundle.main, PrivateBundle.self)
        }
        
        objc_setAssociatedObject(Bundle.main, &bundleKey, Bundle(path: Bundle.main.path(forResource: language, ofType: "lproj") ?? ""), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}

private class PrivateBundle: Bundle {
    override func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        if let bundle = objc_getAssociatedObject(self, &bundleKey) as? Bundle {
            return bundle.localizedString(forKey: key, value: value, table: tableName)
        } else {
            return super.localizedString(forKey: key, value: value, table: tableName)
        }
    }
}
