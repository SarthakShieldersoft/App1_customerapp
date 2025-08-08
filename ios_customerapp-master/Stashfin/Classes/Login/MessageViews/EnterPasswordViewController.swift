//
//  EnterPasswordViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 27/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit
import Firebase
import Lottie


class EnterPasswordViewController: UIViewController {
    @IBOutlet weak var timerLbl: UILabel!
    @IBOutlet weak var resendOtpButton: UIButton!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var confirmButton: NextButtonView!
    @IBOutlet weak var textFieldFirstDigit: UITextField!
    @IBOutlet weak var textFieldSecondDigit: UITextField!
    @IBOutlet weak var textFieldFourthDigit: UITextField!
    @IBOutlet weak var textFieldThirdDigit: UITextField!
    
    private var textPopupView: CustomPopupView!
    
    var mobileNumber: String?
    var timer: Timer?
    var totalTime = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigrations()
    }
    
    deinit {
        timer?.invalidate()
        timer = nil
    }
    
    func doInitialConfigrations() {
        
        let font = CustomFont.shared().GETFONT_BOLD(25)
        textFieldFirstDigit.font = font
        textFieldSecondDigit.font = font
        textFieldThirdDigit.font = font
        textFieldFourthDigit.font = font
        
        textFieldFirstDigit.layer.borderColor = Color.DARK_RED.cgColor
        textFieldSecondDigit.layer.borderColor = Color.DARK_RED.cgColor
        textFieldThirdDigit.layer.borderColor = Color.DARK_RED.cgColor
        textFieldFourthDigit.layer.borderColor = Color.DARK_RED.cgColor
        
        textFieldFirstDigit.layer.borderWidth = 1.0
        textFieldSecondDigit.layer.borderWidth = 1.0
        textFieldThirdDigit.layer.borderWidth = 1.0
        textFieldFourthDigit.layer.borderWidth = 1.0
        
        textFieldFirstDigit.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        textFieldSecondDigit.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        textFieldThirdDigit.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        textFieldFourthDigit.addTarget(self, action: #selector(self.textFieldDidChange(textField:)), for: UIControl.Event.editingChanged)
        
        textFieldFirstDigit.setCornerRadius(radius: 20)
        textFieldSecondDigit.setCornerRadius(radius: 20)
        textFieldThirdDigit.setCornerRadius(radius: 20)
        textFieldFourthDigit.setCornerRadius(radius: 20)
        
        timerLbl.textColor = Color.LIGHT_GRAY
        timerLbl.font = CustomFont.shared().GETFONT_BOLD(20)

        titleLbl.text = "Enter the OTP sent to\nyour mobile number\n\(mobileNumber ?? "")"
        titleLbl.textColor = Color.DARK_BLUE
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(30)

        resendOtpButton.setTitle("RESEND OTP", for: .normal)
        resendOtpButton.titleLabel?.font = CustomFont.shared().GETFONT_BOLD(20)
        resendOtpButton.setTitleColor(Color.DARK_BLUE, for: .normal)
        resendOtpButton.isHidden = true
        resendOtpButton.backgroundColor = UIColor.clear
        
        confirmButton.setProperties(nextBtnTitle: "Confirm", delegate: self, isEnabled: true)
                
        startOtpTimer()
    }
    
    private func callLoginService(param: [String : String], handler: @escaping (Bool) ->Void) {
        
        var param = param
        param["device_id"]  = CommonUtils.shared().getDeviceID()
        param["source"]     = CommonUtils.shared().getSourceOS()
        param["lang"]       = Constants.LANGUAGE
        param["mode"]       = "login"
        
#if SENTINEL
        param["device_version"] = ServiceUrl.API_VERSION
        param["app_type"]       = "army"
#endif
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_2_verify_otp_btn")

                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoginModelClasses.UserModel.self) { data in
                    
                    CommonHandler.shared().handleLoginSuccessNavigation(mobileNumber: self.mobileNumber, loginData: data)
                    handler(true)
                }
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                if error.lowercased().contains("invalid stashfin customer") {
                    //SA-184
                    self.showFailurePopup()
                }
                else {
                    CommonAlert.shared().showAlert(message: error)
                }
            }
        }, noNetwork: { (error) in })
    }
    
    private func showFailurePopup() {
        if self.textPopupView == nil
        {
            let msg = "<html><body><center><p>To login to your existing Sentinel account, please download the Stashfin Sentinel App</p></center></body></html>"
            
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "Stashfin Login Failed", message: msg, delegate: self, showCloseButton: true, showHeaderImage: false, showNextButton: true, nextButtonTitle: "Continue", enableNextButton: true)
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
    private func startOtpTimer() {
        self.totalTime = CommonUtils.shared().getOTPResendTime()
        self.timerLbl.text =  "Resend in \(self.totalTime) seconds"
        self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
    }
    
    @objc func updateTimer() {
        
        if totalTime == 0 {
            resendOtpButton.isHidden = false
            timerLbl.isHidden = true
        }
        
        if totalTime != 0 {
            totalTime -= 1 // decrease counter timer
        }
        else {
            if let timer = self.timer {
                timer.invalidate()
                self.timer = nil
            }
        }
        self.timerLbl.text = "Resend in \(self.timeFormatted(self.totalTime)) seconds"
    }
    
    private func clearAllFields(){
        textFieldFirstDigit.text = ""
        textFieldSecondDigit.text = ""
        textFieldThirdDigit.text = ""
        textFieldFourthDigit.text = ""
    }
    
    func timeFormatted(_ totalSeconds: Int) -> String {
        let seconds: Int = totalSeconds % CommonUtils.shared().getOTPResendTime()
        return String(format: "%02d" , seconds)
    }
    
    @IBAction private func resendOTPButtonAction(sender : UIButton){
        Webservices.shared().callSendLoginOTP(mobileNumber: mobileNumber ?? "") { [weak self] isSuccess in
            guard let `self` = self else { return }
            if isSuccess {
                CommonAlert.shared().showAlert(message: "OTP sent successfully")
                self.clearAllFields()
                self.startOtpTimer()
                self.timerLbl.isHidden = false
                self.resendOtpButton.isHidden = true
            }
        }
    }
}

extension EnterPasswordViewController : CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        //redirect to stashfin sentinel app
        guard let url = URL(string: "https://apps.apple.com/in/app/stashfin-sentinel/id1577702221") else { return }
        UIApplication.shared.open(url)
    }
}

extension EnterPasswordViewController : UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if textField.disableDoubleSpacePeriodIssue(shouldChangeCharactersRange: range, replacementString: string) == false {
            return false
        }
        
        if let text = textField.text, let textRange = Range(range, in: text), !string.isEmpty {
            let updatedText = text.replacingCharacters(in: textRange, with: string)
            return updatedText.isNumeric && updatedText.count <= 1
        }
        
        return true
    }
    
    @objc func textFieldDidChange(textField: UITextField){
        
        if let text = textField.text {
            if text.count == 1 {
                switch textField {
                case textFieldFirstDigit:
                    textFieldSecondDigit.becomeFirstResponder()
                case textFieldSecondDigit:
                    textFieldThirdDigit.becomeFirstResponder()
                case textFieldThirdDigit:
                    textFieldFourthDigit.becomeFirstResponder()
                case textFieldFourthDigit:
                    textFieldFourthDigit.resignFirstResponder()
                default:
                    break
                }
            }
            else if text.count == 0 {
                switch textField {
                case textFieldFirstDigit:
                    textFieldFirstDigit.becomeFirstResponder()
                case textFieldSecondDigit:
                    textFieldFirstDigit.becomeFirstResponder()
                case textFieldThirdDigit:
                    textFieldSecondDigit.becomeFirstResponder()
                case textFieldFourthDigit:
                    textFieldThirdDigit.becomeFirstResponder()
                default:
                    break
                }
            }
        }
    }
}
extension EnterPasswordViewController : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        guard let firstDigit = textFieldFirstDigit.text , let secondDigit = textFieldSecondDigit.text ,let  thirdDigit = textFieldThirdDigit.text ,let fourthDigit = textFieldFourthDigit.text else {
            CommonAlert.shared().showAlert(message: "Please enter OTP")
            return
        }
        
        let accLast4Digits = firstDigit + secondDigit + thirdDigit + fourthDigit
        
        let param: [String : String] = ["phone_email"   : mobileNumber ?? "" ,
                                        "otp"           : accLast4Digits]
        
        callLoginService(param: param) { isSuccess in
            
        }
    }
    
}
