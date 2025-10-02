//
//  AboutViewController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 26/08/25.
//

import UIKit

class AboutViewController: UIViewController {
    
    @IBOutlet weak var textViewAbout: UITextView!
    
    @IBOutlet weak var titleLabel: UILabel!
    var contentText: String?   // 👈 will be set from SettingsVC
    var headerTitle: String?   // 👈 optional title for navigation bar
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        textViewAbout.text = contentText ?? "No information available."
        titleLabel.text = headerTitle
    }
    
    @IBAction func backTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}
