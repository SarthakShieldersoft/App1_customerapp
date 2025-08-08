//
//  MessageFailedViewController.swift
//  Stashfin
//
//  Created by Kethan on 25/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class MessageFailedViewController: UIViewController {

    @IBOutlet private weak var closeButton: UIButton!
    @IBOutlet private weak var resendSMS: UIButton!
    @IBOutlet private weak var continueWithOTP: UIButton!
    @IBOutlet private weak var cWOTPUnderlineLabel: UILabel!

    @IBOutlet weak var subtitleLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    weak var delegate: MessageActionProtocol?

    let viewModel  = MessageFailedViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }
}

private extension MessageFailedViewController {
    func configure() {
        titleLbl.text = "Failed to send SMS"
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(24)
        subtitleLbl.text = "It is important to have good phone network and SMS balance to continue. If you have these covered, Please try again"
        subtitleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        resendSMS.setTitle("Retry with SMS", for: .normal)
        resendSMS.setRoundButtonProperties()
        continueWithOTP.setTitle("Continue with OTP", for: .normal)
        continueWithOTP.titleLabel?.font =  CustomFont.shared().GETFONT_REGULAR(21)
        cWOTPUnderlineLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        continueWithOTP.isHidden = !FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .login_with_otp)
        cWOTPUnderlineLabel.isHidden = continueWithOTP.isHidden
        
        closeButton.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            me.dismiss(animated: true, completion: nil)
        }
        resendSMS.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            me.delegate?.resend()
        }
        continueWithOTP.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_1_continue_otp_btn")

            me.delegate?.continueWithOTP()
        }
    }
}
