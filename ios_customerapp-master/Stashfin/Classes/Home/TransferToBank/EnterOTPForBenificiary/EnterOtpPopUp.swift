//
//  EnterOtpPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol EnterOtpPopUpDelegate  {
    func didTapOnCloseButton(tag : Int)
    func didreSendOtp()
}

class EnterOtpPopUp: UIView {

    @IBOutlet weak var headerImgView : UIImageView!
    @IBOutlet weak var staticLbl1    : UILabel!
    @IBOutlet weak var otpTextField  : UITextField!
    @IBOutlet weak var otpTimerLbl   : UILabel!
    @IBOutlet weak var nxtButton     : NextButtonView!
    @IBOutlet weak var popUpView     : UIView!
    var delegate : EnterOtpPopUpDelegate?
    var seconds = 0
    var timer = Timer()
    var isTimerRunning = false
    var payeeID : String?
    
    override func layoutSubviews() {
        super.layoutSubviews()
        popUpView.round(corners: [.topLeft,.topRight], cornerRadius: 30)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat , delegate : EnterOtpPopUpDelegate? , payeeID: String) {
        self.seconds = CommonUtils.shared().getOTPResendTime()
        self.payeeID = payeeID
        otpTextField.delegate = self
        self.delegate =  delegate
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        staticLbl1.font = CustomFont.shared().GETFONT_REGULAR(16)
        otpTimerLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        otpTimerLbl.textColor = UIColor.gray
        otpTextField.keyboardType = .phonePad
        otpTextField.isSecureTextEntry = true
        nxtButton.setProperties(nextBtnTitle: "Confirm", delegate : self)
        staticLbl1.text = "Enter the OTP received on your registered Mobile Number"
        runTimer()
        otpTextField.addBottomBorder()
    }
    
    private func callSubmitPayeeOTP(success :@escaping(_ isSuccess : Bool) ->  Void){
        
        let params: [String:Any] = ["mode":"submitPayeeOtp",
                                    "otp":otpTextField.text ?? "0123",
                                    "payee_id":payeeID ?? "0"]
        Webservices.shared().serviceSubmitOTPForAddBenificiary(showLoader: true, params: params) { isSuccess in
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "BenificiaryListVC", storyboardName: Storyboard.HOME)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
    
    func runTimer() {
         timer = Timer.scheduledTimer(timeInterval: 1, target: self,   selector: (#selector(EnterOtpPopUp.updateTimer)), userInfo: nil, repeats: true)
    }
    
    @objc func updateTimer() {
        seconds -= 1
        otpTimerLbl.text = "Resend OTP in \(seconds) seconds"
        if seconds == 0 {
            timer.invalidate()
            seconds = CommonUtils.shared().getOTPResendTime()
            runTimer()
//            delegate?.didreSendOtp()
        }
    }

    func showPopup() {
        self.alpha = 1
        popUpView.alpha = 0
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
        
    @IBAction private func BgButtonAction(sender : UIButton){
        delegate?.didTapOnCloseButton(tag: sender.tag)
    }
    
    @IBAction private func crossButtonAction(sender : UIButton){
        delegate?.didTapOnCloseButton(tag: sender.tag)
    }

}
extension EnterOtpPopUp : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        callSubmitPayeeOTP { isSuccess in
            
        }
    }
}

extension EnterOtpPopUp :  UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField.disableDoubleSpacePeriodIssue(shouldChangeCharactersRange: range, replacementString: string) == false {
            return false
        }
        
        if let text = textField.text, let textRange = Range(range, in: text), !string.isEmpty {
            let updatedText = text.replacingCharacters(in: textRange, with: string)
            return updatedText.isNumeric && updatedText.count <= Constants.OTP_LENGTH
        }
        
        return true
    }
}
