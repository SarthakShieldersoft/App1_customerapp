//
//  MessageVerifyViewController.swift
//  Stashfin
//
//  Created by Kethan on 25/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit
import MBCircularProgressBar

class MessageVerifyViewController: UIViewController {
    let viewModel  = MessageVerifyViewModel()

    @IBOutlet weak var subtitleLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    weak var delegate: MessageActionProtocol?
    @IBOutlet private weak var timerLabel: UILabel!
    var phoneNumber = ""
    var token = ""
    var timer: Timer?
    @IBOutlet private weak var progressView: UIView!
    @IBOutlet private weak var circularrogressView: MBCircularProgressBarView!

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }
}

private extension MessageVerifyViewController {
    func configure() {
        titleLbl.text = "Verifying your mobile number"
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(22)
        subtitleLbl.text = "Please do not press back or switch to another app while we are verifying your mobile number"
        subtitleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        initalizeMRprogress()
        viewModel.count.bind(to: self) { me, val in
            if val == 60 {
                me.timer?.invalidate()
                me.delegate?.onShowError()
            }
        }
        viewModel.canContinue.bind(to: self) { me, val in
            if val {
                me.timer?.invalidate()
                me.delegate?.onSuccess(dataModel: me.viewModel.reverseOtpModel)
            }
        }
        timerLabel.text = "60"
        timerLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateProgress), userInfo: nil, repeats: true)
        viewModel.count.bind(to: self) { me, val in
            if val > 0, val % 7 == 0 {
                me.viewModel.checkOTPStatus(phone: me.phoneNumber, token: me.token)
            }
        }
    }

    func initalizeMRprogress() {
        circularrogressView.showValueString = false
    }

    @objc func updateProgress() {
        viewModel.count.value = viewModel.count.value + 1
        circularrogressView.value = CGFloat(60 - viewModel.count.value)
        timerLabel.text = "\(60 - viewModel.count.value)"
     }
}
