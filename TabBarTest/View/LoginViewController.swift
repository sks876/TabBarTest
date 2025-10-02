//
//  LoginViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 23/08/25.
//

import UIKit
import FirebaseAuth
import IQKeyboardManagerSwift

class LoginViewController: UIViewController {
    
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    private let loader = CircularView(frame: CGRect(x: 0, y: 0, width: 60, height: 60))

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Add loader to screen
        view.addSubview(loader)
        loader.center = view.center
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        IQKeyboardManager.shared.isEnabled = false
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        IQKeyboardManager.shared.isEnabled = true
    }
    
    // MARK: - Actions
    @IBAction func loginButton(_ sender: Any) {
        guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            print("⚠️ Email or Password missing")
            return
        }
        
        // 🔄 Show loader
        loader.startAnimation()
        view.isUserInteractionEnabled = false
        
        // Firebase login
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
            guard let self = self else { return }
            
            // 🔄 Always stop loader
            self.loader.stopAnimation()
            self.view.isUserInteractionEnabled = true
            
            if let error = error {
                print("❌ Login failed: \(error.localizedDescription)")
                return
            }
            
            print("✅ Login successful")
            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            
            // Switch to Main.storyboard
            let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)
            guard let mainVC = mainStoryboard.instantiateInitialViewController() else { return }
            
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                sceneDelegate.window?.rootViewController = mainVC
                sceneDelegate.window?.makeKeyAndVisible()
            } else if let appDelegate = UIApplication.shared.delegate as? AppDelegate,
                      let window = appDelegate.window {
                window.rootViewController = mainVC
                window.makeKeyAndVisible()
            }
        }
    }
    
    @IBAction func signupButton(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "SignupVC") as! SignupViewController
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
