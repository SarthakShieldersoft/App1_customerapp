//
//  IntroCardPage2ViewController.swift
//  PageView
//
//  Created by Kethan on 24/03/22.
//

import UIKit
import Lottie

class IntroCardPage2ViewController: UIViewController {

    @IBOutlet private weak var cardOneImage: UIImageView!
    @IBOutlet private weak var cardTwoImage: UIImageView!
    @IBOutlet private weak var lightImage: UIImageView!

    @IBOutlet private weak var stackview: UIStackView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var knowMoreBtn: UIButton!

    private let model = IntroCard2PageModel()
    private var timer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(invalidateTimer), name: NSNotification.Name("StopTimer"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(startTimer), name: NSNotification.Name("StartTimer"), object: nil)
        configure()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        timer?.invalidate()
        checkAndUpadate()
    }

    @objc func invalidateTimer() {
        timer?.invalidate()
    }

    @objc func onAnimate() {
        model.animateView.value = true
    }

    @objc func startTimer() {
        timer = Timer.scheduledTimer(timeInterval: 3.7, target: self, selector: #selector(doIt), userInfo: nil, repeats: false)
    }

    deinit {
        timer?.invalidate()
    }

    func checkAndUpadate() {
        self.stackview.isHidden = true
        if UserDefaults.standard.bool(forKey: "isForward") {
            self.stackview.transform = CGAffineTransform(translationX: self.stackview.frame.origin.x + 400, y:  0) //forward
        } else {
            self.stackview.transform = CGAffineTransform(translationX: self.stackview.frame.origin.x - 400, y:  0) //backward
        }
        perform(#selector(onAnimate), with: nil, afterDelay: 0.05)
        startTimer()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
    }
}


extension IntroCardPage2ViewController {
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
        self.stackview.transform = CGAffineTransform(translationX: 0, y: self.stackview.bounds.origin.y + 300)
    }

    func animateView() {
        self.stackview.isHidden = true
        UIView.animate(withDuration: 1.0, delay: 0.0, options: .curveEaseInOut, animations: {
            self.stackview.isHidden = false
            self.stackview.transform = .identity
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
