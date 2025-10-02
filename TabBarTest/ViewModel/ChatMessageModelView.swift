//
//  ChatMessageModel.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 31/08/25.
//

import Foundation
import FirebaseAuth
import FirebaseDatabase

final class ChatMessageViewModel {
    
    private var ref: DatabaseReference!
    private var currentUid: String?
    private var friendUid: String
    
    // Messages (output for view)
    private(set) var messages: [Message] = [] {
        didSet {
            self.reloadTableView?()
        }
    }
    
    // Closures for View to react
    var reloadTableView: (() -> Void)?
    var scrollToBottom: (() -> Void)?
    
    init(friendUid: String) {
        self.friendUid = friendUid
        self.currentUid = Auth.auth().currentUser?.uid
        self.ref = Database.database().reference()
    }
    
    // MARK: - Fetch Messages
    func observeMessages() {
        guard let senderId = currentUid else { return }
        let chatId = generateChatId(uid1: senderId, uid2: friendUid)
        
        ref.child("messages").child(chatId).observe(.value) { [weak self] snapshot in
            var newMessages: [Message] = []
            
            for child in snapshot.children {
                if let snap = child as? DataSnapshot,
                   let dict = snap.value as? [String: Any],
                   let senderId = dict["senderId"] as? String,
                   let text = dict["text"] as? String,
                   let timestamp = dict["timestamp"] as? Double {
                    
                    let msg = Message(senderId: senderId, text: text, timestamp: timestamp)
                    newMessages.append(msg)
                }
            }
            
            self?.messages = newMessages.sorted { $0.timestamp < $1.timestamp }
            self?.scrollToBottom?()
        }
    }
    
    // MARK: - Send Message
    func sendMessage(text: String) {
        guard let senderId = currentUid, !text.isEmpty else { return }
        let timestamp = Date().timeIntervalSince1970
        
        let messageData: [String: Any] = [
            "senderId": senderId,
            "text": text,
            "timestamp": timestamp
        ]
        
        let chatId = generateChatId(uid1: senderId, uid2: friendUid)
        ref.child("messages").child(chatId).childByAutoId().setValue(messageData)
    }
    
    // MARK: - Helpers
    private func generateChatId(uid1: String, uid2: String) -> String {
        return uid1 < uid2 ? "\(uid1)_\(uid2)" : "\(uid2)_\(uid1)"
    }
}
