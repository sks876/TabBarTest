//
//  SearchFriendViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 23/08/25.
//

import UIKit
import FirebaseAuth
import FirebaseDatabase
import IQKeyboardManagerSwift

protocol SearchFriendCellDelegate: AnyObject {
    func didTapFriendButton(for user: SearchUserModel)
}

class SearchFriendViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchTextField: UITextField!

    // Use the specialized model
    var users: [SearchUserModel] = []
    var filteredUsers: [SearchUserModel] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        tableView.delegate = self
        tableView.dataSource = self
        tableView.allowsSelection = false

        searchTextField.layer.cornerRadius = 8
        searchTextField.layer.shadowColor = UIColor.black.cgColor
        searchTextField.layer.shadowOpacity = 0.25
        searchTextField.layer.shadowOffset = CGSize(width: 0, height: 2)
        searchTextField.layer.shadowRadius = 4
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)

        fetchAllUsers()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        IQKeyboardManager.shared.isEnabled = false
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        IQKeyboardManager.shared.isEnabled = true
    }
    // MARK: - Fetch Users + Friends
    private func fetchAllUsers() {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        let ref = Database.database().reference()

        // 1) Fetch current user's friends
        ref.child("friends").child(currentUid).observe(.value, with: { snapshot in
            var currentFriends: Set<String> = []
            if let friendsDict = snapshot.value as? [String: Any] {
                currentFriends = Set(friendsDict.keys)
            }

            // 2) Fetch all users
            ref.child("users").observeSingleEvent(of: .value, with: { snapshot in
                var all: [SearchUserModel] = []

                for child in snapshot.children {
                    if let snap = child as? DataSnapshot,
                       let dict = snap.value as? [String: Any],
                       let email = dict["email"] as? String,
                       let nickname = dict["nickname"] as? String {

                        // Skip current user
                        if snap.key == currentUid { continue }

                        let base = UserModel(uid: snap.key, email: email, nickname: nickname, isSelf: false)
                        let isFriend = currentFriends.contains(snap.key)
                        let item = SearchUserModel(user: base, isFriend: isFriend)
                        all.append(item)
                    }
                }

                self.users = all
                self.filteredUsers = all
                self.tableView.reloadData()
            })
        })
    }

    // MARK: - Search Filter
    @objc private func searchTextChanged() {
        let text = searchTextField.text?.lowercased() ?? ""
        if text.isEmpty {
            filteredUsers = users
        } else {
            filteredUsers = users.filter { $0.nickname.lowercased().contains(text) || $0.email.lowercased().contains(text) }
        }
        tableView.reloadData()
    }
}

// MARK: - TableView
extension SearchFriendViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredUsers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SearchFriendCell", for: indexPath) as! SearchFriendCell
        let user = filteredUsers[indexPath.row]
        cell.configure(with: user)
        cell.delegate = self
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// MARK: - Cell Delegate handling (Firebase writes here)
extension SearchFriendViewController: SearchFriendCellDelegate {
    func didTapFriendButton(for user: SearchUserModel) {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        let ref = Database.database().reference().child("friends")

        if user.isFriend {
            // Remove friendship both ways
            ref.child(currentUid).child(user.uid).removeValue()
            ref.child(user.uid).child(currentUid).removeValue()
            updateUserFriendship(uid: user.uid, isFriend: false)
        } else {
            // Add friendship both ways
            ref.child(currentUid).child(user.uid).setValue(true)
            ref.child(user.uid).child(currentUid).setValue(true)
            updateUserFriendship(uid: user.uid, isFriend: true)
        }
    }

    private func updateUserFriendship(uid: String, isFriend: Bool) {
        if let i = users.firstIndex(where: { $0.uid == uid }) {
            users[i].isFriend = isFriend
        }
        if let j = filteredUsers.firstIndex(where: { $0.uid == uid }) {
            filteredUsers[j].isFriend = isFriend
            tableView.reloadRows(at: [IndexPath(row: j, section: 0)], with: .automatic)
        }
    }
}

