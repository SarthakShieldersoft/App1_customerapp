//
//  FTOTPVC.swift
//  Stashfin
//
//  Created by Mac Mini on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class FTOTPVC: UIViewController {
    
    @IBOutlet weak var otpTitleLabel: UILabel!
    @IBOutlet weak var titleDescLabel: UILabel!
    
    @IBOutlet weak var otpView: MobileSendOTPView!
    
    @IBOutlet weak var buttonView: NextButtonView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        
        callSendOTPService()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        titleDescLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        titleDescLabel.text = "We have sent an OTP on your registered mobile number"
        titleDescLabel.textColor = .darkGray
        
        otpView.setProperties(showOtp: true, delegate: self, placeHolder: "Enter OTP", type: .OTP_BANK)
        
        buttonView.setProperties(nextBtnTitle: "Proceed", delegate: self)

        showHideOTPView(show: false)
    }
    
    private func showHideOTPView(show: Bool = true, showVoiceOTP: Bool = false) {
        otpView.isHidden = !show
        otpView.setVoiceOtpButton(hide: !showVoiceOTP)
                
        if show {
            otpView.startTimer()
        }
    }
    
    private func callSendOTPService() {
        let param = ["mode" : "sendFundTransferOTP"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let message = dictionary["msg"] as? String {
                    CommonAlert.shared().showAlert(message: message)
                }
                
                self.showHideOTPView()
            }
            
        }, failure: { (error, responseObj) in
            
            self.otpView.stopTimer()
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
        
    private func callSubmitService() {
        
        let param: [String : String] = ["mode"    : "verifySupOtp",
                                        "otp"     : otpView.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, (status.uppercased() == "OTP_MATCHED" || status.uppercased() == "OTP_VERIFIED") {
                
                if let vc = CommonUtils.shared().getSpecificVC(targetClass: TransferFundsVC.self, navController: CommonHandler.shared().homeNavController) as? TransferFundsVC
                {
                    vc.callFundTransferService()
                    CommonHandler.shared().homeNavController.popToViewController(vc, animated: true)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}

extension FTOTPVC: MobileSendOTPViewDelegate {
    func sendVoiceOtp() {

    }
    
    func sendOtp() {
        callSendOTPService()
    }
    
    func onMobileChangeResetFields() {
        
    }
}

extension FTOTPVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if otpView.getFieldValue().count < Constants.OTP_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_OTP)
            return
        }
        callSubmitService()
    }
}
