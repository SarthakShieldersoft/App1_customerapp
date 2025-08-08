//
//  PayBillEMIVC.swift
//  Stashfin
//
//  Created by Mac Mini on 05/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class Bill: Codable {
    let amount: String?
    let date: String?
    let loan_id: String?
    var isSelected: Bool? //custom
    var title: String? //custom
    var showCheckbox: Bool? //custom
}

class PayBillEMIVC: UIViewController {
    
    @IBOutlet weak var amountDueLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var autopayUPIButtonView: NextButtonView!
    @IBOutlet weak var orLabel: UILabel!
    @IBOutlet weak var forecloseButton: UIButton!
    @IBOutlet weak var viewBankDetailsButton: UIButton!
    @IBOutlet weak var paymentCodeButton: UIButton!
    @IBOutlet weak var lowEMIAlertLabel: EdgeInsetLabel!
    @IBOutlet weak var staticTCLabel: UILabel!
    @IBOutlet weak var noDataLabel: UILabel!
    @IBOutlet weak var bgScrollView: UIScrollView!
    @IBOutlet weak var raiseYourConcernButton: UIButton!
    @IBOutlet weak var scrollViewTop: NSLayoutConstraint!
    @IBOutlet weak var emiView: EMIDetailView!
    @IBOutlet weak var overDueAmountView: EMIDetailView!
    @IBOutlet weak var overDueAmountHeight: NSLayoutConstraint!
    @IBOutlet weak var emiViewHeight: NSLayoutConstraint!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var redeemView: RedeemPointsView!
    @IBOutlet weak var librateCashBackLbl: UILabel!

//    private var yourFeedBackPopUp: YourFeedBackPopUp!
    private var isFromLoyalty = false
    private var textPopupView: CustomPopupView!
    private var closePopupView: ForecloserPopupView!
    private var paybleAmount = 0.0
    private var totalEMI = 0.0
    private var totalOverDueAmont = 0.0
    private var totalBill = 0.0
    private var chargeArray = [KeyValueModel]()
    private var charges: [String: Any?]! = [:]
    private var isRedeemRestricted = false
    private var urlType: URLType = .BILL_EMI

    
    private struct DataModel: Codable {
        let dues: Double?
        let overdue: MetadataType?
        let charges: [String: String?]?
        let overdue_emi_date : String?
        let processing_fee: MetadataType?
        let total_emi_amount: Double?
        let principle: Double?
        let interest: Double?
        let emi_date: String?
        let bills: [Bill]?
        let bill_charges : [Bill]?
        let bill_date: String?
        let nach: String?
        let total_pay_amount: Double?
        let fore_closure_charges: MetadataType?
        let is_redeem_restricted: Bool?
        let max_redeem: Int?
        let foreclose: Double?
        let cashback_amount: Double?
        let date: String?
        let payout: Double?
        let redeem_allowed: Double?
        let update_data: String?
        let update_type: String?
        let is_callme : Int?
        let active_loans_list: [Bill]?
        let upi_eligible: Bool?
    }
    
    private var billView: BillDetailView!
    private var paymentCodePopupView: ReferalCodePopup!
    private var billEMIDataModel: DataModel!
    private var billArray = [Bill]()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        getBillDetails()
    }
    
    func setData(isFromLoyalty: Bool = false, urlType: URLType = .BILL_EMI) {
        self.isFromLoyalty = isFromLoyalty
        self.urlType = urlType
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.EMI_PAYMENT.rawValue
        CommonHandler.shared().showFloatingButton()
        
        if !isFromLoyalty{
            if let header = CommonHandler.shared().headerHomeView {
                header.setTitleWith(line1: "Pay Bill & EMI", showBack: false, showMenu: true)
                scrollViewTop.constant = 65
            }
        }
        setupView()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()

        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setDataForLibrateCashBack(){
        
#if STASHFIN
        
        if let amount = self.billEMIDataModel.cashback_amount, amount > 0 {
            let attributedString = NSMutableAttributedString()
            attributedString.append(NSAttributedString(string: "You can redeem your Stashcash only in multiples of \(StoredData.shared().redeemMultipleAmount)\n\n*Earn ", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
            attributedString.append(NSAttributedString(string: "\(amount)".formatCurrency, attributes:[.font: CustomFont.shared().GETFONT_BOLD(16)]))
            attributedString.append(NSAttributedString(string: " Stashcash when you pay EMI today", attributes:[.font:  CustomFont.shared().GETFONT_REGULAR(16)]))
            
            librateCashBackLbl.attributedText = attributedString
        }
        
#endif
        
    }
    
    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY
        updatePayment()
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Data Found"
        
        lowEMIAlertLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        lowEMIAlertLabel.backgroundColor = .yellow
        
        buttonView.setProperties(nextBtnTitle: "Pay Now", delegate: self, tag: 101)
        autopayUPIButtonView.setProperties(nextBtnTitle: "AutoPay via UPI", buttonBGColor: .clear, delegate: self, tag: 102)
        autopayUPIButtonView.nextButton.setBackButtonProperties()
        autopayUPIButtonView.nextButton.backgroundColor = .clear
        autopayUPIButtonView.isHidden = true

        orLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        orLabel.text = "OR"
        
        raiseYourConcernButton.setTitle("Raise Your Concern", for: .normal)
        raiseYourConcernButton.setUnderline(color: UIColor.black, font:  CustomFont.shared().GETFONT_REGULAR(16))
        
        viewBankDetailsButton.setTitle("View Bank Details", for: .normal)
        viewBankDetailsButton.setUnderline(font:  CustomFont.shared().GETFONT_REGULAR(16))

        paymentCodeButton.setCheckboxProperties(title: "I have payment code")
        
        staticTCLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
    }
    
    private func updatePayment() {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Total Amount Due",
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(20)]))
        
        attributedString.append(NSAttributedString(string: "\n"+"\(paybleAmount)".formatCurrency,
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(30)]))
        
        amountDueLabel.attributedText = attributedString
    }
    
    private func setupData() {
        /*
#if SENTINEL
        
        if let amount = self.billEMIDataModel.max_redeem, amount > 0 {
            librateCashBackLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
            librateCashBackLbl.text = "You can redeem your Stashcash only in multiples of \(amount)."
        }
        
#endif
         */
        
        if billEMIDataModel.upi_eligible == true {
            autopayUPIButtonView.isHidden = false
        }
        
        self.charges = billEMIDataModel.charges ?? [:]
        
        if let foreclose = billEMIDataModel.foreclose {
            if foreclose < 2 {
                forecloseButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(16)
                forecloseButton.setTitle("I want to prepay my dues / foreclose", for: .normal)
            }
            else {
                staticTCLabel.text = "*Bill Amount will not be auto-debited from your account. If you do not pay the Bill Amount manually before/on the Bill Date, it will be automatically converted into EMIs and will be added to your consolidated EMI Amount. If you still wish to pay the EMI yourself, please make the payment at least 2 working days before your EMI Due Date."
                
                forecloseButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(16)
                forecloseButton.setTitle("Make Foreclosure Payment", for: .normal)
                forecloseButton.setTitleColor(Color.DARK_RED, for: .normal)
            }
        }
        
        if StoredData.shared().isElv8User() {
            forecloseButton.isHidden = true
            orLabel.isHidden = true
        }
        
        if let amount = billEMIDataModel.total_emi_amount {
            self.totalEMI = amount
        }
        
        if let overDueAmount = billEMIDataModel.overdue?.get() {
            self.totalOverDueAmont = Double(overDueAmount) ?? 0.0
        }
        
        let processingFee : String?
        
        //SA-3071:: 1st priority - show processign fee with EMI card, if total EMI is > 0
        if self.totalEMI > 0 {
            processingFee = "0.0"

            emiView.setProperties(constraints: emiViewHeight,
                                  emiDate: billEMIDataModel.emi_date ?? "",
                                  pAmount: "\(billEMIDataModel.principle ?? 0)",
                                  interestAmount: "\(billEMIDataModel.interest ?? 0)",
                                  overDueAmount: "\(self.totalOverDueAmont)",
                                  processingFee: billEMIDataModel.processing_fee?.get() ?? "0",
                                  charges: self.charges,
                                  delegate: self)
            emiView.checkBoxButton.isSelected = true
        }
        else {
            processingFee = billEMIDataModel.processing_fee?.get()

            emiView.isHidden = true
        }
        
        
        if self.totalOverDueAmont > 0 || !self.charges.isEmpty {
            overDueAmountView.setPropertiesForOverDueAmount(constraints: overDueAmountHeight, emiDate: billEMIDataModel.overdue_emi_date ?? "", overDueAmount: "\(self.totalOverDueAmont)", processingFee: processingFee ?? "0", charges: self.charges, delegate: self)
            
            overDueAmountView.checkBoxButton.isHidden = true
            emiView.checkBoxButton.isSelected = false
        }
        else {
            overDueAmountView.isHidden = true
        }
        
        if let bills = self.billEMIDataModel.bills, !bills.isEmpty {
            
            self.billArray = bills.map({(item) -> Bill in
                item.isSelected = true
                item.showCheckbox = true
                item.title = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: item.date)
                return item
            })
            
            if let billCharges = self.billEMIDataModel.bill_charges, !billCharges.isEmpty, let creditReportObj = billCharges.first {
                creditReportObj.isSelected = true
                creditReportObj.showCheckbox = false
                creditReportObj.title = "Credit Report Fees"
                
                self.billArray.append(creditReportObj)
            }
            
            self.billView = BillDetailView()
            stackView.insertArrangedSubview(self.billView, at: 1)
            self.billView.setProperties(billDate: self.billEMIDataModel.bill_date ?? "", billsArray: self.billArray, delegate: self)
            self.totalBill = self.billView.calculateBillAmount()
        }
        else {
            //If Only EMI is available - User can not uncheck
            // emiView.checkBoxButton.isUserInteractionEnabled = false
        }
        
        if getTotalRedeemPoints() > 0, self.totalEMI > 0 {
            self.redeemView.isHidden = false
            self.redeemView.setProperties(delegate: self, totalPoints: getTotalRedeemPoints())
            self.redeemView.updateAmount(payableAmount: self.billEMIDataModel.total_pay_amount, redeemPoints: getRedeemablePoints())
            
            if let redeemAllowed = billEMIDataModel.redeem_allowed {
                StoredData.shared().setRedeemAllowedPercentage(percent: redeemAllowed)
            }
        }
        else {
            self.redeemView.isHidden = true
        }
        
        if StoredData.shared().loginDataModel?.paybackStatus == true {
            if let text = staticTCLabel.text, !text.isEmpty {
                staticTCLabel.text?.append("\n\n\n")
            }
            staticTCLabel.text?.append("*Pay EMI on time and earn PAYBACK Points")
        }
        
        paybleAmount = 0.0
        var overdue = 0.0
        
        if self.totalOverDueAmont > 0 || !self.charges.isEmpty {
            overdue = getValueForOverDueAmt(overDueAmt: "\(self.totalOverDueAmont)", latePayment: getLatePaymentCharges(), processingFee: processingFee)
            paybleAmount += overdue
        }
        
        if emiView.checkBoxButton.isSelected, let amount = billEMIDataModel.total_emi_amount {
            paybleAmount += amount
        }
        
        if !self.billArray.isEmpty {
            paybleAmount += self.billView.calculateBillAmount()
        }
        
        updatePayment()
        
        runValidations()
    }
    
    func runValidations(){
                
        if totalEMI > 0.0 || totalBill > 0.0 || (self.totalOverDueAmont > 0 || !self.charges.isEmpty) {
            noDataLabel.isHidden = true
            bgScrollView.isHidden = false
        }
        else{
            noDataLabel.isHidden = false
            bgScrollView.isHidden = true
        }
    }
    
    private func getLatePaymentCharges() -> Double {
        
        var totalAmount = 0.0
        chargeArray.removeAll()
        
        if let chargesArray = self.charges {
            for key in chargesArray.keys {
                chargeArray.append(KeyValueModel(field: "\(key) Charge", value: CommonUtils.shared().getValidatedString(string: self.charges[key] ?? "").formatCurrency))
                totalAmount += Double(CommonUtils.shared().getValidatedString(string: self.charges[key] ?? "")) ?? 0.0
            }
        }
        else {
            return totalAmount
        }
        
        return totalAmount
    }
    
    func getValueForOverDueAmt(overDueAmt : String? , latePayment : Double? , processingFee : String?)  -> Double{
        let overDueAmtDouble = Double(overDueAmt ?? "0")
        let processingFeeDouble = Double(processingFee ?? "0")
        let amt = (overDueAmtDouble ?? 0.0) + (latePayment ?? 0.0) + (processingFeeDouble ?? 0.0)
        return amt
    }
    
    private func getTotalRedeemPoints() -> Double {
        
        if let payout = billEMIDataModel.payout, payout > 0 {
            return payout
        }
        return 0
    }
    
    private func getRedeemablePoints(updatedAmount: String? = nil) -> Double {
        
        if emiView.checkBoxButton.isSelected, !self.isRedeemRestricted {
            let points = getTotalRedeemPoints()
            
            if let updatedAmount = updatedAmount {
                if let amount = Double(updatedAmount), amount >= self.totalEMI {
                    return StoredData.shared().getRedeemPercentile(redeemValue: points, emiVoucherAmount: self.totalEMI)
                }
            }
            else {
                if let text = emiView.textField32.text, let editAmount = Double(text), editAmount >= self.totalEMI {
                    return StoredData.shared().getRedeemPercentile(redeemValue: points, emiVoucherAmount: self.totalEMI)
                }
            }
        }
        
        return 0
    }
    
    private func showLowEMIAlert(show: Bool) {
        if show {
            lowEMIAlertLabel.leftTextInset = 10
            lowEMIAlertLabel.rightTextInset = 10
            lowEMIAlertLabel.topTextInset = 10
            lowEMIAlertLabel.bottomTextInset = 10
            lowEMIAlertLabel.text = "If EMI Amount is not paid in full by your EMI Date, Late Payment Fees may be added to your Total Payable Amount"
            
            if getTotalRedeemPoints() > 0, self.totalEMI > 0 {
                lowEMIAlertLabel.text?.append(" and you will not be able to redeem your referral points")
            }
        }
        else {
            lowEMIAlertLabel.leftTextInset = 0
            lowEMIAlertLabel.rightTextInset = 0
            lowEMIAlertLabel.topTextInset = 0
            lowEMIAlertLabel.bottomTextInset = 0
            
            lowEMIAlertLabel.text = ""
        }
    }
    
    @IBAction func viewBankDetailsButtonClicked(_ sender: Any) {
        let viewBankDetailPopup: ViewBankDetailsPopUp! = .fromNib()
        viewBankDetailPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.view.addSubview(viewBankDetailPopup)
        viewBankDetailPopup.showPopup()
    }
    
    @IBAction func forecloseButtonClicked(_ sender: Any) {
        
        if let foreclose = billEMIDataModel.foreclose {
            if foreclose < 2 {
                if self.closePopupView == nil {
                    self.closePopupView = .fromNib()
                    self.closePopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height)
                    self.view.addSubview(self.closePopupView)
                }
                
                self.closePopupView.showPopup()
            }
            else {
                let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                if let vc = st.instantiateViewController(withIdentifier: "ForecloseVC") as? ForecloseVC {
                    
#if STASHFIN
                    vc.setData(forecloseAmount: foreclose, date: billEMIDataModel.date ?? "")
                    
#elseif SENTINEL
                    var charges: Double?
                    
                    if let foreclosureCharges = billEMIDataModel.fore_closure_charges?.get(), let chargeInDouble = Double(foreclosureCharges) {
                        charges = chargeInDouble
                    }
                    
                    vc.setData(date: billEMIDataModel.date ?? "", loansArray: billEMIDataModel.active_loans_list, foreclosureCharges: charges)
#endif
                    
                    CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                }
            }
        }
    }
    
    
    @IBAction private func raiseConcernButtonClicked(_ sender : UIButton){
        let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
        let deviceId = CommonUtils.shared().getValidatedString(string:CommonUtils.shared().getDeviceID())

        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.MAIN_WEB_URL + "customer-service/issues-related-to-bill-payments-and-emi" + "?auth_token=" + token + "&device_id=" + deviceId, urlType: .WEB_LINK)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)

        /*
        self.yourFeedBackPopUp = .fromNib()
        self.yourFeedBackPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
        CommonHandler.shared().homeNavController.view.addSubview(yourFeedBackPopUp)
        self.yourFeedBackPopUp.showPopup()
         */
    }

    @IBAction func paymentCodeButtonClicked(_ sender: Any) {
        paymentCodeButton.isSelected = !paymentCodeButton.isSelected
    }
    
    private func getBillDetails() {
        
        let param = ["mode" : "emiPaymentNew"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: DataModel.self) { data in
                    self.billEMIDataModel = data
                    
                    if let isRestricted = self.billEMIDataModel.is_redeem_restricted {
                        self.isRedeemRestricted = isRestricted
                    }
                    if let maxRedeem = self.billEMIDataModel.max_redeem, maxRedeem > 0 {
                        StoredData.shared().setRedeemMultipleAmount(maxRedeem: maxRedeem)
                    }

                    self.setDataForLibrateCashBack()

                    self.setupData()
                }
            }
            else {
                self.noDataLabel.isHidden = false
                self.bgScrollView.isHidden = true
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
                                  noNetwork: { (error) in })
    }
    
    private func showPaymentStatus(isSuccess: Bool) {
        
        if self.textPopupView == nil
        {
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            
            if isSuccess {
                let msg = "<html><body><center><p>You have successfully redeemed your referral points against the EMI.</p></center></body></html>"
                
                self.textPopupView.setProperties(title: "Payment Received", message: msg, delegate: self, showHeaderImage: true, headerImage: "thankyou_round", showNextButton: true, nextButtonTitle: "Go to Dashboard")
            }
            else {
                let msg = "<html><body><center><p>Sorry, your transaction could not get successful.</p></center></body></html>"
                
                self.textPopupView.setProperties(title: "Payment Failed", message: msg, showHeaderImage: true, headerImage: "alert", showNextButton: true, nextButtonTitle: "Try Again")
            }
            
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
    private func paidByReferralPointsService() {
        
        let param: [String: String] = ["mode"   : "paid_by_referral",
                                       "amount" : "\(getRedeemablePoints())"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                self.showPaymentStatus(isSuccess: true)
            }
            else {
                self.showPaymentStatus(isSuccess: false)
            }
        }, failure: { (error, responseObj) in
            
            if let _ = error {
                self.showPaymentStatus(isSuccess: false)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func payBillService(amount: Double, paymentCode: String = "") {
        
        var param: [String: String] = ["mode"           : "payBillEmi",
                                       "amount"         : "\(amount)",
                                       "paymentCode"    : paymentCode,
                                       "flag"           : "0"]
        
        if !self.redeemView.isHidden, self.redeemView.checkBoxButton.isSelected, self.getRedeemablePoints() > 0 {
            param["refer_redeem"] = "\(self.getRedeemablePoints())"
        }
        
        if !self.billArray.isEmpty {
            let arr = self.billArray.compactMap({bill -> String? in
                
                //We have to send only bills for which check boxes are visible
                //We don't have to send credit report fees which comes under bill_charges
                if bill.isSelected == true && bill.showCheckbox == true {
                    return bill.loan_id!
                }
                return nil
                
            }) as Array
            
            if !arr.isEmpty {
                param["bills"] = arr.joined(separator: ",")
            }
        }
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: self.urlType)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }        
    }
}

extension PayBillEMIVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        //Pay Now Button Action
        if tag == 101 {
            if paybleAmount <= 0 && !(!self.redeemView.isHidden && self.redeemView.checkBoxButton.isSelected && self.totalEMI == self.getRedeemablePoints()) {
                //SA-2410
                let emiSelected = !(emiView.isHidden || (!emiView.isHidden && !emiView.checkBoxButton.isSelected))
                let overDueSelected = !(overDueAmountView.isHidden || (!overDueAmountView.isHidden && !overDueAmountView.checkBoxButton.isSelected))
                let billsSelected = !(self.billArray.isEmpty || (!self.billArray.isEmpty && !billView.checkBoxButton.isSelected))
                let redeemSelected = !(redeemView.isHidden || (!redeemView.isHidden && !redeemView.checkBoxButton.isSelected))
                
                if emiSelected || overDueSelected || billsSelected || redeemSelected {
                    CommonAlert.shared().showAlert(message: "Please pay valid amount")
                }
                else {
                    CommonAlert.shared().showAlert(message: "Please select the check box to pay the amount")
                }
            }
            else if emiView.checkBoxButton.isSelected, self.totalEMI > 0
            {
                if let text = emiView.textField32.text, let editAmount = Double(text)
                {
                    var sumOfTotalBill = 0.0
                    
                    if !self.billArray.isEmpty {
                        sumOfTotalBill = self.billView.calculateBillAmount()
                    }
                    
                    if editAmount <= 0.0 {
                        CommonAlert.shared().showAlert(message: "Please enter valid amount")
                    }
                    else if (self.totalEMI + sumOfTotalBill > 10.0) && (editAmount + sumOfTotalBill < 10.0) {
                        CommonAlert.shared().showAlert(message: "Amount should be min. "+"10".formatCurrency)
                    }
                    else if editAmount >= self.totalEMI*3 {
                        CommonAlert.shared().showAlert(title: "Payment Alert", message: "This payment will not be mark as the foreclosure payment, Would you like to continue?", cancelTitle: "Cancel", okAction: { (action) in
                            
                            self.payBillService(amount: editAmount)
                            
                        }, cancelAction: { (action) in })
                    }
                    else if billEMIDataModel.nach == "1" {
                        CommonAlert.shared().showAlert(title: "Your NACH is Under Process", message: "Your NACH is under process.Please make the payment at least 2 working days before your EMI Due Date to avoid double deduction", okAction: { (action) in
                            
                            self.payBillService(amount: self.paybleAmount)
                        })
                    }
                    else if !self.redeemView.isHidden && self.redeemView.checkBoxButton.isSelected && self.totalEMI == self.getRedeemablePoints() {
                        self.paidByReferralPointsService()
                    }
                    else if paymentCodeButton.isSelected {
                        if self.paymentCodePopupView == nil {
                            self.paymentCodePopupView = .fromNib()
                            self.paymentCodePopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
                            self.view.addSubview(self.paymentCodePopupView)
                        }
                        self.paymentCodePopupView.showPopup()
                    }
                    else {
                        self.payBillService(amount: self.paybleAmount)
                    }
                }
            }
            else {
                if (paybleAmount < 10.0) {
                    CommonAlert.shared().showAlert(message: "Amount should be greater than "+"10".formatCurrency)
                }
                else if billEMIDataModel.nach == "1" {
                    CommonAlert.shared().showAlert(title: "Your NACH is Under Process", message: "Your NACH is under process.Please make the payment at least 2 working days before your EMI Due Date to avoid double deduction", okAction: { (action) in
                        
                        self.payBillService(amount: self.paybleAmount)
                    })
                }
                else if paymentCodeButton.isSelected {
                    if self.paymentCodePopupView == nil {
                        self.paymentCodePopupView = .fromNib()
                        self.paymentCodePopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
                        self.view.addSubview(self.paymentCodePopupView)
                    }
                    self.paymentCodePopupView.showPopup()
                }
                else {
                    self.payBillService(amount: self.paybleAmount)
                }
            }
        }
        else if tag == 102 {
            //AutoPay via UPI Button Action
            let popupView: UPIPopUp = .fromNib()
            popupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            popupView.setProperties()
            self.view.addSubview(popupView)
            popupView.showPopup()
        }
    }
}

extension PayBillEMIVC: ReferalCodeDelegate {
    func applyReferalCode(code: String) {
        paymentCodeButton.isSelected = !code.isEmpty
        self.payBillService(amount: self.paybleAmount, paymentCode:code)
    }
    
    func dismissPopup() {
        paymentCodeButton.isSelected = false
    }
}


extension PayBillEMIVC: EMIDetailViewDelegate {
    
    func emiChangeAction(updatedAmount: String , isFromOverDue: Bool) {
        
        if updatedAmount.isEmpty, self.totalEMI > 0 {
            showLowEMIAlert(show: true)
        }
        else if let amount = Double(updatedAmount) {
            showLowEMIAlert(show: amount < self.totalEMI)
        }
        
        if isFromOverDue {
            updatepaybleAmountForOverAmount(updatedAmount: updatedAmount)
        }
        else{
            if emiView.checkBoxButton.isSelected {
                self.emiCheckboxAction(updatedAmount: updatedAmount)
            }
        }
    }
    
    
    func updatepaybleAmountForOverAmount(updatedAmount: String){
        paybleAmount = 0.0

        if let amount = Double(updatedAmount) {
            paybleAmount += amount
        }
        
        if !self.billArray.isEmpty {
            paybleAmount += self.billView.calculateBillAmount()
        }
        
        if emiView.checkBoxButton.isSelected, let amount = emiView.textField32.text , let amountDouble = Double(amount){
            paybleAmount += amountDouble
        }
        
        if !self.redeemView.isHidden {
            self.redeemView.updateAmount(payableAmount: paybleAmount, redeemPoints: getRedeemablePoints(updatedAmount: updatedAmount))
        }
        else {
            updatePayment()
        }
    }
    
    func emiCheckboxAction(updatedAmount: String) {
        
        paybleAmount = 0.0
        
        if emiView.checkBoxButton.isSelected, let amount = Double(updatedAmount) {
            paybleAmount += amount
        }
        
        if (self.totalOverDueAmont > 0 || !self.charges.isEmpty) {
            if let overdue = overDueAmountView.textField32.text, let overdueDouble = Double(overdue) {
                paybleAmount += overdueDouble
            }
        }
        
        if !self.billArray.isEmpty {
            paybleAmount += self.billView.calculateBillAmount()
        }
        
        if !self.redeemView.isHidden {
            self.redeemView.updateAmount(payableAmount: paybleAmount, redeemPoints: getRedeemablePoints(updatedAmount: updatedAmount))
        }
        else {
            updatePayment()
        }
    }
}

extension PayBillEMIVC: BillDetailViewDelegate {
    func billChangeAction(updatedAmount: Double, billArray: [Bill]) {
        
        self.billArray = billArray
        paybleAmount = updatedAmount
        
        if emiView.checkBoxButton.isSelected, let text = emiView.textField32.text, let editAmount = Double(text) {
            paybleAmount += editAmount
        }
        
        if (self.totalOverDueAmont > 0 || !self.charges.isEmpty) {
            if let overdue = overDueAmountView.textField32.text, let overdueDouble = Double(overdue) {
                paybleAmount += overdueDouble
            }
        }
        
        if !self.redeemView.isHidden {
            self.redeemView.updateAmount(payableAmount: paybleAmount)
        }
        else {
            updatePayment()
        }
    }
}

extension PayBillEMIVC: RedeemPointsViewDelegate {
    
    func checkboxAction(finalAmount: Double, isSelected: Bool) {
        
        paybleAmount = finalAmount
        
        updatePayment()
        
        if self.isRedeemRestricted, isSelected {
            ToastBannerUtils.shared().showBanner(msg: "Since you missed your EMI date you won't be able to redeem your Stashcash", duration: 2.0)
        }
    }
}

extension PayBillEMIVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToHomeVC(refreshLOC: true)
        }
    }
}

/*
extension PayBillEMIVC : YourFeedBackPopUpDelegate{
    func didTapOnCrossBUtton(tag: Int) {
        yourFeedBackPopUp.removeFromSuperview()
    }
}
*/
