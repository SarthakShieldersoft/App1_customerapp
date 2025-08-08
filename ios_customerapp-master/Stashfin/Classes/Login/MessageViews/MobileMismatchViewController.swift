//
//  MobileMismatchViewController.swift
//  Stashfin
//
//  Created by Kethan on 27/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class MobileMismatchViewController: UIViewController {

    @IBOutlet weak var raisetktsubtitleLbl: UILabel!
    @IBOutlet weak var raisetktLbl: UILabel!
    @IBOutlet weak var loginwithOTPsubtitleLbl: UILabel!
    @IBOutlet weak var loginwithOTPLbl: UILabel!
    @IBOutlet weak var loginwithMobileSubtitleLbl: UILabel!
    @IBOutlet weak var loginwithMobileLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet private weak var closeButton: UIButton!
    @IBOutlet private weak var changeNumberBtn: UIButton!
    @IBOutlet private weak var continueWithOTP: UIButton!
    @IBOutlet private weak var continueWithOTPView: UIView!
    @IBOutlet private weak var raiseATicketButton: UIButton!
    
    weak var delegate: MessageActionProtocol?

    let viewModel  = MobileMismatchViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }
}

private extension MobileMismatchViewController {
    func configure() {
        titleLbl.text = "Stashfin has introduced an improved login process"
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(18)
        loginwithMobileLbl.text = "Login with registered mobile number"
        loginwithMobileLbl.font = CustomFont.shared().GETFONT_BOLD(16)
        loginwithMobileSubtitleLbl.text = "In order to login, please ensure that the SIM of your registered mobile number is present on this device"
        loginwithMobileSubtitleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        loginwithOTPLbl.text = "Login with OTP"
        loginwithOTPLbl.font = CustomFont.shared().GETFONT_BOLD(16)
        loginwithOTPsubtitleLbl.text = "Login stashfin account with your registered mobile number"
        loginwithOTPsubtitleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        raisetktLbl.text = "Raise a ticket"
        raisetktLbl.font = CustomFont.shared().GETFONT_BOLD(16)
        raisetktsubtitleLbl.text = "In case your mobile number has changed, please click here to raise a ticket with customer support"
        raisetktsubtitleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        
        continueWithOTPView.isHidden = !FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .login_with_otp)

        closeButton.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            me.dismiss(animated: true, completion: nil)
        }
        changeNumberBtn.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            me.delegate?.changeNumberAction()
        }
        continueWithOTP.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_1_update_number_btn")
            
            me.delegate?.continueWithOTP()
        }
        raiseATicketButton.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            me.delegate?.raiseTicketAction()
        }
    }
}
