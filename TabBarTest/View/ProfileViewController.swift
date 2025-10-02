//
//  ProfileViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 22/08/25.
//
import UIKit

import UIKit
import FirebaseAuth
import FirebaseDatabase


class ProfileViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var nicknameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var editButton: UIButton!
    
    // MARK: - Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Profile"
        view.backgroundColor = .clear
        
        setupUI()
        fetchCurrentUserAndFriends()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.layer.cornerRadius = 50
        profileImageView.layer.masksToBounds = true
        profileImageView.image = UIImage(systemName: "person.circle.fill")
        
        nicknameLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        emailLabel.font = .systemFont(ofSize: 16, weight: .regular)
        addressLabel.font = .systemFont(ofSize: 16, weight: .regular)
        timeLabel.font = .systemFont(ofSize: 14, weight: .light)
        timeLabel.textColor = .secondaryLabel
        
        editButton.setTitle("Edit Profile", for: .normal)
        
    }
    
    // MARK: - Fetch User Data
//    private func fetchUserProfile() {
//        guard let uid = Auth.auth().currentUser?.uid else { return }
//        
//        Database.database().reference()
//            .child("users").child(uid)
//            .observeSingleEvent(of: .value) { snapshot in
//                if let dict = snapshot.value as? [String: Any] {
//                    let nickname = dict["nickname"] as? String ?? "No Name"
//                    let email = dict["email"] as? String ?? "No Email"
//                    let address = dict["address"] as? String ?? "No Address"
//                    let time = dict["time"] as? String ?? "Not Available"
//                    let profileURL = dict["profileImage"] as? String
//                    
//                    DispatchQueue.main.async {
//                        self.nicknameLabel.text = nickname
//                        self.emailLabel.text = email
//                        self.addressLabel.text = address
//                        self.timeLabel.text = "Joined: \(time)"
//                        
//                        if let urlStr = profileURL, let url = URL(string: urlStr) {
//                            // If you don’t have SDWebImage, use native
//                            URLSession.shared.dataTask(with: url) { data, _, _ in
//                                if let data = data {
//                                    DispatchQueue.main.async {
//                                        self.profileImageView.image = UIImage(data: data)
//                                    }
//                                }
//                            }.resume()
//                        }
//                    }
//                }
//            }
//
//    }
//    
    private func fetchCurrentUserAndFriends() {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        let ref = Database.database().reference()
        
        ref.child("users").child(currentUid)
            .observeSingleEvent(of: .value, with: { snapshot in
                if let dict = snapshot.value as? [String: Any],
                   let email = dict["email"] as? String,
                   let nickname = dict["nickname"] as? String {
                    
                    let baseUser = UserModel(uid: currentUid,
                                             email: email,
                                             nickname: nickname,
                                             isSelf: true)
                    let currentUser = HomeUserModel(user: baseUser)
                    
                    self.nicknameLabel.text = "Welcome, \(nickname) 👋"
                    self.emailLabel.text = "\(email)"
                }
            })

    }
    
    // MARK: - Actions
    @IBAction func editProfileTapped(_ sender: UIButton) {
//        let editVC = EditProfileViewController()
//        navigationController?.pushViewController(editVC, animated: true)
    }
}
