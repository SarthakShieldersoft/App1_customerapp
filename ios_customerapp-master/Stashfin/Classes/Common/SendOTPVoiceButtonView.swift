//
//  SendOTPVoiceButtonView.swift
//  Stashfin
//
//  Created by Mac on 15/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol CustomOTPButtonViewDelegate {
    func sendOtpButtonAction()
    func sendVoiceOtpButtonAction()
}

class SendOTPVoiceButtonView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var otpButton: UIButton!
    @IBOutlet weak var voiceOtpButton: UIButton!
    
    private var countdownTimer: Timer!
    private var totalTime = 0
    
    private let TAG_OTP     = 1000
    private let TAG_VOICE   = 1001
    
    private var delegate: CustomOTPButtonViewDelegate?
    private var selectedButton: UIButton?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("SendOTPVoiceButtonView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(delegate: CustomOTPButtonViewDelegate) {
        self.totalTime = CommonUtils.shared().getOTPResendTime()
        otpButton.tag = TAG_OTP
        
        otpButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        otpButton.setTitleColor(Color.DARK_RED, for: .normal)
        otpButton.setTitleColor(.darkGray, for: .disabled)

        voiceOtpButton.tag = TAG_VOICE
        voiceOtpButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        voiceOtpButton.setTitleColor(Color.DARK_RED, for: .normal)
        voiceOtpButton.setTitleColor(.darkGray, for: .disabled)

        self.delegate = delegate
        setButtonEnableProperty()
    }
    
    private func setButtonDisableProperty() {
        otpButton.isEnabled = false
        voiceOtpButton.isEnabled = false
    }
    
    private func setButtonEnableProperty() {
        otpButton.setTitle("Send OTP", for: .normal)
        voiceOtpButton.setTitle("Voice OTP", for: .normal)

        otpButton.isEnabled = true
        voiceOtpButton.isEnabled = true
    }
    
    @IBAction func otpButtonAction(_ sender: Any) {
        selectedButton = otpButton
        delegate?.sendOtpButtonAction()
    }
    
    @IBAction func voiceOtpButtonAction(_ sender: Any) {
        selectedButton = voiceOtpButton
        delegate?.sendVoiceOtpButtonAction()
    }
    
    // Resend Timer
    
    func startTimer() {
        totalTime = CommonUtils.shared().getOTPResendTime()
        setButtonDisableProperty()
        
        if let timer = countdownTimer, timer.isValid {
            timer.invalidate()
        }
        countdownTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(updateTime), userInfo: nil, repeats: true)
    }
    
    func stopTimer() {
        totalTime = 0
        if let timer = countdownTimer, timer.isValid {
            timer.invalidate()
        }
        setButtonEnableProperty()
    }
    
    @objc func updateTime() {
        
        var button = selectedButton
        
        if button == nil {
            button = otpButton
        }
        
        var title = button?.titleLabel?.text
        if title?.contains("(") ?? false {
            let arr = title?.split(separator: "(")
            title = "\(arr?.first ?? "")(\(CommonUtils.shared().timeFormatted(totalTime)))"
        }
        else {
            if button?.tag == TAG_VOICE {
                title = "Resend Voice OTP (\(CommonUtils.shared().timeFormatted(totalTime)))"
            }
            else {
                title = "Resend OTP (\(CommonUtils.shared().timeFormatted(totalTime)))"
            }
        }
        
        button?.setTitle(title, for: .normal)
        
        if totalTime != 0 {
            totalTime -= 1
        }
        else {
            countdownTimer.invalidate()
            setButtonEnableProperty()
        }
    }
}
