//
//  GFFinalDisbursalVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 16/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit
import Firebase

enum ChargeType : Int {
    case Loan_Amount
    case First_EMI
    case Tenure
    case Effective_Monthly_Interest_Rate
    case Processing_Fees
    case Upfront_Interest
    case Convenience_Fees
    case Foreclosure_Fees
    case PCR
    case Credit_Shield_Fees
    case GST
    case EMI_START_DATE
    case Default
}

class GFFinalDisbursalVC: UIViewController {
    
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var dateLbl: EdgeInsetLabel!
    @IBOutlet weak var emiDateLbl: EdgeInsetLabel!
    @IBOutlet weak var emiDateView: UIView!
    @IBOutlet weak var finalDisbursalInfoBtn: UIButton!
    @IBOutlet weak var finalDisbursalAmtLbl: UILabel!
    @IBOutlet weak var finalDisbursalLbl: UILabel!
    @IBOutlet weak var getFundsBtn: NextButtonView!
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var bottomAmtView: UIView!
    @IBOutlet weak var bottomAmtInfobtn: UIButton!
    @IBOutlet weak var bottomAmtLbl: UILabel!
    @IBOutlet weak var bottomAmtTopLbl: UILabel!
    @IBOutlet weak var nonFCPLoanDetalsView: UIView!
    @IBOutlet weak var nonFCPLoanDetalsLbl: UILabel!
    @IBOutlet weak var payAmtCardView: UIView!
    @IBOutlet weak var payAmtCardLbl: UILabel!
    @IBOutlet weak var fcpUnableToPayView: UIView!
    @IBOutlet weak var fcpUnableToPayLbl: UILabel!
    @IBOutlet weak var viewAllLoansBtn: UIButton!
    @IBOutlet weak var disbursalDetailsCardView: UIView!
    @IBOutlet weak var disbursalDetailsStackView: UIStackView!
    
    private var amount: Int!
    private var transferMode: GFModel.TransferMode!
    private var tenure: Int!
    private var customDetailsArray = [KeyValueInfoCheckCustomView]()
    private let isFCP = CommonHandler.shared().isBillingOrFCPCustomer()
    private var creditShieldInfoPopUp: CreditShieldInfoPopUp!
    private var pcrGetReportPopup: GFPCRGetReportPopup!
    private var creditShieldKnowMorePopup: GFCreditShieldPopup!
    private var firstEMIObj: KeyValueInfoCheckCustomView? = nil
    private var creditShieldObj: KeyValueInfoCheckCustomView? = nil
    private var pcrReportObj: KeyValueInfoCheckCustomView? = nil
    private var textPopupView: CustomPopupView!
    private var data: GFDisbursalDetailsModel?
    private var webPopupView: WebPagePopup!
    private var response: [String: Any]!

    private let INFO_TAG_FIRST_EMI              = 1000
    private let INFO_TAG_EMIR                   = 1001
    private let INFO_TAG_CREDIT_SHIELD_FEES     = 1002
    private let INFO_TAG_CREDIT_REPORT_FEES     = 1003
    private let CHECK_TAG_CREDIT_SHIELD_FEES    = 1004
    private let CHECK_TAG_FORECLOSURE           = 1005
    private let CHECK_TAG_PCR                   = 1006
    
    
    override func viewDidLoad() {
        fetchDisbursalDetails()
        setProperties()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setProperties(){
        
        self.bgView.isHidden = true
        
        setCardLook(uiView: disbursalDetailsCardView)
        setCardLook(uiView: payAmtCardView)
        setCardLook(uiView: bottomAmtView)
        emiDateView.addViewBorder(borderColor: UIColor.white.cgColor, borderWith: 1, borderCornerRadius: 5)
        
        emiDateLbl.text = isFCP ? "Due Date" : "EMI Start"
        emiDateLbl.textColor = .black
        emiDateLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        dateLbl.textColor = .white
        dateLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        payAmtCardView.isHidden = !isFCP
        payAmtCardLbl.isHidden = !isFCP
        fcpUnableToPayView.isHidden = !isFCP
        fcpUnableToPayLbl.isHidden = !isFCP
        finalDisbursalInfoBtn.isHidden = !isFCP
        
        finalDisbursalLbl.text = "Final Disbursal Amount"
        finalDisbursalLbl.textColor = .white
        finalDisbursalLbl.font = CustomFont.shared().GETFONT_MEDIUM(20)
        
        finalDisbursalAmtLbl.textColor = .white
        finalDisbursalAmtLbl.font = CustomFont.shared().GETFONT_MEDIUM(25)
        
        viewAllLoansBtn.setTitle("View Loans Terms ", for: .normal)
        viewAllLoansBtn.setTitle("View Less ", for: .selected)
        viewAllLoansBtn.semanticContentAttribute = .forceRightToLeft
        viewAllLoansBtn.setUnderline(font: CustomFont.shared().GETFONT_REGULAR(16))
        viewAllLoansBtn.isSelected = true
        
        fcpUnableToPayLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        fcpUnableToPayLbl.textColor = .darkGray
        
        payAmtCardLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        payAmtCardLbl.textColor = .darkGray
        
        nonFCPLoanDetalsLbl.text = "Loan Details"
        nonFCPLoanDetalsLbl.font = CustomFont.shared().GETFONT_REGULAR(18)
        nonFCPLoanDetalsView.isHidden = isFCP
        
        bottomAmtTopLbl.text = isFCP ? "Pay This Amount" : "Loan Amount"
        bottomAmtTopLbl.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        bottomAmtLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        bottomAmtLbl.textColor = Color.DARK_BLUE
        
        getFundsBtn.setProperties(nextBtnTitle: "Get Funds", delegate: self, isEnabled: false)
    }
    
    private func setCardLook(uiView: UIView){
        uiView.setShadow()
        uiView.layer.cornerRadius = 5
    }
    
    private func getObjFromList(type: ChargeType) -> KeyValueInfoCheckCustomView? {
        //get dynamic obj
        for obj in customDetailsArray {
            if obj.getChargesType() == type {
                return obj
            }
        }
        return nil
    }
    
    //get button if exists checked or not
    private func getButtonCheckStatus(obj: KeyValueInfoCheckCustomView?) -> Bool {
        if let objExists = obj {
            return objExists.getCheckBox().isSelected
        }
        else {
            return false
        }
    }
    
    private func getCreditReportFees() -> Double {
        if let fee = data?.credit_report_fees?.get(), let pcrFeeInt = Double(fee) {
            return pcrFeeInt
        }
        return 0
    }
    
    private func getForeClosureFees() -> Double {
        if let fee = data?.early_foreclosure_fees {
            return fee
        }
        return 0
    }
    
    private func getCreditShieldFees() -> Double {
        if let fee = data?.max_amount {
            return fee
        }
        return 0
    }
    
    private func getTransactionRate() -> String {
        if let rate = data?.transaction_rate?.get() {
            return getDecimalStringIfPresent(rate: rate)
        }
        return "0"
    }
    
    private func getDecimalStringIfPresent(rate: String) -> String {
        if rate.hasSuffix(".0") || rate.hasSuffix(".00") {
            return "\(rate.split(separator: ".").first ?? "0")"
        }
        else {
            return "\(rate)"
        }
    }
    
    private func getEMIDate() -> String {
        if let date = data?.emi_date {
            return CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: date)
        }
        return ""
    }
    
    private func getBillDate() -> String {
        if let date = data?.bill_date {
            return CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: date)
        }
        return ""
    }
    
    func setData(transferMode: GFModel.TransferMode, amount: Int, tenure: Int) {
        self.transferMode = transferMode
        self.amount = amount
        self.tenure = tenure
    }
    
    private func fetchDisbursalDetails(){
        let param = ["mode"         : "locWithdrawalRequest",
                     "amount"       : amount!,
                     "transfer_to"  : transferMode.rawValue,
                     "tenure"       : tenure!] as [String : Any]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in
            
            getFundsBtn.enableButton()
            
            if let dictionary = responseObj as? [String : Any] {
                self.response = dictionary

                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: GFDisbursalDetailsModel.self) { data in
                    self.data = data
                    
                    setDisbursalDetailsList()
                }
            }
        }, failure: { (error, responseObj) in
            
            CommonHandler.shared().currentNavController.popViewController(animated: true)
            
            CommonHandler.shared().handleLOCErrors(responseObj: responseObj, bgView: CommonHandler.shared().currentNavController.view)
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func setDisbursalDetailsList() {
        
        self.bgView.isHidden = false

        var array = [KeyValueInfoCheckModel]()
        
        array.append(KeyValueInfoCheckModel(leadingText: "Loan Amount", trailingText: "\(amount!)".formatCurrency, chargeType: ChargeType.Loan_Amount, isAmountBold: true))
                
        if isFCP {
            dateLbl.text = getBillDate()

            fcpUnableToPayLbl.text = "If you are unable to pay by \(dateLbl.text!), your amount will automatically get converted into \(tenure!) EMIs"
        }
        else {
            dateLbl.text = getEMIDate()
        }

        array.append(KeyValueInfoCheckModel(leadingText: "First EMI", trailingText: "", chargeType: ChargeType.First_EMI, showInfoBtn: true, delegate: self, infoTag: INFO_TAG_FIRST_EMI))
        
        array.append(KeyValueInfoCheckModel(leadingText: "Tenure", trailingText: "\(tenure!) Months", chargeType: ChargeType.Tenure))
        
        if let roi = data?.rate_of_interest {
            array.append(KeyValueInfoCheckModel(leadingText: "Effective Monthly Interest Rate", trailingText: "\(getDecimalStringIfPresent(rate: "\(roi)"))%", chargeType: ChargeType.Effective_Monthly_Interest_Rate, showInfoBtn: true, delegate: self, infoTag: INFO_TAG_EMIR))
        }
        
        if let processingFees = data?.processing_fees?.get() {
            array.append(KeyValueInfoCheckModel(leadingText: "Platform Fees", trailingText: "\(processingFees)".formatCurrency, chargeType: ChargeType.Processing_Fees))
        }
        
        if let upfrontInterest = data?.upfront_interest {
            array.append(KeyValueInfoCheckModel(leadingText: "Upfront Interest", trailingText: "\(upfrontInterest)".formatCurrency, chargeType: ChargeType.Upfront_Interest))
        }
        
        if let convFees = data?.convenience_fees {
            array.append(KeyValueInfoCheckModel(leadingText: "Convenience fee", trailingText: "\(convFees)".formatCurrency, chargeType: ChargeType.Convenience_Fees))
        }
        
        if getForeClosureFees() > 0 {
            array.append(KeyValueInfoCheckModel(leadingText: "Foreclosure Fees", trailingText: "\(getForeClosureFees())".formatCurrency, chargeType: ChargeType.Foreclosure_Fees, delegate: self, showCheckBox: true, checkBoxTag: CHECK_TAG_FORECLOSURE))
        }
        
        if getCreditReportFees() > 0 {
            array.append(KeyValueInfoCheckModel(leadingText: "Credit Report Fees", trailingText: "\(getCreditReportFees())".formatCurrency, chargeType: ChargeType.PCR, showInfoBtn: true, delegate: self, showCheckBox: true, infoTag: INFO_TAG_CREDIT_REPORT_FEES, checkBoxTag: CHECK_TAG_PCR))
        }
        
        if getCreditShieldFees() > 0 {
            array.append(KeyValueInfoCheckModel(leadingText: "Credit Shield Fees", trailingText: "\(getCreditShieldFees())".formatCurrency, chargeType: ChargeType.Credit_Shield_Fees, showInfoBtn: true, delegate: self, showCheckBox: true, infoTag: INFO_TAG_CREDIT_SHIELD_FEES, checkBoxTag: CHECK_TAG_CREDIT_SHIELD_FEES))
        }
        
        if let gst = data?.gst {
            array.append(KeyValueInfoCheckModel(leadingText: "GST 18%", trailingText: "\(gst)".formatCurrency, chargeType: ChargeType.GST))
        }
        
        if let emiStart = data?.first_emi_date {
            array.append(KeyValueInfoCheckModel(leadingText: "EMI Start Date", trailingText: emiStart, chargeType: ChargeType.EMI_START_DATE))
        }
            
        for values in array {
            let obj = KeyValueInfoCheckCustomView()
            obj.setProperties(leadingText: values.leadingText, trailingText: values.trailingText, type: values.chargeType ?? ChargeType.Default, isAmountBold: values.isAmountBold, showInfoBtn: values.showInfoBtn, delegate: values.delegate, showCheckBox: values.showCheckBox,infoTag: values.infoTag, checkBoxTag: values.checkBoxTag, separatorHide: values.separatorHide)
            customDetailsArray.append(obj)
            disbursalDetailsStackView.addArrangedSubview(obj)
            
            if values.chargeType == ChargeType.First_EMI {
                firstEMIObj = obj
            }
            else if values.chargeType == ChargeType.Credit_Shield_Fees {
                creditShieldObj = obj
            }
            else if values.chargeType == ChargeType.PCR {
                pcrReportObj = obj
            }
        }
                
        setDeclarationView()
                
        viewAllLoansBtn.sendActions(for: .touchUpInside)
        
        actionOnCheckBoxPopup()
    }

    @IBAction func onClickDropDown(_ sender: Any) {
        
        if !customDetailsArray.isEmpty {
            getObjFromList(type: ChargeType.Tenure)?.hideSeparator(hide: viewAllLoansBtn.isSelected)
            getObjFromList(type: ChargeType.EMI_START_DATE)?.hideSeparator(hide: !viewAllLoansBtn.isSelected)
            
            for index in 3...customDetailsArray.count - 1 {
                customDetailsArray[index].isHidden = viewAllLoansBtn.isSelected
            }

            viewAllLoansBtn.isSelected = !viewAllLoansBtn.isSelected
        }
    }
    
    private func actionOnCheckBoxPopup(withCreditShield: Bool? = nil, withForeclosure: Bool? = nil, withPCR: Bool? = nil){
        let includeCreditShield = withCreditShield ?? getButtonCheckStatus(obj: creditShieldObj)
        let includeForeclosure = withForeclosure ?? getButtonCheckStatus(obj: getObjFromList(type: ChargeType.Foreclosure_Fees))
        let includePCR = withPCR ?? getButtonCheckStatus(obj: pcrReportObj)
        
        if let firstEMIChange = firstEMIObj {
            //change at first EMI
            var amount = 0.0
            
            if let emiAmount = data?.emi_amount {
                amount += emiAmount
            }
            
            amount += (includePCR ? getCreditReportFees() : 0)

            if isFCP {
                if let processingFees = data?.processing_fees?.get(), let fee = Double(processingFees) {
                    amount += fee
                }
                
                if let convenienceFees = data?.convenience_fees {
                    amount += convenienceFees
                }
                
                if let gstFees = data?.gst {
                    amount += gstFees
                }
                
                amount += (includeCreditShield ? getCreditShieldFees() : 0) + (includeForeclosure ? getForeClosureFees() : 0)
            }
            else {
                firstEMIChange.showInfoBtn(show: includePCR)
            }
            
            firstEMIChange.setTrailingText(text: "\(amount)".formatCurrency)
        }
        
        
        if let finalDisbursalAmt = data?.final_disbursal_amount {
            //change at final disbursal
            if isFCP {
                finalDisbursalAmtLbl.text = "\(finalDisbursalAmt)".formatCurrency
            }
            else {
                let amount = "\(finalDisbursalAmt - (includeCreditShield ? getCreditShieldFees() : 0) - (includeForeclosure ? getForeClosureFees() : 0))".formatCurrency

                finalDisbursalAmtLbl.text = amount
            }
        }

        
        var finalAmount = 0.0
        if let billAmt = data?.bill_amount?.get(), let billAmtInt = Double(billAmt) {
            finalAmount += billAmtInt
        }
        
        finalAmount += (includePCR ? getCreditReportFees() : 0)
        
        if isFCP {
            payAmtCardLbl.text = "Pay \("\(finalAmount)".formatCurrency) on \(getBillDate()) to avoid interest and platform fees!"
            
            bottomAmtLbl.text = "\(finalAmount)".formatCurrency
        }
        else {
            bottomAmtLbl.text = "\(amount!)".formatCurrency
        }
    }

    private func setDeclarationView() {
        
        let font = CustomFont.shared().GETFONT_REGULAR(16)
        let font2 = CustomFont.shared().GETFONT_MEDIUM(16)

        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I have read and agree with all terms within the ",
                                                       attributes: [.font: font]))
        
        if let link = data?.sanction_letter, !link.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Sanction Letter.",
                                                           attributes:[.link: URL(string: link)!,
                                                                       .font: font2]))
        }
        
        fullAttributedString.append(NSAttributedString(string: " I hereby submit my acceptance to the terms.",
                                                       attributes: [.font: font]))
        
        declarationTextView.linkTextAttributes = [.foregroundColor: Color.LIGHT_BLUE]
        declarationTextView.setProperties(attributedText: fullAttributedString)
        declarationTextView.delegate = self

        checkBoxButton.setCheckboxProperties()
    }
    
    @IBAction func disclamerCheckBox(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
    }
    
    @IBAction func onPressBottomAmtInfoBtn(_ sender: Any) {
        if isFCP && getButtonCheckStatus(obj: pcrReportObj) {
            popUp(htmlMsg: "<html><body><h3 style=\"color:\(Color.DARK_RED_HEX);\">Credit Report Fees</h3><p>Credit report fee of \("\(getCreditReportFees())".formatCurrency) is included in the payable amount.</p></body></html>", showClose: true)
        }
        else {
            popUp(htmlMsg: "<html><body><h3 style=\"color:\(Color.DARK_RED_HEX);\">Transaction Fees </h3><p> \(getTransactionRate())% transaction fees + GST will be applicable</p></body></html>", showClose: true)
        }
    }
    
    @IBAction func onPressFinalDisbursalBtn(_ sender: Any) {
        popUp(htmlMsg: "<html><style>table, th, td { border:0px; }</style><body><h3 style=\"color:\(Color.DARK_RED_HEX);\">Final Disbursal Amount</h3><table style=\"width:100%\"><tr><td>Loan Amount</td><td>\("\(amount!)".formatCurrency)</td></tr><tr><td/><td/></tr><tr><td>-Upfront Interest</td><td>\("\(data?.upfront_interest ?? 0)".formatCurrency)</td></tr><tr><td/><td/></tr><tr><td>-(\(getTransactionRate())% Transaction fees + GST)</td><td>\("\(data?.transaction_fee_amount ?? 0)".formatCurrency)</td></tr><tr><td/><td/></tr><tr><td><b>Final Disbursal Amount</b></td><td><b>\("\(finalDisbursalAmtLbl.text ?? "")")</b></td></tr></table></body></html>")
    }
    
    private func creditShieldPopUp(){
        self.creditShieldInfoPopUp = .fromNib()
        self.creditShieldInfoPopUp.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.creditShieldInfoPopUp.setProperties(delegate: self)
        self.view.addSubview(creditShieldInfoPopUp)
        self.creditShieldInfoPopUp.showPopup()
    }
    
    private func getPCRReportPopUp(){
        self.pcrGetReportPopup = .fromNib()
        self.pcrGetReportPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.pcrGetReportPopup.setProperties(delegate: self)
        self.view.addSubview(pcrGetReportPopup)
        self.pcrGetReportPopup.showPopup()
    }
    
    private func popUp(htmlMsg: String, showClose: Bool = false){
        self.textPopupView = .fromNib()
        self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.textPopupView.setProperties(title: "", message: htmlMsg, showCloseButton: showClose, showNextButton: false)
        self.view.addSubview(self.textPopupView)
        self.textPopupView.showPopup()
    }
    
    private func knowMorePopUp(){
        self.creditShieldKnowMorePopup = .fromNib()
        self.creditShieldKnowMorePopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.creditShieldKnowMorePopup.setProperties(delegate: self)
        self.view.addSubview(self.creditShieldKnowMorePopup)
        self.creditShieldKnowMorePopup.showPopup()
    }
}

extension GFFinalDisbursalVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if self.webPopupView == nil
            {
                self.webPopupView = .fromNib()
                self.webPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                CommonHandler.shared().homeNavController.view.addSubview(self.webPopupView)
            }
                        
            self.webPopupView.setProperties(url: URL, title: "")
            self.webPopupView.showPopup()
        }
        return false
    }
}

extension GFFinalDisbursalVC: KVCCustomViewDelegate {
    func infoButtonAction(tag: Int) {
        if tag == INFO_TAG_FIRST_EMI {
            if let emiAmount = data?.emi_amount {
                if getButtonCheckStatus(obj: pcrReportObj) {
                    if isFCP {
                        popUp(htmlMsg: "<html><body><h3 style=\"color:\(Color.DARK_RED_HEX);\">First EMI</h3>First EMI is due on \(getEMIDate()) and is inclusive of Fees and GST: \(firstEMIObj?.trailingLbl.text ?? "")<br><br>Subsequent \(tenure - 1) EMIs will be : \("\(emiAmount)".formatCurrency)<br><br>Credit Report Fees will be added in the first EMI if not paid with Bill Amount</body></html>")
                    }
                    else {
                        popUp(htmlMsg: "<html><body><h3 style=\"color:\(Color.DARK_RED_HEX);\">First EMI</h3>First EMI is due on \(getEMIDate()) and is inclusive of Credit Report Fees: \(firstEMIObj?.trailingLbl.text ?? "")<br><br>Subsequent \(tenure - 1) EMIs will be : \("\(emiAmount)".formatCurrency)</body></html>")
                    }
                }
                else {
                    popUp(htmlMsg: "<html><body><h3 style=\"color:\(Color.DARK_RED_HEX);\">First EMI</h3>First EMI is due on \(getEMIDate()) and is inclusive of Fees and GST: \(firstEMIObj?.trailingLbl.text ?? "")<br><br>Subsequent \(tenure - 1) EMIs will be :\("\(emiAmount)".formatCurrency)</body></html>")
                }
            }
        }
        else if tag == INFO_TAG_EMIR {
            popUp(htmlMsg: "<html><style> table, th, td { border:none; } </style><body><h3 style=\"color:\(Color.DARK_RED_HEX);\">Rate of Interest</h3><table style=\"width:100%\"><tr><td>Approved Amount</td><td>\("\(amount!)".formatCurrency)</td></tr><tr></tr><tr><td>Interest Payable</td><td>\("\(data?.total_interest_pay ?? 0)".formatCurrency)</td></tr><tr></tr><tr><td>Effective Yearly Rate</td> <td>\(getDecimalStringIfPresent(rate: "\(data?.effective_annual_rate ?? 0)"))%</td></tr></table></body></html>")
        }
        else if tag == INFO_TAG_CREDIT_REPORT_FEES {
            getPCRReportPopUp()
        }
        else if tag == INFO_TAG_CREDIT_SHIELD_FEES {
            knowMorePopUp()
        }
    }
    
    func checkBoxAction(tag:Int, isSelected: Bool) {
        
        if tag == CHECK_TAG_CREDIT_SHIELD_FEES {
            actionOnCheckBoxPopup(withCreditShield: isSelected)

            if !isSelected {
                creditShieldPopUp()
            }
        }
        else if tag == CHECK_TAG_PCR {
            actionOnCheckBoxPopup(withPCR: isSelected)

            if !isSelected {
                getPCRReportPopUp()
            }
        }
        else if tag == CHECK_TAG_FORECLOSURE {
            actionOnCheckBoxPopup(withForeclosure: isSelected)
        }
    }
}

extension GFFinalDisbursalVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if checkBoxButton.isSelected {
            if self.transferMode == .Bank {
                let popupView: BankAccVerificationView = .fromNib()
                popupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, response: self.response)
                self.view.addSubview(popupView)
            }
            else {
                confirmLOCWithdrawal()
            }
        }
        else {
            CommonAlert.shared().showAlert(message: "Please accept terms and condition")
        }
    }
    
    /*
     Request =======>>>> tenure=30&transfer_to=bank&mode=locWithdrawalConfirm&amount=1000
     //FCP request with credit shield and credit report fees opt
     Request =======>>>> {is_fcp=true, mode=locWithdrawalConfirm, amount=1000, max_amount=89.0, credit_report_fees=40.0, transfer_to=bank, tenure=30, early_foreclosure_fee=0.0}
     //Non FCP request with credit shield opt and credit report fees not opt
     Request =======>>>> {is_fcp=false, mode=locWithdrawalConfirm, amount=1000, max_amount=89.0, credit_report_fees=0, transfer_to=bank, tenure=30, early_foreclosure_fee=0.0}
     Response =======>>>> {"msg":"Your loan has been disbursed","status":"DISBURED","is_user_rating":0,"rating_type":"CardLoad"}
     */
    
    private func confirmLOCWithdrawal() {
        
        var param: [String: Any] = ["mode"                  : "locWithdrawalConfirm",
                                    "amount"                : amount!,
                                    "tenure"                : tenure!,
                                    "transfer_to"           : transferMode.rawValue,
                                    "early_foreclosure_fee" : 0.0,
                                    "is_fcp"                : isFCP]
              
        if getButtonCheckStatus(obj: creditShieldObj) {
            param["max_amount"] = getCreditShieldFees()
        }
        else {
            param["max_amount"] = 0
        }
        
        let isPCRSelected = getButtonCheckStatus(obj: pcrReportObj)

        if isPCRSelected {
            param["credit_report_fees"] = getCreditReportFees()
            param["plan_id"]            = CommonUtils.shared().getValidatedString(string: self.data?.plan_id?.get())
        }
        else {
            param["credit_report_fees"] = 0
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" || status.lowercased() == "disbured" {
                    
                    let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
                    
                    if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                        var options = TYOptions()
                        
                        options.onButtonAction = {
                            if isPCRSelected {
                                CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
                                
                                // Delay execution of block
                                // Remove Get Funds Screens from navigation stack after delay so that when user moves to PCRScoreVC and click back button, user lands on DashboardVC screen
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                    DispatchQueue.main.async {
                                        var vcs = CommonHandler.shared().homeNavController.viewControllers
                                        for controller in vcs.reversed() {
                                            if controller.isKind(of: GFSelectAmountVC.self) || controller.isKind(of: GFTenureVC.self) || controller.isKind(of: GFFinalDisbursalVC.self) || controller.isKind(of: ThankYouVC.self) {
                                                vcs.remove(at: vcs.firstIndex(of: controller)!)
                                            }
                                        }
                                        CommonHandler.shared().homeNavController.viewControllers = vcs
                                    }
                                }
                                
                                Webservices.shared().fetchLoginData { isSuccess in
                                    if isSuccess {
                                        //Refresh Dashboard Card - PCR Banner
                                        if let vc = CommonUtils.shared().getSpecificVC(targetClass: DashboardVC.self, navController: CommonHandler.shared().currentNavController) as? DashboardVC {
                                            vc.setupCardCarouselData()
                                        }
                                    }
                                }
                            }
                            else {
                                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                                    menuVC.moveToHomeVC(refreshLOC: true)
                                }
                            }
                        }
                        
                        options.title = "Congratulations!"
                        
                        let attributedText = NSMutableAttributedString()

                        if self.transferMode == .Bank {
                            attributedText.append(NSMutableAttributedString(string: "Funds will be transferred to your bank account shortly", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(25)]))
                        }
                        else if self.transferMode == .AmazonPay {
                            attributedText.append(NSMutableAttributedString(string: "We have successfully transferred \(self.amount!) to your Amazon Pay account", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(25)]))
                        }
                                                
                        if isPCRSelected {
                            attributedText.append(NSMutableAttributedString(string: "\n\n\n\nWe have also fetched your credit report", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(22)]))

                            options.buttonTitle = "Download Credit Report"
                            options.nextButtonWidthMultiplier = 0.85
                        }
                        else {
                            options.buttonTitle = "Go to Home"
                        }

                        options.subtitle = attributedText
                        options.logoImage = self.transferMode == .AmazonPay ? "success_green" : "trophy"
                        options.showJourneyHeader = false
                        vc.setData(config: options)
                        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                    }
                    
                    let analyticsParam = [AnalyticsParameterCurrency : "INR",
                                             AnalyticsParameterValue : "\(self.amount!)"]
                    
                    Analytics.logEvent(AnalyticsEventPurchase, parameters: analyticsParam)
                    
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "loc_pull", parameters: analyticsParam)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            CommonHandler.shared().handleLOCErrors(responseObj: responseObj, bgView: self.view)
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension GFFinalDisbursalVC: CreditShieldDelegate {
    func getBenefitButtonAction(tag: Int) {
        creditShieldObj?.getCheckBox().isSelected = true
        actionOnCheckBoxPopup(withCreditShield: true)
    }
}

extension GFFinalDisbursalVC: GFPCRGetReportPopupDelegate {
    func getReportButtonAction(tag: Int) {
        pcrReportObj?.getCheckBox().isSelected = true
        actionOnCheckBoxPopup(withPCR: true)
    }
}

extension GFFinalDisbursalVC: GFCSPopupDelegate {
    func onClickKnowMore(){
        creditShieldObj?.getCheckBox().isSelected = true
        actionOnCheckBoxPopup(withCreditShield: true)
    }
}

extension GFFinalDisbursalVC: BankAccVeriViewDelegate {
    func confirmAction() {
        confirmLOCWithdrawal()
    }
}
