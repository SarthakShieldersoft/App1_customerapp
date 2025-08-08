//
//  MobileSendOTPView.swift
//  Stashfin
//
//  Created by Mac on 16/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol MobileSendOTPViewDelegate {
    func sendVoiceOtp()
    func sendOtp()
    func onMobileChangeResetFields()
}

class MobileSendOTPView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var mobileNumberView: CustomTextFieldView!
    @IBOutlet weak var sendOtpView: SendOTPVoiceButtonView!
    
    private var countdownTimer: Timer!
    private var totalTime = 0
    private var delegate: MobileSendOTPViewDelegate?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("MobileSendOTPView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(showOtp: Bool = false, delegate: MobileSendOTPViewDelegate? = nil, placeHolder: String = "Enter Mobile Number", type: FieldType = .Mobile, enabled: Bool = true) {
        self.delegate = delegate
        self.totalTime = CommonUtils.shared().getOTPResendTime()
        
        mobileNumberView.setProperties(placeHolder: placeHolder, type: type, delegate: self, enabled: enabled)
        sendOtpView.isHidden = !showOtp
        sendOtpView.setProperties(delegate: self)
    }
    
    func showResendOtpView(hide: Bool = false) {
        sendOtpView.isHidden = hide
    }
    
    func setVoiceOtpButton(hide: Bool = false) {
        sendOtpView.voiceOtpButton.isHidden = hide
    }
    
    func getFieldValue() -> String {
        return mobileNumberView.getFieldValue()
    }
    
    func setFieldValue(text: String = "") {
        mobileNumberView.setFieldValue(text: text)
    }
    
    func startTimer() {
        sendOtpView.startTimer()
    }
    
    func stopTimer() {
        sendOtpView.stopTimer()
    }
    
    private func validateFields() -> Bool {
        
        if mobileNumberView.textFieldType == .OTP || mobileNumberView.textFieldType == .OTP_BANK{
            return true
        }
        else {
            if !mobileNumberView.getFieldValue().isValidPhone {
                CommonAlert.shared().showAlert(message: "Please enter valid mobile number")
                return false
            }
        }
        return true
    }
}

extension MobileSendOTPView: CustomTFViewDelegate {
    func validateFields() {
        delegate?.onMobileChangeResetFields()
    }
}

extension MobileSendOTPView: CustomOTPButtonViewDelegate {
    func sendVoiceOtpButtonAction() {
        if validateFields() {
            mobileNumberView.hideKeyboard()
            delegate?.sendVoiceOtp()
        }
    }
    
    func sendOtpButtonAction() {
        if validateFields() {
            mobileNumberView.hideKeyboard()
            delegate?.sendOtp()
        }
    }
}

