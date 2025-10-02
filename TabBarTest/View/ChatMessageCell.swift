//
//  ChatMessageCell.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 12/09/25.
//

import UIKit

class ChatMessageCell: UITableViewCell {
    
    let bubbleView = UIView()
    let messageLabel = UILabel()
    
    var isIncoming: Bool = false {
        didSet {
            // Change bubble color and alignment based on sender
            bubbleView.backgroundColor = isIncoming ? UIColor.systemGray5 : UIColor.systemBlue
            messageLabel.textColor = isIncoming ? .black : .white
            
            // Adjust alignment
            if isIncoming {
                bubbleLeadingConstraint.isActive = true
                bubbleTrailingConstraint.isActive = false
            } else {
                bubbleLeadingConstraint.isActive = false
                bubbleTrailingConstraint.isActive = true
            }
        }
    }
    
    private var bubbleLeadingConstraint: NSLayoutConstraint!
    private var bubbleTrailingConstraint: NSLayoutConstraint!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        selectionStyle = .none
        
        // Bubble view
        bubbleView.layer.cornerRadius = 16
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bubbleView)
        
        // Message label
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        bubbleView.addSubview(messageLabel)
        
        // Constraints for message label inside bubble
        NSLayoutConstraint.activate([
            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 8),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -8),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 12),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -12)
        ])
        
        // Constraints for bubble view
        bubbleLeadingConstraint = bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16)
        bubbleTrailingConstraint = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        
        NSLayoutConstraint.activate([
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            bubbleView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.7)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

