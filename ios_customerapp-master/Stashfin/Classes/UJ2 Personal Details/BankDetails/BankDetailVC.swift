//
//  BankDetailVC.swift
//  Stashfin
//
//  Created by Mac on 20/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class BankDetailVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var accountNoView: CustomTextFieldView!
    @IBOutlet weak var confirmAccountNoView: CustomTextFieldView!
    @IBOutlet weak var ifscCodeView: CustomTextFieldView!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var textPopupView : CustomPopupView!
    private var TAG_ACC_NUMBER = 1000
    
    private var isFromJourney = true
    private var updateBankAccount = false

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.ADD_BANK_ACCOUNT.rawValue
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "", showBack: self.updateBankAccount, showRightMenu: true, isTransparentHeader: true)
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(fromJourney: Bool, updateBankAccount: Bool) {
        self.isFromJourney = fromJourney
        self.updateBankAccount = updateBankAccount
    }

    private func setupView() {
        
#if SENTINEL
        let attributedtext1 = NSMutableAttributedString(string: "Enter Your\nSalary Account Details\n\n", attributes: [.font: CustomFont.shared().GETFONT_BOLD(30), .foregroundColor: Color.DARK_BLUE])
        accountNoView.setProperties(placeHolder: "Salary a/c number", type: .Password, delegate: self, tag: TAG_ACC_NUMBER, showLeftIcon: true, leftIcon: "account_number")

        confirmAccountNoView.setProperties(placeHolder: "Re-enter a/c number", type: .Number, delegate: self, tag: TAG_ACC_NUMBER, showLeftIcon: true, leftIcon: "account_number")
        
#elseif STASHFIN
        let attributedtext1 = NSMutableAttributedString(string: "Where can we transfer\nfunds?\n\n", attributes: [.font: CustomFont.shared().GETFONT_BOLD(30), .foregroundColor: Color.DARK_BLUE])
        let attributedtext2 = NSMutableAttributedString(string: "Enter Your\nBank Account Details\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(30), .foregroundColor: Color.DARK_BLUE])
        attributedtext1.append(attributedtext2)
        
        accountNoView.setProperties(placeHolder: "Bank Account no", type: .Password, delegate: self, tag: TAG_ACC_NUMBER, showLeftIcon: true, leftIcon: "account_number")

        confirmAccountNoView.setProperties(placeHolder: "Re-enter your Account no", type: .Number, delegate: self, tag: TAG_ACC_NUMBER, showLeftIcon: true, leftIcon: "account_number")

#endif
        
        headingLabel.attributedText = attributedtext1
        
        accountNoView.setKeyboardType(type: .numberPad)
        accountNoView.getField().enableCopyPasteFlag(enable: false)

        confirmAccountNoView.getField().enableCopyPasteFlag(enable: false)

        ifscCodeView.setProperties(placeHolder: "IFSC Code", type: .IFSC, showLeftIcon: true, leftIcon: "e_nach")

        buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .bank_account_details)
    }
    
    private func validateIFSC() {
        Webservices.shared().checkIFSCCode(code: ifscCodeView.getFieldValue(), success: { (header, responseObj) in
            
            /*
             {"BRANCH":"Noida - Sector 61 ","CENTRE":"NOIDA","DISTRICT":"GAUTAM BUDDHA NAGAR","STATE":"UTTAR PRADESH","ADDRESS":"Supertech Shopprix,134B, Sector-61, Noida , U.P. 201307 ","CONTACT":"","UPI":true,"RTGS":true,"CITY":"NOIDA","NEFT":true,"IMPS":true,"MICR":"","BANK":"ICICI Bank","BANKCODE":"ICIC","IFSC":"ICIC0000253"}
             */
            
            if let dictionary = responseObj as? [String : Any]
            {
                if let bank = dictionary["BANK"] as? String, let address = dictionary["ADDRESS"] as? String
                {
                    self.showBankConfirmationPopup(bank: bank, address: address, ifscCode: self.ifscCodeView.getFieldValue(), accountNo: self.accountNoView.getFieldValue())
                }
            }
            
        }, failure: { (error) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        })
    }
    
    private func showBankConfirmationPopup(bank: String, address: String, ifscCode: String, accountNo: String) {
        
        let font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        
        let msg = """
    <html>
        <head>
            <style>
                th, td {
                    padding: 5px;
                }
                th {
                    text-align: left;
                }
            </style>
        </head>
        <body>
                <table style="width:100%; font-family: \(font.familyName); font-size: \(font.pointSize)">
                    <tr>
                        <th><b>Bank Name :</b></th>
                        <td style="color:#a1a1a1">\(bank)</td>
                    </tr>
                    <tr>
                        <th><b>Account No :</b></th>
                        <td style=\"color:#a1a1a1\">\(accountNo)</td>
                    </tr>
                    <tr>
                        <th><b>IFSC Code :</b></th>
                        <td style="color:#a1a1a1">\(ifscCode)</td>
                    </tr>
                    <tr>
                        <th colspan="2"><b>Branch Address</b></th>
                    </tr>
                    <tr>
                        <td colspan="2" style="color:#a1a1a1">\(address)</td>
                    </tr>
                </table>
        </body>
    </html>
"""
        let cardPopup: CardPopupView = .fromNib()
        cardPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        cardPopup.setProperties(title: "", message: msg, delegate: self, showCloseButton: true, showNextButton: true, nextButtonTitle: "Confirm")
        self.view.addSubview(cardPopup)
        cardPopup.showPopup()
    }
    
    private func showPopUp(){
        self.textPopupView = .fromNib()
        self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.textPopupView.setProperties(title: "Alert!", message: "Please use a different bank account" , delegate: self, showCloseButton: true, showHeaderImage: true,headerImage: "errorAlert" ,showNextButton: true, nextButtonTitle: "Change Bank Details", enableNextButton: true, enableDismissOnTouch: true, tag: 1000)
        self.textPopupView.setAlignmentForMessageText(alignment: .center)
        self.view.addSubview(self.textPopupView)
        self.textPopupView.showPopup()
    }
}

extension BankDetailVC: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_ACC_NUMBER {
            return text.isNumeric && text.count <= 18
        }
        
        return true
    }
}

extension BankDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if accountNoView.getFieldValue().count < 8 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ACCOUNT_NO_MIN_CHARS)
        }
        else if CommonUtils.shared().getValidatedString(string: accountNoView.getFieldValue()) != CommonUtils.shared().getValidatedString(string: confirmAccountNoView.getFieldValue()) {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CONF_ACCOUNT_NOT_MATCH)
        }
        else if CommonUtils.shared().getValidatedString(string: ifscCodeView.getFieldValue()).isEmpty || CommonUtils.shared().getValidatedString(string: ifscCodeView.getFieldValue()).count != 11 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_IFSC_CODE)
        }
        else if ifscCodeView.getFieldValue().contains("PYTM") {
            showPopUp()
        }
        else {
            validateIFSC()
        }
    }
}

extension BankDetailVC : CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        textPopupView.removeFromSuperview()
    }
}

extension BankDetailVC : CardPopupDelegate {
    func cardNextButtonAction(tag: Int) {
        let metaData: [String : Any] = ["ifsc_code"         : ifscCodeView.getCopyPasteFlag(),
                                        "account_no"        : accountNoView.getCopyPasteFlag(),
                                        "conf_account_no"   : confirmAccountNoView.getCopyPasteFlag()]
        
        Webservices.shared().submitBankDetails(ifscCode: ifscCodeView.getFieldValue(), accountNo: accountNoView.getFieldValue(), isNew: self.updateBankAccount, metaData: metaData, source: "manual_entry") { responseObject in
            
            if let dictionary = responseObject as? [String : Any] {
                if self.updateBankAccount {
                    if let page = dictionary["landing_page_bank"] as? String {
                        CommonHandler.shared().navigateToScreen(id: page, response: dictionary, fromJourney: self.isFromJourney, updateBankAccount: self.updateBankAccount, bankUpdateStatus: dictionary["bank_update_status"] as? String)
                        
                        CommonUtils.shared().removeVCsFromNavigationStack(fromTargetClass: BankDetailVC.self)
                    }
                    
                    if !self.isFromJourney {
                        if let vc = CommonUtils.shared().getSpecificVC(targetClass: ProfileVC.self, navController: CommonHandler.shared().currentNavController) as? ProfileVC {
                            vc.getProfileDetails()
                        }
                    }
                }
                else {
                    //Update Bank Account Menu option should be updated as per login data
                    Webservices.shared().fetchLoginData(showLoader: false, allowOfflineAlert: false) { isSuccess in }
                    
                    if let page = dictionary["landing_page"] as? String {
                        CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                    }
                }
            }
        }
    }
}
