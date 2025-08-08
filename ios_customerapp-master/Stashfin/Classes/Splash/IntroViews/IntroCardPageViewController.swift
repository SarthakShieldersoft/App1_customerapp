//
//  IntroCardPageViewController.swift
//  PageView
//
//  Created by Kethan on 24/03/22.
//

import UIKit
import Lottie

class IntroCardPageViewController: UIViewController {

    @IBOutlet private weak var cardOneImage: UIImageView!
    @IBOutlet private weak var cardTwoImage: UIImageView!
    @IBOutlet private weak var lightImage: UIImageView!

    @IBOutlet private weak var stackview: UIStackView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var mainView: UIView!
    @IBOutlet private weak var knowMoreBtn: UIButton!

    private let model = IntroCardPageModel()
    private var timer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(invalidateTimer), name: NSNotification.Name("StopTimer"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(startTimer), name: NSNotification.Name("StartTimer"), object: nil)
        configure()
        // Do any additional setup after loading the view.
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkAndUpdate()
    }

    @objc func invalidateTimer() {
        timer?.invalidate()
    }

    @objc func startTimer() {
        timer = Timer.scheduledTimer(timeInterval: 3.3, target: self, selector: #selector(doIt), userInfo: nil, repeats: false)
    }

    @objc func onAnimate() {
        model.animateView.value = true
    }

    @objc func checkAndUpdate() {
        timer?.invalidate()
        if !UserDefaults.standard.bool(forKey: "isForward") {
            self.stackview.transform = CGAffineTransform(translationX: self.stackview.frame.origin.x + 400, y:  0)
        } 
        perform(#selector(onAnimate), with: nil, afterDelay: 0.05)
        startTimer()
    }

    deinit {
        timer?.invalidate()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
    }
}


extension IntroCardPageViewController {
    func configure() {
        knowMoreBtn.setUnderline(color: UIColor(red: 0.0 / 255.0, green: 89.0 / 255.0, blue: 160.0 / 255.0, alpha: 1.0), font: CustomFont.shared().GETFONT_REGULAR(10))
        model.title.bind(to: titleLabel)
        model.desc.bind(to: descriptionLabel)
        model.animateView.bind(to: self) { me, val in
            if val {
                me.animateView()
            }
        }
        knowMoreBtn.reactive.controlEvents(.touchUpInside).bind(to: self) { me, val in
            me.model.routeToWeb(vcIntro: me)
        }
        self.lightImage.alpha = 0.0
        self.stackview.transform = CGAffineTransform(translationX: 0, y: self.stackview.bounds.origin.y + 300)
        self.mainView.transform = CGAffineTransform(translationX: 0, y: self.mainView.bounds.origin.y + self.mainView.frame.height)
        self.cardOneImage.transform = CGAffineTransform(translationX: 0, y: self.cardOneImage.bounds.origin.y + self.mainView.frame.height)
        self.cardTwoImage.transform = CGAffineTransform(translationX: 0, y: self.cardTwoImage.bounds.origin.y + self.mainView.frame.height)
    }

    func animateView() {
        self.mainView.isHidden = true
        self.stackview.isHidden = true
        UIView.animate(withDuration: 0.8, delay: 0.0, options: .curveEaseInOut, animations: {
            self.mainView.isHidden = false
            self.mainView.transform = .identity
        })
        UIView.animate(withDuration: 0.9, delay: 0.0, options: .curveEaseInOut, animations: {
            self.cardOneImage.transform = .identity
        })
        UIView.animate(withDuration: 1.0, delay: 0.0, options: .curveEaseInOut, animations: {
            self.cardTwoImage.transform = .identity
            self.stackview.isHidden = false
            self.stackview.transform = .identity
        }, completion: { _ in
            self.lightImage.alpha = 1.0
        })
    }

    @objc func doIt() {
        UIView.animate(withDuration: 1.0,
                       delay: 0.0,
                       options: [],
                       animations: {
            self.stackview.transform = CGAffineTransform(translationX: self.stackview.frame.origin.x - 400, y:  0)
        })
    }
}
