//
//  HomeUserModel.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 29/08/25.
//

import Foundation

struct HomeUserModel: BaseUser {
    let uid: String
    let email: String
    let nickname: String
    let isSelf: Bool
    var lastMessage: String?

    init(user: UserModel, lastMessage: String? = nil) {
        self.uid = user.uid
        self.email = user.email
        self.nickname = user.nickname
        self.isSelf = user.isSelf
        self.lastMessage = lastMessage
    }
}
