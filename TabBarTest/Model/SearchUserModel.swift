//
//  SearchUserModel.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 29/08/25.
//

import Foundation

struct SearchUserModel: BaseUser {
    let uid: String
    let email: String
    let nickname: String
    let isSelf: Bool
    var isFriend: Bool

    init(user: UserModel, isFriend: Bool = false) {
        self.uid = user.uid
        self.email = user.email
        self.nickname = user.nickname
        self.isSelf = user.isSelf
        self.isFriend = isFriend
    }
}

