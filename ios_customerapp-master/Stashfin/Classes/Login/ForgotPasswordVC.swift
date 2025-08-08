//
//  ForgotPasswordVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ForgotPasswordVC: UIViewController {
    @IBOutlet weak var staticLabel: UILabel!
    
    @IBOutlet weak var mobileNumberView: MobileSendOTPView!
    @IBOutlet weak var otpView: CustomTextFieldView!
    @IBOutlet weak var createPwdView: CustomTextFieldView!
    @IBOutlet weak var confirmPwdView: CustomTextFieldView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var helpBtnView: NeedHelpButtonView!
    @IBOutlet weak var passwordHintLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Reset Password", showBack: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        view.backgroundColor = Color.LIGHTER_GRAY
        
        staticLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        staticLabel.text = "We will send an otp to your registered mobile number."
        
        //SK Change - VAPT
//        passwordHintLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
//        passwordHintLabel.text = "*\(ToastMessages.ENTER_VALID_PASSWORD)."
        
        mobileNumberView.setProperties(showOtp: true, delegate: self)
        otpView.setProperties(placeHolder: "Enter OTP", type: .OTP)
        createPwdView.setProperties(placeHolder: "New Password", type: .Password, showRightIcon: true)
        confirmPwdView.setProperties(placeHolder: "Confirm Password", type: .Password)

        self.buttonView.setProperties(nextBtnTitle: "Submit", delegate: self)
        self.helpBtnView.setProperties(pageName: .forgot_password)
        
        showOtpFields()
    }
    
    private func showOtpFields(show: Bool = false) {
        otpView.isHidden = !show
        createPwdView.isHidden = !show
        confirmPwdView.isHidden = !show
        passwordHintLabel.isHidden = !show
        buttonView.isHidden = !show
        helpBtnView.isHidden = true //!show //SA-931
        
        if show {
            mobileNumberView.startTimer()
            mobileNumberView.showResendOtpView()
        }
        else {
            mobileNumberView.setVoiceOtpButton(hide: true)
            mobileNumberView.stopTimer()
        }
    }
    
    private func callSendOTPService() {
        let param: [String : String] = ["mode"     : "generate_otp_forgotPwd",
                                        "phone"    : mobileNumberView.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let message = dictionary["msg"] as? String {
                    CommonAlert.shared().showAlert(message: message)
                }
                
                if let showVoiceOtp = dictionary["show_voice_otp"] as? Bool {
                    self.mobileNumberView.setVoiceOtpButton(hide: !showVoiceOtp)
                }
                
                self.showOtpFields(show: true)
            }
            
        }, failure: { (error, responseObj) in
            
            self.mobileNumberView.stopTimer()
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func callVoiceOTPService() {
        
        let param: [String : String] = ["mode"             : "send_voice_otp",
                                        "is_registered"    : "1",
                                        "voice_otp_type"   : "forgot_password",
                                        "phone"            : mobileNumberView.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                
                CommonAlert.shared().showAlert(message: "Voice OTP has been sent successfully")
                self.mobileNumberView.startTimer()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func callSubmitService() {
        
        let param: [String : String] = ["mode"        : "forgotPwdSubmit",
                                        "emailPhone"  : mobileNumberView.getFieldValue(),
                                        "password"    : createPwdView.getFieldValue(),
                                        "otp"         : otpView.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                
                CommonAlert.shared().showAlert(message: "Password changed successfully", okAction: { action in
                    CommonHandler.shared().loginNavController.popViewController(animated: true)
                })
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}

extension ForgotPasswordVC: MobileSendOTPViewDelegate {
    func sendVoiceOtp() {
        callVoiceOTPService()
    }
    
    func sendOtp() {
        callSendOTPService()
    }
    
    func onMobileChangeResetFields() {
        showOtpFields()
    }
}

extension ForgotPasswordVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if otpView.getFieldValue().count != Constants.OTP_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_OTP)
            return
        }
        else if createPwdView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CREATE_PASSWORD)
            return
        }
        else if createPwdView.getFieldValue().count < 8 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_MIN_LEN_PASSWORD)
            return
        }
        //SK Change - VAPT
//        else if !createPwdView.getFieldValue().isValidPassword {
//            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_PASSWORD)
//            return
//        }
        else if confirmPwdView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CONFIRM_PASSWORD)
            return
        }
        else if createPwdView.getFieldValue() != confirmPwdView.getFieldValue() {
            CommonAlert.shared().showAlert(message: ToastMessages.PASSWORD_MISMATCH)
            return
        }
        
        callSubmitService()
    }
}
