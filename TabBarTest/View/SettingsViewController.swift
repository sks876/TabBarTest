//
//  SettingsViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 22/08/25.
//

import UIKit
import FirebaseAuth

class SettingsViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    struct SettingItem {
        let title: String
        let storyboardID: String
    }

    let aboutItems: [SettingItem] = [
        SettingItem(title: "Help", storyboardID: "HelpViewController"),
        SettingItem(title: "FAQs", storyboardID: "FAQsViewController"),
        SettingItem(title: "Terms & Conditions", storyboardID: "TermsViewController")
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        view.backgroundColor = .clear
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.separatorStyle = .none
        
        NotificationCenter.default.addObserver(self, selector: #selector(updateTexts), name: .languageChanged, object: nil)

    }
    
    @objc func updateTexts() {
        self.title = "settings_title".localized // if you use localization keys
        tableView.reloadData()
    }

    
    private func logout() {
        do {
            try Auth.auth().signOut()
            UserDefaults.standard.set(false, forKey: "isLoggedIn")
            
            let authStoryboard = UIStoryboard(name: "Auth", bundle: nil)
            let loginVC = authStoryboard.instantiateInitialViewController()
            
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                sceneDelegate.window?.rootViewController = loginVC
                sceneDelegate.window?.makeKeyAndVisible()
            }
        } catch {
            print("❌ Logout failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - TableView Delegate & DataSource
extension SettingsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return Section.allCases.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let sec = Section(rawValue: section) else { return 0 }
        switch sec {
        case .preferences: return 2   // Notifications, Theme
        case .privacy: return 3       // Blocked, Last seen, Profile pic
        case .general: return 2       // Language, Clear chat
        case .about: return 3         // Help, FAQs, Terms
        case .account: return 1       // Logout
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return Section(rawValue: section)?.title
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.selectionStyle = .none
        cell.accessoryType = .disclosureIndicator
        cell.backgroundColor = .clear
        
        if let sec = Section(rawValue: indexPath.section) {
            switch sec {
            case .preferences:
                if indexPath.row == 0 {
                    cell.textLabel?.text = "Notifications"
                    let switchView = UISwitch()
                    switchView.isOn = UserDefaults.standard.bool(forKey: "notificationsEnabled")
                    switchView.tag = 0
                    switchView.addTarget(self, action: #selector(toggleSwitch(_:)), for: .valueChanged)
                    cell.accessoryView = switchView
                } else {
                    cell.textLabel?.text = "Dark Mode"
                    let switchView = UISwitch()
                    switchView.isOn = UserDefaults.standard.bool(forKey: "darkModeEnabled")
                    switchView.tag = 1
                    switchView.addTarget(self, action: #selector(toggleSwitch(_:)), for: .valueChanged)
                    cell.accessoryView = switchView
                }
                
            case .privacy:
                if indexPath.row == 0 { cell.textLabel?.text = "Blocked Users" }
                if indexPath.row == 1 { cell.textLabel?.text = "Last Seen Visible" }
                if indexPath.row == 2 { cell.textLabel?.text = "Profile Picture Visible" }
                
            case .general:
                if indexPath.row == 0 {
                    // Stack container
                    let stackView = UIStackView()
                    stackView.axis = .horizontal
                    stackView.alignment = .center
                    stackView.distribution = .equalSpacing
                    stackView.spacing = 8
                    
                    // Title
                    let titleLabel = UILabel()
                    titleLabel.text = "Language"
                    
                    // Button
                    let languageButton = UIButton(type: .system)
                    let current = LanguageManager.shared.currentLanguage
                    let display = self.displayName(for: current)
                    languageButton.setTitle(display, for: .normal)
                    languageButton.showsMenuAsPrimaryAction = true
                    
                    let languages = ["English", "Chinese", "Chinese (simplified)", "French", "Italian"]
                    
                    languageButton.menu = UIMenu(children: languages.map { lang in
                        UIAction(title: lang, handler: { [weak self, weak tableView] _ in
                            let langCode: String
                            switch lang {
                            case "English": langCode = "en"
                            case "Chinese": langCode = "zh-Hant"
                            case "Chinese (simplified)": langCode = "zh-Hans"
                            case "French": langCode = "fr"
                            case "Italian": langCode = "it"
                            default: langCode = "en"
                            }

                            // save language
                            LanguageManager.shared.currentLanguage = langCode
                            UserDefaults.standard.set(lang, forKey: "appLanguage")
                            
                            // Notify others
                            NotificationCenter.default.post(name: .languageChanged, object: nil)

                            
                        })

                    })

                    
                    stackView.addArrangedSubview(titleLabel)
                    stackView.addArrangedSubview(languageButton)
                    
                    // Clean & add
                    cell.contentView.subviews.forEach { $0.removeFromSuperview() }
                    stackView.translatesAutoresizingMaskIntoConstraints = false
                    cell.contentView.addSubview(stackView)
                    
                    NSLayoutConstraint.activate([
                        stackView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                        stackView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                        stackView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
                        stackView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8)
                    ])
                    
                } else if indexPath.row == 1 {
                    cell.textLabel?.text = "Clear Chat History"
                }
                
            case .about:
                if indexPath.row == 0 { cell.textLabel?.text = "Help" }
                if indexPath.row == 1 { cell.textLabel?.text = "FAQs" }
                if indexPath.row == 2 { cell.textLabel?.text = "Terms & Conditions" }
                
            case .account:
                cell.textLabel?.text = "Logout"
                cell.textLabel?.textColor = .systemRed
                cell.accessoryType = .none
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let sec = Section(rawValue: indexPath.section) else { return }
        
        switch sec {
        case .preferences:
            break // handled by switches
        case .privacy:
            if indexPath.row == 0 { print("Open Blocked Users VC") }
            if indexPath.row == 1 { print("Toggle Last Seen") }
            if indexPath.row == 2 { print("Toggle Profile Picture") }
            
        case .general:
            if indexPath.row == 0 {
                print("Open Language VC")
            }
            if indexPath.row == 1 { print("Clear Chat History") }
            
        case .about:
            let item = aboutItems[indexPath.row]
            print("Open \(item.title)")
            
            if let vc = storyboard?.instantiateViewController(withIdentifier: "AboutViewController") as? AboutViewController {
                
                vc.headerTitle = item.title
                
                switch item.title {
                case "Help":
                    vc.contentText =
                    """
                    📌 Help Guide
                    
                    1. To start chatting, go to the Home tab and select a contact.
                    2. To update your profile, open the Profile tab and edit your details.
                    3. You can enable/disable notifications in Settings > Notifications.
                    4. For any technical support, email us at support@example.com.
                    
                    We're here to make your experience smooth!
                    """
                    
                case "FAQs":
                    vc.contentText =
                    """
                    ❓ Frequently Asked Questions
                    
                    Q1: How do I reset my password?
                    👉 Go to Login screen > Forgot Password and follow instructions.
                    
                    Q2: Can I use the app on multiple devices?
                    👉 Yes, just log in with the same account.
                    
                    Q3: How do I delete my account?
                    👉 Contact support from Settings > Help.
                    
                    Q4: Is my data safe?
                    👉 Yes, we use end-to-end encryption for chats.
                    """
                    
                case "Terms & Conditions":
                    vc.contentText =
                    """
                    📜 Terms & Conditions
                    
                    1. By using this app, you agree to follow all community rules.
                    2. You must not use the app for illegal or harmful activities.
                    3. We reserve the right to suspend accounts for policy violations.
                    4. Your personal data will be handled according to our Privacy Policy.
                    5. The app team is not responsible for user-generated content.
                    
                    Please read carefully before continuing to use the app.
                    """
                    
                default:
                    vc.contentText = "Coming soon..."
                }
                
                navigationController?.pushViewController(vc, animated: true)
            }

            
        case .account:
            logout()
        }
    }
    
    // MARK: - Switch Actions
    @objc func toggleSwitch(_ sender: UISwitch) {
        if sender.tag == 0 {
            let isEnabled = sender.isOn
            UserDefaults.standard.set(isEnabled, forKey: "notificationsEnabled")
            print("🔔 Notifications: \(isEnabled)")
            
        } else if sender.tag == 1 {
            let isDark = sender.isOn
            UserDefaults.standard.set(isDark, forKey: "darkModeEnabled")
            applyTheme(isDark: isDark)
            print("🌙 Dark Mode: \(isDark)")
        }
    }
    
    func applyTheme(isDark: Bool) {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.overrideUserInterfaceStyle = isDark ? .dark : .light
        }
    }
    
    
    private var languageMenu: UIMenu {
        let languages = ["English", "Chinese", "Chinese (simplified)", "French", "Italian"]
        
        let actions = languages.map { lang in
            UIAction(title: lang, state: lang == selectedLanguage ? .on : .off) { [weak self] _ in
                self?.selectedLanguage = lang
                UserDefaults.standard.set(lang, forKey: "appLanguage")
                print("🌍 Language set to \(lang)")
            }
        }
        return UIMenu(title: "Select Language", options: .singleSelection, children: actions)
    }

    private var selectedLanguage: String {
        get { UserDefaults.standard.string(forKey: "appLanguage") ?? "English" }
        set { UserDefaults.standard.set(newValue, forKey: "appLanguage") }
    }

    private func displayName(for code: String) -> String {
        switch code {
        case "en": return "English"
        case "zh-Hant": return "Chinese"
        case "zh-Hans": return "Chinese (simplified)"
        case "fr": return "French"
        case "it": return "Italian"
        default: return "English"
        }
    }
}


