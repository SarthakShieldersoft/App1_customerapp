//
//  AddBenificiaryVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class AddBenificiaryVC: UIViewController {
    
    @IBOutlet weak  var nameView : CustomTextFieldView!
    @IBOutlet weak  var accountNumber : CustomTextFieldView!
    @IBOutlet weak  var reAccountNum : CustomTextFieldView!
    @IBOutlet weak  var ifscCodeView : CustomTextFieldView!
    @IBOutlet weak  var accountTypeLovList : LOVFieldView!
    @IBOutlet weak  var nxtButton : NextButtonView!
    var selectedLovItem : DropDown?
    var dropDownArr = [DropDown]()
    let item1 =  DropDown(code: "Salary", name: "Salary")
    let item2 = DropDown(code: "Current", name: "Current")
    let item3 = DropDown(code: "Savings", name: "Savings")

    var enterOtpPopUp : EnterOtpPopUp!
    var tagAccount = 1000
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Add Benificiary", showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: true , showNotificationIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    
    private func doInitialConfigurations(){
        dropDownArr.append(item1)
        dropDownArr.append(item2)
        dropDownArr.append(item3)
        nameView.setProperties(setTextFieldViewProperties: false)
        accountNumber.setProperties(type: .Password, setTextFieldViewProperties: false)
        accountNumber.setKeyboardType(type: .numberPad)
        reAccountNum.setProperties(type: .Number, setTextFieldViewProperties: false)
        ifscCodeView.setProperties(delegate: self, setTextFieldViewProperties: false)
        accountTypeLovList.setLOVProperties(lovListTitle: "Account Type", tag: tagAccount , delegate: self, optionArray: dropDownArr, setMainViewProperties: false)
        nxtButton.setProperties(nextBtnTitle: "Proceed", delegate: self)
        nameView.setFieldTitle(title: "Benificiary Name")
        accountNumber.setFieldTitle(title: "Account Number")
        reAccountNum.setFieldTitle(title: "Re-enter Account Number")
        ifscCodeView.setFieldTitle(title: "IFSC Code")
    }
    
    private func validateIFSC() {
        Webservices.shared().checkIFSCCode(code: ifscCodeView.getFieldValue(), success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any]
            {
                if let branch = dictionary["BRANCH"] as? String, let bank = dictionary["BANK"] as? String
                {
                    let message = "\nBank Name: \(bank)\nBranch: \(branch)\nAccount Number: \(self.accountNumber.getFieldValue())\nIFSC: \(self.ifscCodeView.getFieldValue()) "
                    
                    CommonAlert.shared().showAlert(title: "Bank Details!", message: message, okTitle: "Confirm", cancelTitle: "Cancel", okAction: { action in
                        self.callAddBenificiary(showLoader: true)
                    }, cancelAction: { action in })
                }
            }
            
        }, failure: { (error) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        })
    }
    
    private func callAddBenificiary(showLoader : Bool){

        let params : [String : Any]  = ["mode" : "addCustomerPayee",
                                        "account_no"    : accountNumber.getFieldValue(),
                                        "ifsc_code"     : ifscCodeView.getFieldValue(),
                                        "account_type"  : CommonUtils.shared().getValidatedString(string: selectedLovItem?.name),
                                        "benificiary_name" : nameView.getFieldValue()]
        
        Webservices.shared().serviceAddBenificiary(params: params ,showLoder: showLoader) { payeeID in
            if let payeeId = payeeID {
                self.addEnterOTPView(payeeID: payeeId)
            }else{
               return
            }
        }
    }
    
    private func addEnterOTPView(payeeID:String){
        self.enterOtpPopUp = .fromNib()
        enterOtpPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, payeeID: payeeID)
        self.view.addSubview(self.enterOtpPopUp)
        self.enterOtpPopUp.showPopup()
    }
}

extension AddBenificiaryVC : SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLovItem = selectedObj
    }
}

extension AddBenificiaryVC : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if  nameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_FIELD_EMPTY)
        }
        else if accountNumber.getFieldValue().count < 8 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ACCOUNT_NO_MIN_CHARS)
        }
        else if CommonUtils.shared().getValidatedString(string: accountNumber.getFieldValue()) != CommonUtils.shared().getValidatedString(string: reAccountNum.getFieldValue()){
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CONF_ACCOUNT_NOT_MATCH)
        }
        else if CommonUtils.shared().getValidatedString(string: ifscCodeView.getFieldValue()).isEmpty || CommonUtils.shared().getValidatedString(string: ifscCodeView.getFieldValue()).count != 11 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_IFSC_CODE)
        }
        else if selectedLovItem == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ACC_TYPE)
        }
        else {
            validateIFSC()
        }
    }
}

extension AddBenificiaryVC : EnterOtpPopUpDelegate {
    func didreSendOtp() {
        callAddBenificiary(showLoader: false)
    }
    
    func didTapOnCloseButton(tag: Int) {
        enterOtpPopUp.removeFromSuperview()
    }
}

extension AddBenificiaryVC : CustomTFViewDelegate {
    func validateFields() {

    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        return text.count <= 11
    }
}
