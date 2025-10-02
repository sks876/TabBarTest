//
//  SignupViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 23/08/25.
//

import UIKit
import FirebaseAuth
import FirebaseDatabase
import IQKeyboardManagerSwift

class SignupViewController: UIViewController {
    
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var nicknameTextField: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        IQKeyboardManager.shared.isEnabled = false
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        IQKeyboardManager.shared.isEnabled = true
    }
    
    @IBAction func backTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func signupTapped(_ sender: Any) {
        guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty,
              let nickname = nicknameTextField.text, !nickname.isEmpty else {
            showAlert(title: "Missing Info", message: "Please enter email, password, and nickname.")
            return
        }
        
        // Create user in Firebase Auth
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] authResult, error in
            if let error = error {
                print("❌ Signup failed: \(error.localizedDescription)")
                self?.showAlert(title: "Signup Failed", message: error.localizedDescription)
                return
            }
            
            guard let user = authResult?.user else { return }
            
            print("✅ Signup successful for user: \(user.email ?? "")")
            
            // Save user data in Realtime Database
            let ref = Database.database().reference()
            let userData: [String: Any] = [
                "email": email,
                "nickname": nickname
            ]
            
            ref.child("users").child(user.uid).setValue(userData) { error, _ in
                if let error = error {
                    print("❌ Failed to save user data: \(error.localizedDescription)")
                } else {
                    print("✅ User data saved successfully")
                }
            }
            
            // Save login state
            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            
            // Switch to Main.storyboard
            let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)
            guard let mainVC = mainStoryboard.instantiateInitialViewController() else { return }
            
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                sceneDelegate.window?.rootViewController = mainVC
                sceneDelegate.window?.makeKeyAndVisible()
            }
        }
    }

    
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    
    
}
