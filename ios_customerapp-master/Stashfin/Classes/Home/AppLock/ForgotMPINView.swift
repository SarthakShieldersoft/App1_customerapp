//
//  ForgotMPINView.swift
//  Stashfin
//
//  Created by Mac New on 26/07/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


public typealias onDismissCallback = (_ isSuccess: Bool?) -> () // Cancel dismiss will send bool as nil

public struct FMPINOptions { // The structure used to display the view
    public var onDismiss: onDismissCallback?
    public init() {}
}

class ForgotMPINView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var mobileNumberView: MobileSendOTPView!
    @IBOutlet weak var mobileNumberViewHeight: NSLayoutConstraint!
    @IBOutlet weak var otpView: CustomTextFieldView!
    @IBOutlet weak var otpViewHeight: NSLayoutConstraint!
    @IBOutlet weak var staticLavel1: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var onDismiss: onDismissCallback?
    
    
    func setProperties(width: CGFloat, height: CGFloat, config: FMPINOptions? = nil) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        self.onDismiss = config?.onDismiss
        
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        staticLavel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        staticLavel1.text = "Please verify your mobile number to change M-PIN"
        
        mobileNumberView.setProperties(delegate: self, enabled: false)
        mobileNumberView.setFieldValue(text: CommonUtils.shared().getValidatedString(string: StoredData.shared().getPhoneNumber()))
        
        otpView.setProperties(placeHolder: "Enter OTP", type: .OTP)
        
        showOTPField()
    }
    
    private func showOTPField(show: Bool = false) {
        otpView.setFieldValue()
        otpViewHeight.constant = show ? 90 : 0
        self.buttonView.setProperties(nextBtnTitle: show ? "Verify" : "Send OTP", delegate: self, tag: show ? 100 : 101)
    }
    
    func showPopup() {
        
        self.alpha = 1
        popupView.alpha = 0
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func hidePopup() {
        self.alpha = 0
        otpView.hideKeyboard()
    }
}

extension ForgotMPINView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if tag == 100 {
            //Submit Action
            if otpView.getFieldValue().count != Constants.OTP_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_OTP)
                return
            }
            
            callVerifyOTPService()
        }
        else if tag == 101 {
            //Get OTP Action
            callSendOTPService(isResend: false)
        }
    }
}

extension ForgotMPINView: MobileSendOTPViewDelegate {
    func sendVoiceOtp() {
        callVoiceOTPService()
    }
    
    func sendOtp() {
        callSendOTPService(isResend: true)
    }
    
    func onMobileChangeResetFields() {
    }
}

// MARK: - Services

extension ForgotMPINView {
    private func callSendOTPService(isResend: Bool) {
        
        var param: [String : String] = ["mode"              : "generate_otp",
                                        "resend_otp_flag"   : isResend ? "1" : "0",
                                        "phone"             : mobileNumberView.getFieldValue()]
        
#if SENTINEL
        param["app_type"] = "army"
#endif

        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                
                if let message = dictionary["message"] as? String {
                    CommonAlert.shared().showAlert(message: message)
                }
                
                if let showVoiceOtp = dictionary["show_voice_otp"] as? Bool {
                    self.mobileNumberView.setVoiceOtpButton(hide: !showVoiceOtp)
                }
                
                self.mobileNumberViewHeight.constant = 125
                self.mobileNumberView.showResendOtpView()
                self.showOTPField(show: true)
                self.mobileNumberView.startTimer()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func callVoiceOTPService() {
        
        let param = ["mode"             : "send_voice_otp",
                     "is_registered"    : "1",
                     "voice_otp_type"   : "login",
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
    
    private func callVerifyOTPService() {
        
        let param: [String : String] = ["phone"     : mobileNumberView.getFieldValue(),
                                        "otp"       : otpView.getFieldValue(),
                                        "device_id" : CommonUtils.shared().getDeviceID(),
                                        "source"    : CommonUtils.shared().getSourceOS(),
                                        "lang"      : Constants.LANGUAGE,
                                        "mode"      : "login"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["message"] as? String, status.lowercased().contains("success") {
                    self.hidePopup()
                    self.onDismiss?(true)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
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
