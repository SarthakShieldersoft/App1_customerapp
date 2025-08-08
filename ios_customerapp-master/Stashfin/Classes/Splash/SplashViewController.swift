//
//  SplashViewController.swift
//  Stashfin
//
//  Created by Macbook on 07/04/20.
//  Copyright © 2019 Stashfin. All rights reserved.
//

import UIKit
import Lottie

class SplashViewController: UIViewController {
    @IBOutlet weak var bgView: UIImageView!
    @IBOutlet private weak var contentView: UIView!
    @IBOutlet private weak var bottomStackView: UIStackView!
    let model = SplashViewModel()
    
    var animationView = LottieAnimationView()
    
    override func loadView() {
        super.loadView()
#if SENTINEL
        bgView.image = UIImage(named: "Splash")
        bgView.isHidden = false
        contentView.isHidden = true
        bottomStackView.isHidden = true
#endif
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
#if SENTINEL
        self.model.checkLoggedInStatusAndMove()
        
#elseif STASHFIN
        self.configure()
#endif
        
        model.getStatusBarHeader()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        model.checkStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CommonHandler.shared().showFloatingButton(hide: true)
        
#if STASHFIN
        perform(#selector(showBottomview), with: nil, afterDelay: 0.5)
#endif
    }
    
    @objc func showBottomview() {
        self.bottomStackView.isHidden = false
        UIView.animate(withDuration: 0.5, delay: 0.0, options: .curveEaseInOut, animations: {
            self.bottomStackView.transform = .identity
        })
    }
}


extension SplashViewController {
    private func configure() {
        model.statusAnimationName.bind(to: self) { (me, value) in
            me.addAnimationView(animationName: value)
        }
        bottomStackView.isHidden = true
        self.bottomStackView.transform = CGAffineTransform(translationX: 0, y: self.bottomStackView.bounds.origin.y + 300)
    }
    
    func addAnimationView(animationName: String) {
        animationView = LottieAnimationView()
        animationView.frame = AppDelegate.instance.window!.bounds
        animationView.animateImage(name: animationName, playMode: .playOnce) { [weak self] (completed) in
            if completed {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self?.model.checkLoggedInStatusAndMove()
                }
            }
        }
        self.contentView.addSubview(animationView)
    }
}
