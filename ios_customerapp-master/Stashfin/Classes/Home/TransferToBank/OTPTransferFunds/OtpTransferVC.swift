//
//  OtpTransferVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 22/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol OtpTransferVCDelegate {
    func didreSendOtp()
    func didTapOnSendOtp(otp : String)
    func showPopUp(isSuccess: Bool? ,referenceID : String? , name: String? , nameSender: String?, remarks: String?, date: String? , amount: String?)
}


class OtpTransferVC: UIViewController {
    
    @IBOutlet weak var staticLbl1 : UILabel!
    @IBOutlet weak var otpTextField : UITextField!
    @IBOutlet weak var staticLbl2 : UILabel!
    @IBOutlet weak var timerCounterLbl : UILabel!
    @IBOutlet weak var nxtButton : NextButtonView!
    
    var amount : String?
    var payeeId: String?
    var remarks : String?
    var nameSender : String?
    var name : String?
    var date : String?
    var otp : String?
    var seconds = 0
    var timer = Timer()
    var isTimerRunning = false
    var delegate : OtpTransferVCDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Fund Transfer", showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: true , showNotificationIcon: false)
        }
        clearTextField()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func callSubmitOtpFortransfer(){
        
        let params : [String:Any] = ["mode": "customerPayeeTransferConfirm",
                                     "amount" : CommonUtils.shared().getValidatedString(string: amount),
                                     "payee_id" : CommonUtils.shared().getValidatedString(string: payeeId),
                                     "remark"  : CommonUtils.shared().getValidatedString(string: remarks),
                                     "otp"   : CommonUtils.shared().getValidatedString(string: otpTextField.text)]
        
        Webservices.shared().callSubmitOtpForFundTransfer(showLoader: true, params: params) { (isSuccess, referenceId) in
            if let _ = isSuccess {
                if !isSuccess! {
                    let vc = CommonUtils.shared().getSpecificVC(targetClass: BenificiaryDetailVC.self, navController: CommonHandler.shared().homeNavController) as? BenificiaryDetailVC
                    if vc != nil {
                        vc?.showPopUp()
                        CommonHandler.shared().homeNavController.popToViewController(vc!, animated: true)
                    }
                }else{
                    let vc  = CommonUtils.shared().getSpecificVC(targetClass: BenificiaryListVC.self, navController: CommonHandler.shared().homeNavController) as? BenificiaryListVC
                    if vc != nil {
                        vc?.showPopUp(isSuccess: isSuccess, referenceID: referenceId, name: self.name, nameSender:self.nameSender, remarks: self.remarks, date: self.date, amount: self.amount)
                        CommonHandler.shared().homeNavController.popToViewController(vc!, animated: true)
                    }
                }
            }
        }
    }
    
    private func clearTextField(){
        otpTextField.text = ""
    }
    
    private func doInitialConfigurations(){
        self.seconds = CommonUtils.shared().getOTPResendTime()
        staticLbl1.font = CustomFont.shared().GETFONT_BOLD(16)
        staticLbl2.font = CustomFont.shared().GETFONT_REGULAR(16)
        timerCounterLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        staticLbl1.textColor = UIColor.black
        staticLbl2.textColor = UIColor.darkGray
        timerCounterLbl.textColor = UIColor.gray
        otpTextField.addBottomBorder()
        staticLbl1.text = "Enter the OTP received on your registered Mobile Number"
        staticLbl2.text = "Enter OTP"
        nxtButton.setProperties(nextBtnTitle: "Proceed", delegate: self)
        otpTextField.keyboardType = .numberPad
        otpTextField.delegate = self
        runTimer()
    }
    
    
    func runTimer() {
        timer = Timer.scheduledTimer(timeInterval: 1, target: self,   selector: (#selector(OtpTransferVC.updateTimer)), userInfo: nil, repeats: true)
    }
    
    @objc func updateTimer() {
        seconds -= 1
        timerCounterLbl.text = "Resend OTP in \(seconds) seconds"
        if seconds == 0 {
            timer.invalidate()
            seconds = CommonUtils.shared().getOTPResendTime()
            runTimer()
//            delegate?.didreSendOtp()
        }
    }
}

extension OtpTransferVC : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        callSubmitOtpFortransfer()
    }
}

extension OtpTransferVC : UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField.disableDoubleSpacePeriodIssue(shouldChangeCharactersRange: range, replacementString: string) == false {
            return false
        }
        
        if let text = textField.text, let textRange = Range(range, in: text), !string.isEmpty {
            let updatedText = text.replacingCharacters(in: textRange, with: string)
            return updatedText.isNumeric && updatedText.count <= Constants.BANK_OTP_MAX_LENGTH
        }
        
        return true
    }
}

