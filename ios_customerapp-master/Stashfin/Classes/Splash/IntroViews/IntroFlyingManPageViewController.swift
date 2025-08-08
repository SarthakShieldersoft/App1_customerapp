//
//  IntroFlyingManPageViewController.swift
//  PageView
//
//  Created by Kethan on 24/03/22.
//

import UIKit
import Lottie

class IntroFlyingManPageViewController: UIViewController {

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var animateView: UIView!
    private let model = IntroFlyingManPageModel()
    private let animationView = AnimationView()
    private let bgView = AnimationView()

    @IBOutlet private weak var bottomView: UIView!
    private var timer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
        // Do any additional setup after loading the view.
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkAndUpadate()
        bgView.play()
        animationView.play()
    }

    @objc func onAnimate() {
        model.animateView.value = true
    }

    func startTimer() {
        timer = Timer.scheduledTimer(timeInterval: 3.5, target: self, selector: #selector(doIt), userInfo: nil, repeats: false)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
    }

    deinit {
        bgView.stop()
        animationView.stop()
        timer?.invalidate()
    }

    func checkAndUpadate() {
        self.bottomView.isHidden = true
        self.animationView.isHidden = true
        perform(#selector(onAnimate), with: nil, afterDelay: 0.05)
        if UserDefaults.standard.bool(forKey: "isForward") {
            self.bottomView.transform = CGAffineTransform(translationX: self.bottomView.frame.origin.x + 450, y:  0)
            self.animationView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            self.bgView.transform = CGAffineTransform(scaleX: 1.4, y: 1.2)
        } else {
            self.bottomView.transform = CGAffineTransform(translationX: self.bottomView.frame.origin.x - 450, y:  0)
            self.animationView.transform = CGAffineTransform(translationX: self.animationView.frame.origin.x + 450, y:  self.animationView.frame.origin.y - 300)
        }
        startTimer()
    }
}

extension IntroFlyingManPageViewController {

    func configure() {
        bgView.animation = Animation.named(model.bgAnimationName.value)
        bgView.frame = animateView.bounds
        bgView.loopMode = .loop
        bgView.contentMode = .scaleAspectFit
        self.animateView.addSubview(bgView)

        animationView.animation = Animation.named(model.animationName.value)
        animationView.frame = animateView.bounds
        animationView.loopMode = .loop
        self.animateView.addSubview(animationView)

        model.animateView.bind(to: self) { me, val in
            if val {
                me.animateStackView()
            }
        }
        model.title.bind(to: titleLabel)
        model.desc.bind(to: descriptionLabel)
        self.bottomView.transform = CGAffineTransform(translationX: 0, y: self.bottomView.bounds.origin.y + 500)

        bgView.transform = CGAffineTransform(scaleX: 1.2, y: 1.0)

        bgView.backgroundBehavior = .pauseAndRestore
        bgView.play()
        animationView.backgroundBehavior = .pauseAndRestore
        animationView.play()
    }

    func animateStackView() {
        self.bottomView.isHidden = false
        self.animationView.isHidden = false
        UIView.animate(withDuration: 1.0, delay: 0.0, options: .curveEaseInOut, animations: {
            self.animationView.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.bgView.transform = CGAffineTransform(scaleX: 1.2, y: 1.0)
            self.bottomView.transform = .identity
        })
    }

    @objc func doIt() {
        UIView.animate(withDuration: 1.0,
                       delay: 0.0,
                       options: [],
                       animations: {
            self.animationView.transform = CGAffineTransform(translationX: self.animationView.frame.origin.x + 450, y:  self.animationView.frame.origin.y - 300)
            self.bottomView.transform = CGAffineTransform(translationX: self.bottomView.frame.origin.x - 450, y:  0)
        })
    }
}

