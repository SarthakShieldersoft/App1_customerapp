//
//  BenificiaryDetailVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 21/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class BenificiaryDetailVC: UIViewController {
    
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var nameLbl : UILabel!
    @IBOutlet weak var accountNumber : UILabel!
    @IBOutlet weak var ifscCode : UILabel!
    @IBOutlet weak var button : UIButton!
    @IBOutlet weak var cardDescriptionLbl : UILabel!
    @IBOutlet weak var cardValue : UILabel!
    @IBOutlet weak var errorDescriptionLbl : UILabel!
    @IBOutlet weak var amountView : CustomTextFieldView!
    @IBOutlet weak var remarksView : CustomTextFieldView!
    @IBOutlet weak var nxtButton : NextButtonView!
    
    var payeeId : String?
    var benificiaryPopUp : BenificiaryPreviewPopUp!
    var benificiaryData : BenificiaryModel?
    var textPopupView : CustomPopupView!
    var transactionSuccessPopUp : TransactionSuccessPopUp!
    var vc : OtpTransferVC?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Fund Transfer", showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: true , showNotificationIcon: false)
        }
        cardValue.text = "\(StoredData.shared().balanceOnCard ?? 0)".formatCurrency
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func callGetOtpForTransfer(){
        
        var params : [String:Any] = ["mode":"customerPayeeTransferRequest",
                                     "amount"  : amountView.getFieldValue(),
                                     "payee_id": CommonUtils.shared().getValidatedString(string: benificiaryData?.id)]
        
        if !remarksView.getFieldValue().isEmpty {
            params["remark"] = remarksView.getFieldValue()
        }
        
        Webservices.shared().serviceGetOTPForFundTransfer(showLoader: true, params: params) {[weak self] isSuccess in
            self?.benificiaryPopUp.removeFromSuperview()
            let date = Date()
            let currentDateStr = date.getFormatedDateString(outputFormat: Constants.DATE_FORMAT_VIEW)
            self?.vc?.amount  = self?.amountView.getFieldValue()
            self?.vc?.payeeId = self?.benificiaryData?.id
            self?.vc?.remarks = self?.remarksView.getFieldValue()
            self?.vc?.date = currentDateStr
            self?.vc?.name = self?.benificiaryData?.benificiary_name
            self?.vc?.nameSender = StoredData.shared().loginDataModel?.customer_name
            CommonHandler.shared().homeNavController.pushViewController(self!.vc!,animated:true)
        }
    }
    
    private func doInitialConfigurations(){
        amountView.setProperties(type:.Number, setTextFieldViewProperties: false)
        amountView.setCurrencyLabel()
        remarksView.setProperties(setTextFieldViewProperties:false)
        nxtButton.setProperties(nextBtnTitle: "Transfer Funds", delegate: self)
        amountView.setFieldTitle(title: "Amount")
        remarksView.setFieldTitle(title: "Remarks(Optional)")
        button.setCornerRadius(radius: 30)
        button.backgroundColor = UIColor(red: 51.0/255.0, green: 63.0/255.0, blue: 153.0/255.0, alpha: 1)
        let firstLetter = benificiaryData?.benificiary_name?.firstLetter()
        button.setTitle( firstLetter ,for: .normal)
        button.setTitleColor( UIColor.white , for: .normal)
        errorDescriptionLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        errorDescriptionLbl.textColor = Color.DARK_RED
        nameLbl.font = CustomFont.shared().GETFONT_BOLD(16)
        accountNumber.font = CustomFont.shared().GETFONT_REGULAR(16)
        ifscCode.font = CustomFont.shared().GETFONT_REGULAR(16)
        titleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        cardDescriptionLbl.font = CustomFont.shared().GETFONT_BOLD(14)
        cardValue.font = CustomFont.shared().GETFONT_BOLD(14)
        cardValue.textColor = UIColor.black
        cardDescriptionLbl.textColor = UIColor.black
        nameLbl.text = benificiaryData?.benificiary_name
        accountNumber.text = "Account No : \(CommonUtils.shared().getValidatedString(string: benificiaryData?.account_number))"
        ifscCode.text = "IFSC Code : \(CommonUtils.shared().getValidatedString(string: benificiaryData?.ifsc_code))"
        titleLbl.text = "Transfer to"
        cardDescriptionLbl.text = "Stashfin Credit Line Card"
        cardValue.text = "\(StoredData.shared().balanceOnCard ?? 0)".formatCurrency
    }
    
    func showPopUp(){
        self.textPopupView = .fromNib()
        self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.textPopupView.setProperties(title: "Transaction Failed", message: "" , delegate: self, showCloseButton: true, showHeaderImage: true,headerImage: "errorAlert" ,showNextButton: true, nextButtonTitle: "Try Again", enableNextButton: true, enableDismissOnTouch: true, tag: 1000)
        self.view.addSubview(self.textPopupView)
        self.textPopupView.showPopup()
    }
}

extension BenificiaryDetailVC : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        let cardBalanceDouble = StoredData.shared().balanceOnCard
        let amountEntered = Double(amountView.getFieldValue())
        
        if  amountView.getFieldValue().isEmpty{
            errorDescriptionLbl.text = ToastMessages.ENTER_AMOUNT
            return
        }
        else if cardBalanceDouble == nil {
            errorDescriptionLbl.text = ToastMessages.ENTER_CARD_BALANCE
            return
        }
        else if (cardBalanceDouble ?? 0) < 1.0 {
            errorDescriptionLbl.text = ToastMessages.ENTER_BALANCE
            return
        }
        else if (amountEntered ?? 0) < 1.0 {
            errorDescriptionLbl.text = ToastMessages.INVALID_AMOUNT
            return
        }
        else if  (cardBalanceDouble ?? 0) < (amountEntered ?? 0) {
            errorDescriptionLbl.text = ToastMessages.ENTER_VALID_AMOUNT
            return
        }else{
            let date = Date()
            let currentDateStr = date.getFormatedDateString(outputFormat: Constants.DATE_FORMAT_VIEW)
            self.benificiaryPopUp = .fromNib()
            self.benificiaryPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
            self.benificiaryPopUp.setData(name: benificiaryData?.benificiary_name , amount: amountView.getFieldValue(), remarks: remarksView.getFieldValue(), date: currentDateStr)
            self.view.addSubview(self.benificiaryPopUp)
            self.benificiaryPopUp.showPopup()
        }
    }
}

extension BenificiaryDetailVC : BenificiaryPreviewPopUpDelegate {
    func didTapOnDoneButton(tag: Int) {
        benificiaryPopUp.removeFromSuperview()
        callGetOtpForTransfer()
    }
    
    func didTapOnCloseButton(tag: Int) {
        benificiaryPopUp.removeFromSuperview()
    }
}

extension BenificiaryDetailVC : CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        textPopupView.removeFromSuperview()
        callGetOtpForTransfer()
    }
}


