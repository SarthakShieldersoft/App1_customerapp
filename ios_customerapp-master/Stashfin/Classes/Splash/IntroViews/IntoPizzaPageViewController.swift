//
//  IntoPizzaPageViewController.swift
//  PageView
//
//  Created by Kethan on 24/03/22.
//

import UIKit
import Lottie

class IntoPizzaPageViewController: UIViewController {

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var animateView: UIView!
    private let model = IntoPizzaPageModel()
    private let animationView = AnimationView()

    @IBOutlet private weak var bottomView: UIView!
    private var timer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
        // Do any additional setup after loading the view.
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        scrollForward()
        self.play()
    }

    @objc func onAnimate() {
        model.animateView.value = true
    }

    func scrollForward() {
        perform(#selector(onAnimate), with: nil, afterDelay: 0.05)
        self.bottomView.transform = CGAffineTransform(translationX: self.bottomView.bounds.origin.y + 400, y: 0)
    }

    @IBAction func onButtonTap(_ sender: UIButton) {
        timer?.invalidate()
        UserDefaults.standard.set(true, forKey: UserDefaultKey.SEEN_INTRO)
        model.checkLoggedInStatusAndMove()
    }
}

extension IntoPizzaPageViewController {

    func configure() {
        animationView.animation = Animation.named(model.animationName.value)
        animationView.frame = animateView.bounds
        animationView.currentProgress = 0.5
        animationView.contentMode = .scaleAspectFill
        animationView.center = animateView.center
        self.animateView.addSubview(animationView)

        model.animateView.bind(to: self) { me, val in
            if val {
                me.animateStackView()
            }
        }
        model.title.bind(to: titleLabel)
        model.desc.bind(to: descriptionLabel)
        self.bottomView.transform = CGAffineTransform(translationX: 0, y: self.bottomView.bounds.origin.y + 300)
        model.dismiss.bind(to: self) { me, val in
            if val {
                me.dismiss(animated: true, completion: nil)
            }
        }
        animationView.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        animationView.backgroundBehavior = .pauseAndRestore
        self.play()
    }

    func play() {
        animationView.play(fromProgress: 0.5,
                           toProgress: 1,
                           loopMode: .playOnce,
                           completion: nil)
    }

    func animateStackView() {
        self.bottomView.isHidden = true
        UIView.animate(withDuration: 1.0, delay: 0.0, options: .curveEaseInOut, animations: {
            self.bottomView.isHidden = false
            self.bottomView.transform = .identity
        })
    }
}

