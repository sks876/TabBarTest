//
//  CircularSearchView.swift
//  TabBarTest
//
//  Created by sudhanshu kumar on 27/08/25.
//

import UIKit

class CircularView: UIImageView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        self.image = UIImage(systemName: "arrow.2.circlepath") // SF Symbol
        self.tintColor = .systemBlue
        self.contentMode = .scaleAspectFit
        self.isHidden = true
    }
    
    // MARK: - Loader Animation
    func startAnimation() {
        self.isHidden = false
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.fromValue = 0
        rotation.toValue = 2 * Double.pi
        rotation.duration = 1.0
        rotation.repeatCount = .infinity
        layer.add(rotation, forKey: "spin")
    }

    func stopAnimation() {
        layer.removeAllAnimations()
        self.isHidden = true
    }
}
