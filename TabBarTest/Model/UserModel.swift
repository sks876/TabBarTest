//
//  UserModel.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 29/08/25.
//

// Models/UserModel.swift
import Foundation

protocol BaseUser {
    var uid: String { get }
    var email: String { get }
    var nickname: String { get }
    var isSelf: Bool { get }
}

struct UserModel: BaseUser {
    let uid: String
    let email: String
    let nickname: String
    let isSelf: Bool
}

