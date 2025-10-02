//
//  HomeViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 22/08/25.
//



import UIKit
import FirebaseAuth
import FirebaseDatabase

class HomeViewController: UIViewController {

    @IBOutlet weak var nicknameLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    
    var chatList: [HomeUserModel] = []   // ✅ now uses specialized model
    var selectedIndexPath :IndexPath?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        print(chatList.count)
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        fetchCurrentUserAndFriends()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        if let indexPath = selectedIndexPath {
            tableView.deselectRow(at: indexPath, animated: true)
            selectedIndexPath = nil
        }
    }
    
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
                    
                    self.chatList = [currentUser]
                    self.tableView.reloadData()
                    
                    self.fetchFriends(currentUid: currentUid)
                }
            })

    }
    
    private func fetchFriends(currentUid: String) {
        let ref = Database.database().reference().child("friends").child(currentUid)
        ref.observeSingleEvent(of: .value, with: { snapshot in
            for child in snapshot.children {
                if let snap = child as? DataSnapshot {
                    let friendUid = snap.key
                    
                    Database.database().reference()
                        .child("users").child(friendUid)
                        .observeSingleEvent(of: .value, with: { userSnap in
                            if let dict = userSnap.value as? [String: Any],
                               let email = dict["email"] as? String,
                               let nickname = dict["nickname"] as? String {
                                
                                let baseFriend = UserModel(
                                    uid: friendUid,
                                    email: email,
                                    nickname: nickname,
                                    isSelf: false
                                )
                                
                                var friend = HomeUserModel(user: baseFriend)
                                
                                // ✅ Fetch last message
                                self.fetchLastMessage(currentUid: currentUid, friendUid: friendUid) { lastMsg in
                                    friend.lastMessage = lastMsg
                                    
                                    self.chatList.append(friend)
                                    DispatchQueue.main.async {
                                        self.tableView.reloadData()
                                    }
                                }
                            }
                        })
                }
            }
        })
    }


    private func fetchLastMessage(currentUid: String,
                                  friendUid: String,
                                  completion: @escaping (String?) -> Void) {
        let chatId = currentUid < friendUid
            ? "\(currentUid)_\(friendUid)"
            : "\(friendUid)_\(currentUid)"
        
        Database.database().reference()
            .child("messages").child(chatId)
            .queryOrdered(byChild: "timestamp")
            .queryLimited(toLast: 1)
            .observeSingleEvent(of: .value) { snapshot in
                if let snap = snapshot.children.allObjects.first as? DataSnapshot,
                   let dict = snap.value as? [String: Any],
                   let text = dict["text"] as? String {
                    completion(text)
                } else {
                    completion("No messages yet")
                }
            }
    }

    
}

extension HomeViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return chatList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ChatListCell", for: indexPath) as! ChatListCell
        let user = chatList[indexPath.row]
        
        cell.nicknameLabel.text = user.isSelf ? "You (\(user.nickname))" : user.nickname
        cell.lastmessageLabel.text = user.lastMessage ?? "Loading..."
        
        cell.layer.cornerRadius = 8
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.layer.shadowOpacity = 0.25
        cell.layer.shadowOffset = CGSize(width: 0, height: 2)
        cell.layer.shadowRadius = 4
        cell.selectionStyle = .none
        cell.fullView.layer.borderColor = UIColor.lightGray.cgColor
        cell.fullView.layer.borderWidth = 0.5
        cell.fullView.layer.cornerRadius = 12
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndexPath = indexPath
        let vc = storyboard?.instantiateViewController(withIdentifier: "ChatMessageVC") as! ChatMessageViewController
        vc.friendUser = chatList[indexPath.row] // ✅ Pass specialized HomeUserModel
        navigationController?.pushViewController(vc, animated: true)
    }
}

