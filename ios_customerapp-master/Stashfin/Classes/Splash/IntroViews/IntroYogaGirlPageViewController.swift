//
//  IntroYogaGirlPageViewController.swift
//  PageView
//
//  Created by Kethan on 24/03/22.
//

import UIKit
import Lottie

class IntroYogaGirlPageViewController: UIViewController {

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var animateView: UIView!
    private let model = IntroYogaGirlPageModel()
    @IBOutlet private weak var animationImageView: UIImageView!
    private let bgYogaGirlView = AnimationView()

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
        bgYogaGirlView.play()
    }

    @objc func onAnimate() {
        model.animateView.value = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
    }

    func startTimer() {
        timer = Timer.scheduledTimer(timeInterval: 3.5, target: self, selector: #selector(doIt), userInfo: nil, repeats: false)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        bgYogaGirlView.stop()
        timer?.invalidate()
    }


    func checkAndUpadate() {
        self.bottomView.isHidden = true
        self.animationImageView.isHidden = true
        perform(#selector(onAnimate), with: nil, afterDelay: 0.05)
        if UserDefaults.standard.bool(forKey: "isForward") {
            self.bottomView.transform = CGAffineTransform(translationX: self.bottomView.frame.origin.x + 450, y:  0) //forward
            self.animationImageView.transform = CGAffineTransform(translationX: self.animationImageView.frame.origin.x - 450, y:  0)
        } else {
            self.bottomView.transform = CGAffineTransform(translationX: self.bottomView.frame.origin.x - 450, y:  0) //backward
            self.animationImageView.transform = CGAffineTransform(translationX: self.animationImageView.frame.origin.x + 450, y: 0)
        }
        startTimer()
    }
}

extension IntroYogaGirlPageViewController {

    func configure() {
        bgYogaGirlView.animation = Animation.named(model.bgAnimationName.value)
        bgYogaGirlView.frame = animateView.bounds
        bgYogaGirlView.loopMode = .loop
        bgYogaGirlView.contentMode = .scaleAspectFit
        self.animateView.addSubview(bgYogaGirlView)

        model.animateView.bind(to: self) { me, val in
            if val {
                me.animateStackView()
            }
        }
        model.title.bind(to: titleLabel)
        model.desc.bind(to: descriptionLabel)
        self.bottomView.transform = CGAffineTransform(translationX: 0, y: self.bottomView.bounds.origin.y + 300)
        self.animationImageView.transform = CGAffineTransform(translationX: self.animationImageView.frame.origin.x - 400, y:  0)
        bgYogaGirlView.transform = CGAffineTransform(scaleX: 1.2, y: 1.0)
        bgYogaGirlView.backgroundBehavior = .pauseAndRestore
        bgYogaGirlView.play()
    }

    func animateStackView() {
        self.bottomView.isHidden = true
        self.animationImageView.isHidden = true
        UIView.animate(withDuration: 1.0, delay: 0.0, options: .curveEaseInOut, animations: {
            self.bottomView.isHidden = false
            self.animationImageView.isHidden = false
            self.bottomView.transform = .identity
            self.animationImageView.transform = .identity
        })
    }

    @objc func doIt() {
        UIView.animate(withDuration: 1.0,
                       delay: 0.0,
                       options: [],
                       animations: {
            self.animationImageView.transform = CGAffineTransform(translationX: self.animationImageView.frame.origin.x + 450, y:  0)
            self.bottomView.transform = CGAffineTransform(translationX: self.bottomView.frame.origin.x - 450, y:  0)
        })
    }
}

