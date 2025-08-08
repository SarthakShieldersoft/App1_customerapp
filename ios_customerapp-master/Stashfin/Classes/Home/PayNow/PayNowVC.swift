//
//  PayNowVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 11/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class PayMentKeyValueModel {
    let key: String?
    let value: String?
    let showSeparator: Bool?
    
    init(key: String?, value: String?, showSeparator: Bool?) {
        self.key = key
        self.value = value
        self.showSeparator = showSeparator
    }
}
class PayNowVC: UIViewController {
    
    @IBOutlet weak var scrollViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var redeemView: UIView!
    @IBOutlet weak var redeemLbl: UILabel!
    @IBOutlet weak var redeemCheckBox: UIButton!
    @IBOutlet weak var waiverView: PayNowWaiverView!
    @IBOutlet weak var upiBtnHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var raiseConcernBtn: UIButton!
    @IBOutlet weak var sendViaNeftBtn: UIButton!
    @IBOutlet weak var upiBtn: UIButton!
    @IBOutlet weak var forecloseBtn: UIButton!
    @IBOutlet weak var makePaymentBtn: NextButtonView!
    @IBOutlet weak var earnStashcashLbl: UILabel!
    @IBOutlet weak var paymentCodeTextFieldView: LOVTextFieldView!
    @IBOutlet weak var paymentCodeLbl: UILabel!
    @IBOutlet weak var paymentCodeCheckBoxBtn: UIButton!
    @IBOutlet weak var noDataLabel: UILabel!
    @IBOutlet weak var bgScrollView: UIScrollView!
    @IBOutlet weak var emiOrBillLbl: UILabel!
    @IBOutlet weak var overdueTopLbl: UILabel!
    @IBOutlet weak var billCardView: CustomEMIBillView!
    @IBOutlet weak var emiCardView: CustomEMIBillView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var overdueCardView: CustomEMIBillView!
    
    private var data: PayNowModelClass?
    private var isSelectedEMI = true
    private var isSelectedBill = true
    private var waiverAmt: Double = 0
    private var redeemReferAmt: Int = 0
    private var closePopupView: ForecloserPopupView!
    private var makeForeclose = false
    private var totalPayableAmount: Double = 0
    
    private var showMenu = false
    private var isFromLoyalty = false
    private var urlType: URLType = .BILL_EMI
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if !isFromLoyalty {
            if let header = CommonHandler.shared().headerHomeView {
                header.setTitleWith(showBack: !self.showMenu, showMenu: self.showMenu, showRightMenu: true, showNotificationIcon: true, showReferIcon: false, isTransparentHeader: true)
            }
        } else {
            scrollViewTopConstraint.constant = 0
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if !isFromLoyalty {
            if let header = CommonHandler.shared().headerHomeView {
                header.isHidden = true
            }
        }
    }
    
    override func viewDidLoad() {
        setProperties()
        showNoData(show: true)
        fetchApiDetails()
    }
    
    func setData(isFromLoyalty: Bool = false, urlType: URLType = .BILL_EMI, showMenu: Bool = false) {
        self.isFromLoyalty = isFromLoyalty
        self.urlType = urlType
        self.showMenu = showMenu
    }
    
    private func setProperties(){
        overdueTopLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        emiOrBillLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Data Found"
        
        let attributedText = NSAttributedString(string: "I have payment code", attributes: [.underlineStyle: NSUnderlineStyle.single.rawValue, .font: CustomFont.shared().GETFONT_REGULAR(14)])
        paymentCodeLbl.attributedText = attributedText
        
        paymentCodeCheckBoxBtn.setCheckboxProperties()
        paymentCodeTextFieldView.setProperties(paymentType: PaymentType.PaymentCode, keyBoardType: .default)
        paymentCodeTextFieldView.isHidden = true
        
#if STASHFIN
        earnStashcashLbl.text = "Pay your EMI today to earn up to \(Int(Double(FirebaseRemoteConfigManager.sharedInstance.double(forKey: .emi_cashback)).rounded())) Stashcash. T&Cs Apply."
        earnStashcashLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
#endif
        
        redeemCheckBox.setCheckboxProperties()
        redeemLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        makePaymentBtn.setProperties(nextBtnTitle: "Make Payment", delegate: self)
    }
    
    private func setCard(data: PayNowModelClass){
        var showEMI = false
        var showBill = false
        var showOverdue = false
        var showWaiver = false
        
        if let overdue = data.overdue, Double(overdue.get()) ?? 0 > 0 {
            overdueCardView.setProperties(type: PaymentType.TotalOverDue, data: data, delegate: self)
            showOverdue = !showOverdue
        }
        if calculateEMIMainCardAmount() > 0 {
            emiCardView.setProperties(type: showOverdue ? PaymentType.EMIAndOverdue : PaymentType.EMIAmount, data: data, delegate: self)
            showEMI = !showEMI
        }
        if !showOverdue && !showEMI && getSumNewCharges() > 0 {
            //Only Charges Case
            emiCardView.setProperties(type: PaymentType.OnlyCharges, data: data, delegate: self)
            showEMI = !showEMI
        }
        if let bill = data.bills, !bill.isEmpty {
            billCardView.setProperties(type: PaymentType.BillAmount, data: data, delegate: self)
            showBill = !showBill
        }
        if let waiverAmt = data.waiver_amount, let waiverAmtDouble = Double(waiverAmt.get()), waiverAmtDouble > 0, let waiverTimer = data.waiver_timer, let timer = Double(waiverTimer.get()) {
            waiverView.setProperties(amount: waiverAmtDouble, timer: timer, delegate: self)
            showWaiver = !showWaiver
        }
        
        redeemView.isHidden = true
#if STASHFIN
        setupRedeem(emiAmount: emiCardView.FinalAmount())
#endif
        
        showEMIOrBill(showEMI: showEMI, showBill: showBill, showOverDue: showOverdue, showWaiver: showWaiver)
    }
    
    private func showEMIOrBill(showEMI: Bool, showBill: Bool, showOverDue: Bool, showWaiver: Bool) {
        
        if !showEMI && !showBill && !showOverDue {
            return
        }
        
        showNoData(show: false)
        
        if showOverDue {
            overdueTopLbl.text = "Pay EMI & Bill today and avoid Charges!"
        }
        
        if showEMI && showBill {
            emiOrBillLbl.text = "Bill and EMIs -----------------------------------------------------------"
        }
        else if showEMI {
            emiOrBillLbl.text = "EMIs ----------------------------------------------------------------"
            emiCardView.hideCheckBoxBtn(hide: !showOverDue)
        }
        else if showBill {
            emiOrBillLbl.text = "Bill ----------------------------------------------------------------"
            billCardView.hideCheckBoxBtn(hide: !showOverDue)
        }
        
        emiCardView.isHidden = !showEMI
        billCardView.isHidden = !showBill
        overdueCardView.isHidden = !showOverDue
        waiverView.isHidden = !showWaiver
    }
    
    private func fetchApiDetails(){
        let param = ["mode" : "emiPaymentNew"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: PayNowModelClass.self) { data in
                    self.data = data
                    setCard(data: data)             //remove data from param
                    setOtherPayments(data: data)
                }
            }
            else {
                self.noDataLabel.isHidden = false
                self.bgScrollView.isHidden = true
            }
            
        }, failure: { (error, responseObj) in
            
            CommonHandler.shared().handleLOCErrors(responseObj: responseObj, bgView: self.view)
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    //EMI Utility Func
    private func calculateEMIMainCardAmount() -> Double {
        if let overdue = data?.overdue, Double(overdue.get()) ?? 0 > 0 {
            return data?.total_emi_amount ?? 0
        }
        return (data?.total_emi_amount ?? 0) + getSumNewCharges()
    }
    
    private func getSumNewCharges() -> Double {
        var newChargesSum: Double = 0
        
        if let newCharges = data?.new_charges {
            for charges in newCharges {
                newChargesSum += charges.amount ?? 0
            }
        }
        return newChargesSum
    }
    
    private func getOverDueMainCardAmt() -> Double {
        if let overdue = data?.overdue {
            
            var totalCharge: Double = 0
            if let charges = data?.new_charges {
                for charge in charges {
                    totalCharge += charge.amount ?? 0
                }
            }
            
            return (Double(overdue.get()) ?? 0) + totalCharge
        }
        return 0
    }
    
    private func showNoData(show: Bool) {
        noDataLabel.isHidden = !show
        bgScrollView.isHidden = show
    }
    
    //Forclose
    
    private func setOtherPayments(data: PayNowModelClass) {
        if let forclose = data.foreclose, forclose > 2 {
            forecloseBtn.setTitle("Make Foreclosure Payment", for: .normal)
            makeForeclose = true
        } else {
            forecloseBtn.setTitle("I want to pre pay my dues/foreclose", for: .normal)
            makeForeclose = false
        }
        forecloseBtn.setUnderline(color: Color.DARK_BLUE, font: CustomFont.shared().GETFONT_REGULAR(15))
        
        if let upi = data.upi_eligible, upi {
            upiBtn.setTitle("AutoPay via UPI", for: .normal)
            upiBtn.setUnderline(color: Color.DARK_BLUE, font: CustomFont.shared().GETFONT_REGULAR(15))
        }else {
            upiBtnHeightConstraint.constant = 0
        }
        sendViaNeftBtn.setTitle("Send money directly to our account Via NEFT", for: .normal)
        sendViaNeftBtn.setUnderline(color: Color.DARK_BLUE, font: CustomFont.shared().GETFONT_REGULAR(15))
        
        raiseConcernBtn.setTitle("Raise Your Concern", for: .normal)
        raiseConcernBtn.setUnderline(color: Color.DARK_BLUE, font: CustomFont.shared().GETFONT_REGULAR(15))
        
    }
    
    //Redeem
    private func setupRedeem(emiAmount: Double){
        var redeemAmount: Double = 0
        var allowedPercentage: Double = 0
        var redeemMultiple: Double = 0
        var isRedeemVisible = false
        
        if let redeemAmt = data?.payout, let isRestricted = data?.is_redeem_restricted, !isRestricted {
            isRedeemVisible = (redeemAmt > 0) && (waiverAmt <= 0)
            redeemAmount = redeemAmt
        }
        if !isRedeemVisible {
            redeemView.isHidden = true
            return
        }
        
        if let allowedPerc = data?.redeem_allowed {
            allowedPercentage = allowedPerc
        }
        
        if let maxRedeem = data?.max_redeem {
            redeemMultiple = maxRedeem
        }
        
        redeemReferAmt = getRedeemReferAmount(emiAmount: emiAmount, allowedPercentage: allowedPercentage, redeemAmount: redeemAmount, redeemMultiple: redeemMultiple)
        redeemLbl.text = "Redeem StashCash (\(redeemReferAmt))"
        
        redeemView.isHidden = !(isRedeemVisible && redeemReferAmt > 0)
    }
    
    func getRedeemReferAmount(emiAmount: Double, allowedPercentage: Double, redeemAmount: Double, redeemMultiple: Double) -> Int {
        let allowedRedeemAmount = emiAmount * (allowedPercentage / 100)
        var nearByMultipleOfRedeemAmount = (redeemAmount / redeemMultiple) * redeemMultiple
        if allowedRedeemAmount < nearByMultipleOfRedeemAmount {
            nearByMultipleOfRedeemAmount = allowedRedeemAmount / redeemMultiple * redeemMultiple
        }
        return Int(nearByMultipleOfRedeemAmount)
    }
    
    // Final Payment
    private func payBillService(amount: Double) {
        
        var param: [String: String] = ["mode"   : "payBillEmi",
                                       "amount" : "\(amount)",
                                       "flag"   : (!waiverView.isHidden && waiverAmt >= 0) ? "27" : "0"]
        
        if !paymentCodeTextFieldView.getTextFieldValue().isEmpty {
            param["paymentCode"] = paymentCodeTextFieldView.getTextFieldValue()
        }
        if !redeemView.isHidden && redeemCheckBox.isSelected {
            param["refer_redeem"] = "\(redeemReferAmt)"
        }
        
        if isSelectedBill && !billCardView.getBillLoanIDList().isEmpty {
            param["bills"] = billCardView.getBillLoanIDList().joined(separator: ",")
        }
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: self.urlType)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func raiseConcernActionBtn(_ sender: Any) {
        let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
        let deviceId = CommonUtils.shared().getValidatedString(string:CommonUtils.shared().getDeviceID())
        
        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.MAIN_WEB_URL + "customer-service/issues-related-to-bill-payments-and-emi" + "?auth_token=" + token + "&device_id=" + deviceId, urlType: .WEB_LINK)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
    @IBAction func sendViaNeftAction(_ sender: Any) {
        let viewBankDetailPopup: ViewBankDetailsPopUp! = .fromNib()
        viewBankDetailPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.view.addSubview(viewBankDetailPopup)
        viewBankDetailPopup.showPopup()
    }
    
    @IBAction func upiBtnAction(_ sender: Any) {
        let popupView: UPIPopUp = .fromNib()
        popupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        popupView.setProperties()
        self.view.addSubview(popupView)
        popupView.showPopup()
    }
    @IBAction func forcloseBtn(_ sender: Any) {
        if makeForeclose {
            let st = UIStoryboard(name: Storyboard.PAY_NOW, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "PayNowForcloseVC") as? PayNowForcloseVC {
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                if let data = data {
                    vc.setData(data: data)
                }
            }
        }else {
            
            if self.closePopupView == nil {
                self.closePopupView = .fromNib()
                self.closePopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.view.addSubview(self.closePopupView)
            }
            
            self.closePopupView.showPopup()
        }
        
    }
    
    @IBAction func redeemCheckBoxBtnAction(_ sender: Any) {
        redeemCheckBox.isSelected = !redeemCheckBox.isSelected
    }
    
    @IBAction func paymentCodeCheckBoxAction(_ sender: Any) {
        paymentCodeCheckBoxBtn.isSelected = !paymentCodeCheckBoxBtn.isSelected
        paymentCodeTextFieldView.isHidden = !paymentCodeCheckBoxBtn.isSelected
        paymentCodeTextFieldView.setAmountText(text: "")
    }
    
    private func updateTotalPayableAmount(enteredAmount: Double? = nil, viewObj: CustomEMIBillView? = nil) {
        var amount = 0.0
        
        if !overdueCardView.isHidden {
            if let enteredAmount = enteredAmount, viewObj == overdueCardView {
                amount += enteredAmount
            }
            else {
                amount += overdueCardView.FinalAmount()
            }
        }
        
        //PaymentType.EMIAndOverdue, PaymentType.EMIAmount, PaymentType.OnlyCharges
        if !emiCardView.isHidden && isSelectedEMI {
            if let enteredAmount = enteredAmount, viewObj == emiCardView {
                amount += enteredAmount
            }
            else {
                amount += emiCardView.FinalAmount()
            }
        }
        
        //PaymentType.BillAmount
        if !billCardView.isHidden && isSelectedBill {
            if let enteredAmount = enteredAmount, viewObj == billCardView {
                amount += enteredAmount
            }
            else {
                amount += billCardView.FinalAmount()
            }
        }
        
        totalPayableAmount = amount - waiverAmt - Double(redeemReferAmt)
    }
    
    private func makeFinalPayment() {
        var finalAmountArray = [PayMentKeyValueModel]()
        
        if !overdueCardView.isHidden {
            let overdue = overdueCardView.FinalAmount()
            if overdue <= 0 {
                CommonAlert.shared().showAlert(message: "Please enter valid Overdue amount")
                return
            }
            
            finalAmountArray.append(PayMentKeyValueModel(key: "Total Overdue", value: "\(overdue)".formatCurrency, showSeparator: false))
        }
        
        if !emiCardView.isHidden && isSelectedEMI {
            let emi = emiCardView.FinalAmount()
            if emi <= 0 {
                CommonAlert.shared().showAlert(message: "Please enter valid EMI amount")
                return
            }
            finalAmountArray.append(PayMentKeyValueModel(key: "Total EMI Amount", value: "\(emi)".formatCurrency, showSeparator: false))
        }
        
        if !billCardView.isHidden && isSelectedBill {
            let bill = billCardView.FinalAmount()
            if billCardView.getBillLoanIDList().isEmpty {
                CommonAlert.shared().showAlert(message: "Please select at least 1 bill")
                return
            }
            
            finalAmountArray.append(PayMentKeyValueModel(key: "Total Bill Amount", value: "\(bill)".formatCurrency, showSeparator: false))
        }
        
        if waiverAmt > 0 {
            finalAmountArray.append(PayMentKeyValueModel(key: "Waiver", value: "-\(waiverAmt)".formatCurrency, showSeparator: false))
        }
        
        if !redeemView.isHidden && redeemCheckBox.isSelected {
            finalAmountArray.append(PayMentKeyValueModel(key: "Redeem Cashback", value: "-\(redeemReferAmt)".formatCurrency, showSeparator: false))
        }
        
        if paymentCodeCheckBoxBtn.isSelected && !paymentCodeTextFieldView.getTextFieldValue().isEmpty {
            finalAmountArray.append(PayMentKeyValueModel(key: "Applied Payment Code", value: paymentCodeTextFieldView.getTextFieldValue(), showSeparator: false))
        }
        
        updateTotalPayableAmount()
        
        let makePaymentPopupView: PayNowMakePaymentPopup = .fromNib()
        makePaymentPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        makePaymentPopupView.setProperties(headingText: "Pay Amount", list: finalAmountArray, totalPayable: totalPayableAmount, delegate: self)
        self.view.addSubview(makePaymentPopupView)
        makePaymentPopupView.showPopup()
    }
}

extension PayNowVC : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        makeFinalPayment()
    }
}

extension PayNowVC: CustomEMIBillViewDelegate {
    func checkBoxAction(isSelected: Bool, paymentType: PaymentType, editableAmt: Double?, viewObj: CustomEMIBillView) {
        if paymentType == PaymentType.EMIAmount || paymentType == PaymentType.EMIAndOverdue || paymentType == PaymentType.OnlyCharges {
            isSelectedEMI = isSelected
        }
        else if paymentType == PaymentType.BillAmount {
            isSelectedBill = isSelected
            
            updateTotalPayableAmount(enteredAmount: nil, viewObj: nil)
            
            emiCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: emiCardView.FinalAmount(), totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
            overdueCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: overdueCardView.FinalAmount(), totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
        }
        
        if let amount = editableAmt {
            updateTotalPayableAmount(enteredAmount: amount, viewObj: viewObj)
            
            if paymentType == PaymentType.EMIAndOverdue {
                emiCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: amount, totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
                overdueCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: overdueCardView.FinalAmount(), totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
            }
            if paymentType == PaymentType.TotalOverDue {
                emiCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: emiCardView.FinalAmount(), totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
                overdueCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: amount, totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
            }
        }
    }
    
    func getPayNowEditableAmt(amount: Double, paymentType: PaymentType, viewObj: CustomEMIBillView) {
        if !waiverView.isHidden && (paymentType == PaymentType.TotalOverDue) {
            waiverView.showError(show: amount < getOverDueMainCardAmt() ? true : false)
        }
        
        updateTotalPayableAmount(enteredAmount: amount, viewObj: viewObj)
        
        if paymentType == PaymentType.EMIAndOverdue {
            emiCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: amount, totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
            overdueCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: overdueCardView.FinalAmount(), totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
        }
        if paymentType == PaymentType.TotalOverDue {
            emiCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: emiCardView.FinalAmount(), totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
            overdueCardView.payNowDropDownObj?.validateAmountAndHandleError(enteredAmount: amount, totalPayable: totalPayableAmount, isWaiverEnabled: !waiverView.isHidden)
        }
        if paymentType == PaymentType.EMIAndOverdue {
            setupRedeem(emiAmount: Double(amount) < calculateEMIMainCardAmount() ? 0 : calculateEMIMainCardAmount())
        }
    }
}


extension PayNowVC: PayNowWaiverViewDelegate {
    func checkBoxActionAmnt(isSelected: Bool, amount: Double) {
        waiverAmt = isSelected ? amount : 0
    }
}

extension PayNowVC: PayNowMakePaymentPopupDelegate {
    func payNowBtnAction(isNeftSelected: Bool) {
        if isNeftSelected {
            let viewBankDetailPopup: ViewBankDetailsPopUp! = .fromNib()
            viewBankDetailPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(viewBankDetailPopup)
            viewBankDetailPopup.showPopup()
        }
        else {
            payBillService(amount: totalPayableAmount)
        }
    }
}

/*
 URL = https://devapi.stashfin.com/v2/api/
 
 Request Header = ["source": "ios", "Content-Type": "application/x-www-form-urlencoded", "device_id": "26112406416583393", "device_version": "242", "version": "v2", "auth_token": "bf931b30fe32ecb70a6e3c4547efae193e19eb2da3203f588dda69b753da0cf9", "Accept": "application/json"]
 
 Request =======>>>> mode=emiPaymentNew&checksum=ec2959183cd493dbf4d5e143b0888e2f72f4b5b71fb4252c6227871bed7af51f
 Response =======>>>> {"dues":0,"overdue":0,"charges":null,"processing_fee":"0","future_emis":null,"new_charges":null,"overdue_dpd":null,"total_emi_amount":0,"principle":0,"interest":0,"emi_date":"2023-05-17","total_overdue_amount":0,"bills":null,"bill_emi_date":"","bill_charges":null,"bill_date":null,"nach":"0","total_pay_amount":0,"foreclose":0,"date":"2023-05-17","payout":0,"ba_payout":0,"redeem_allowed":100,"is_callme":0,"cashback_amount":0,"upi_eligible":false,"is_redeem_restricted":false,"max_redeem":5000,"waiver_amount":0,"waiver_timer":0,"customer_id":"58905211"}
 */
