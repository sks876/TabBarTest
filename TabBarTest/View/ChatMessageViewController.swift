//
//  ChatMessageViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 24/08/25.
//

import UIKit
import FirebaseAuth
import FirebaseDatabase
import IQKeyboardManagerSwift

class ChatMessageViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var messageTextField: UITextField!
    @IBOutlet weak var sendButton: UIButton!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var textViewBottomConstraint: NSLayoutConstraint!
    
    var friendUser: HomeUserModel?
    private var viewModel: ChatMessageViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Setup
        guard let friendUid = friendUser?.uid else { return }
        viewModel = ChatMessageViewModel(friendUid: friendUid)
        
        nameLabel.text = friendUser?.nickname ?? "Chat"
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ChatMessageCell.self, forCellReuseIdentifier: "ChatMessageCell")
        tableView.separatorStyle = .none
        
        bindViewModel()
        viewModel.observeMessages()
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        IQKeyboardManager.shared.isEnabled = false
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        IQKeyboardManager.shared.isEnabled = true
    }
    
    @objc func keyboardWillShow(notification : Notification){
        if let userInfo = (notification as Notification).userInfo,
           let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
           let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double {
            textViewBottomConstraint.constant = -keyboardFrame.height
            UIView.animate(withDuration: duration) {
                self.view.layoutIfNeeded()
            }
        }
        
    }
    
    @objc func keyboardWillHide(notification: Notification){
        if let userInfo = (notification as Notification).userInfo,
           let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
           let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double {
            textViewBottomConstraint.constant = 0
            UIView.animate(withDuration: duration) {
                self.view.layoutIfNeeded()
            }
        }
    }
    
    @IBAction func backTapped(_ sender: Any) { navigationController?.popViewController(animated: true)
    }
    
    private func bindViewModel() {
        viewModel.reloadTableView = { [weak self] in
            DispatchQueue.main.async {
                self?.tableView.reloadData()
            }
        }
        
        viewModel.scrollToBottom = { [weak self] in
            DispatchQueue.main.async {
                if let count = self?.viewModel.messages.count, count > 0 {
                    let indexPath = IndexPath(row: count - 1, section: 0)
                    self?.tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
                }
            }
        }
    }
    
    @IBAction func sendButtonTapped(_ sender: Any) {
        if let text = messageTextField.text {
            viewModel.sendMessage(text: text)
            messageTextField.text = ""
        }
    }
}

// MARK: - UITableView Delegate & DataSource
extension ChatMessageViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.messages.count
    }
    
    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ChatMessageCell", for: indexPath) as? ChatMessageCell else {
            return UITableViewCell()
        }
        
        let message = viewModel.messages[indexPath.row]
        cell.backgroundColor = .clear
        cell.messageLabel.text = message.text
        cell.isIncoming = (message.senderId != Auth.auth().currentUser?.uid)
        
        return cell
    }
}
