//
//  SearchFriendModel.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 31/08/25.
//

import UIKit

class SearchFriendCell: UITableViewCell {
    @IBOutlet weak var nicknameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var btnAccept: UIButton!

    weak var delegate: SearchFriendCellDelegate?
    private var user: SearchUserModel?

    func configure(with user: SearchUserModel) {
        self.user = user
        nicknameLabel.text = user.nickname
        emailLabel.text = user.email

        // Style
        btnAccept.layer.cornerRadius = 8
        btnAccept.layer.borderWidth = 1
        btnAccept.layer.borderColor = UIColor.black.cgColor
        btnAccept.layer.backgroundColor = UIColor.c1.cgColor
        btnAccept.layer.shadowColor = UIColor.black.cgColor
        btnAccept.layer.shadowOpacity = 0.25
        btnAccept.layer.shadowOffset = CGSize(width: 0, height: 2)
        btnAccept.layer.shadowRadius = 4

        // Title
        btnAccept.setTitle(user.isFriend ? "Remove" : "Add", for: .normal)
    }

    @IBAction func btnAcceptTapped(_ sender: Any) {
        guard let user = user else { return }
        delegate?.didTapFriendButton(for: user)
    }
}
