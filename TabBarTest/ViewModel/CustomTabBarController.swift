//
//  CustomTabBarController.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 22/08/25.
//

import UIKit

class CustomTabBarController: UIViewController {
    
    private let containerView = UIView()
    private let tabBarView = UIView()
    
    private var buttons: [UIButton] = []
    private var currentVC: UIViewController?
    
    // MARK: - View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        //view.backgroundColor = .white
        setupLayout()
        setupTabBar()
        
        // Load default (Home)
        switchTo(viewController: instantiateVC(with: "HomeVC"))
        selectButton(buttons[0])
    }
    
    // MARK: - Setup UI
    private func setupLayout() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)
        
        tabBarView.backgroundColor = .white
        tabBarView.layer.cornerRadius = 20
        tabBarView.layer.shadowColor = UIColor.black.cgColor
        tabBarView.layer.shadowOpacity = 0.1
        tabBarView.layer.shadowOffset = CGSize(width: 0, height: -2)
        tabBarView.layer.shadowRadius = 8
        tabBarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabBarView)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: tabBarView.topAnchor),
            
            tabBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            tabBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tabBarView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            tabBarView.heightAnchor.constraint(equalToConstant: 70)
        ])
    }
    
    private func setupTabBar() {
        let homeButton = createTabButton(systemName: "house.fill", tag: 0)
        let searchFriend = createTabButton(systemName: "magnifyingglass", tag: 1)
        let profileButton = createTabButton(systemName: "person.circle.fill", tag: 2)
        let settingsButton = createTabButton(systemName: "gearshape.fill", tag: 3)
        
        buttons = [homeButton, searchFriend, profileButton, settingsButton]
        
        let stack = UIStackView(arrangedSubviews: buttons)
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        tabBarView.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: tabBarView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: tabBarView.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: tabBarView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: tabBarView.trailingAnchor)
        ])
    }
    
    private func createTabButton(systemName: String, tag: Int) -> UIButton {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        button.setImage(UIImage(systemName: systemName, withConfiguration: config), for: .normal)
        button.tintColor = .gray
        button.tag = tag
        button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
        return button
    }
    
    // MARK: - Load from storyboard
    private func instantiateVC(with id: String) -> UIViewController {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        return storyboard.instantiateViewController(withIdentifier: id)
    }
    
    // MARK: - Tab Actions
    @objc private func tabTapped(_ sender: UIButton) {
        switch sender.tag {
        case 0: switchTo(viewController: instantiateVC(with: "HomeVC"))
        case 1: switchTo(viewController: instantiateVC(with: "SearchVC"))
        case 2: switchTo(viewController: instantiateVC(with: "ProfileVC"))
        case 3: switchTo(viewController: instantiateVC(with: "SettingsVC"))
        default: break
        }
        selectButton(sender)
    }
    
    private func selectButton(_ button: UIButton) {
        // Reset all buttons
        buttons.forEach { $0.tintColor = .gray; $0.transform = .identity }
        
        // Highlight selected
        button.tintColor = .blue
        
        // Add bounce animation
        UIView.animate(withDuration: 0.2,
                       animations: {
                        button.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
                       }) { _ in
            UIView.animate(withDuration: 0.2) {
                button.transform = .identity
            }
        }
    }
    
    // MARK: - Switch Controller
    private func switchTo(viewController: UIViewController) {
        guard containerView.superview != nil else {
            print("⚠️ containerView not added yet")
            return
        }
        
        // Remove old VC safely
        if let currentVC = currentVC {
            currentVC.willMove(toParent: nil)
            currentVC.view.removeFromSuperview()
            currentVC.removeFromParent()
        }
        
        // Add new VC
        addChild(viewController)
        containerView.addSubview(viewController.view)
        
        viewController.view.frame = containerView.bounds
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        viewController.didMove(toParent: self)
        
        currentVC = viewController
    }

}

