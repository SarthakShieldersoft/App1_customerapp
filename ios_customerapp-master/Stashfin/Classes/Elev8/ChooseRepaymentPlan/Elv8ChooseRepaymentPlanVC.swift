//
//  Elv8ChooseRepaymentPlanVC.swift
//  Stashfin
//
//  Created by Mac on 04/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit
import Firebase

class KeyValueInfoCheckModel {
    let leadingText: String
    let trailingText: String
    let isAmountBold: Bool?
    let showInfoBtn: Bool?
    let delegate: KVCCustomViewDelegate?
    let showCheckBox: Bool?
    let isCheckBoxSelected: Bool?
    let infoTag:Int?
    let checkBoxTag:Int?
    let separatorHide: Bool?
    let chargeType: ChargeType?
    
    init(leadingText: String, trailingText: String, chargeType: ChargeType, isAmountBold: Bool? = nil, showInfoBtn: Bool? = nil,delegate: KVCCustomViewDelegate? = nil, showCheckBox: Bool? = nil, isCheckBoxSelected: Bool? = true, infoTag:Int? = nil, checkBoxTag:Int? = nil, separatorHide: Bool? = nil) {
        self.leadingText = leadingText
        self.trailingText = trailingText
        self.isAmountBold = isAmountBold
        self.showInfoBtn = showInfoBtn
        self.delegate = delegate
        self.showCheckBox = showCheckBox
        self.isCheckBoxSelected = isCheckBoxSelected
        self.infoTag = infoTag
        self.checkBoxTag = checkBoxTag
        self.separatorHide = separatorHide
        self.chargeType = chargeType
    }
}

class Elv8ChooseRepaymentPlanVC: UIViewController {
    
    private var plan: Elv8ModelClasses.Elv8HomeModel.PlansDetails!
    
    @IBOutlet weak var pcrLbl: UILabel!
    @IBOutlet weak var topView: WhichRepaymentTopView!
    @IBOutlet weak var amountTopLabel: UILabel!
    @IBOutlet weak var sliderView: Elv8EMISliderView!
    @IBOutlet weak var totalAmountView: TotalPayableAmountSubView!
    @IBOutlet weak var payYourEMILabel: UILabel!
    @IBOutlet weak var emiStackView: UIStackView!
    @IBOutlet weak var emiSubStackView: UIStackView!
    @IBOutlet weak var emiSubStackHeight: NSLayoutConstraint!
    @IBOutlet weak var emiSubView: EMISubView!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
    @IBOutlet weak var checkBox2Button: UIButton!
    @IBOutlet weak var declaration2TextView: NonSelectableLinkTextView!
    @IBOutlet weak var getStashCashView: UIView!
    @IBOutlet weak var getStashCashLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var webPopupView: WebPagePopup!
    private var repayPopupView: Elv8ChooseRepayFeePopup!
    private var confirmPopupView: Elv8RepayPlanConfirmPopup!
    private var selectedRepayPlan: Elv8ModelClasses.Elv8HomeModel.PlansDetails.RepaymentPlanInfo!
    private var elevateHomeModel: Elv8ModelClasses.Elv8HomeModel!
    private var pcrGetReportPopup: GFPCRGetReportPopup!
    
    private var emiListData: [Elv8ModelClasses.EMIModel] = []
    private var emiCount = 1
    private var approvedAmount = 0.0
    private var loanAmount = "0"
    private var totalInterest = 0.0
    private var totalFee = 0.0
    private var totalPayableAmount = 0.0
    private var maxAmount = 0.0
    private var creditReportFees = 0.0
    private var planID = ""
    
    private let pcrInfoTag      = 1001
    private let pcrCheckTag     = 1002
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Choose Repayment Plan", showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, showReferIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(plan: Elv8ModelClasses.Elv8HomeModel.PlansDetails) {
        self.plan = plan
    }
    
    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        updateAmount()
        
        setDeclarationView()
        setDeclaration2View()
        setStashCashLabel()
        
        sliderView.setProperties(repayPlanInfo: self.plan.repayment_plan_info, delegate: self)
        sliderView.setCornerRadius()
        
        if let model = sliderView.model {
            topView.setupView(levelInfo: self.plan.level_info, model: model)
            topView.showPopup()
        }
        
        showPCRLbl()
        pcrLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        buttonView.setProperties(nextBtnTitle: "Get Loan", delegate: self)
    }
    
    private func setPayableAmountView(totalPayableAmount: Double, approvedAmount: Double, fee: Double, showInfoIcon: Bool, feeTitle: String) {
        
        if let interest = selectedRepayPlan?.total_interest {
            totalInterest = interest
        }
        else {
            if let emiInterest = selectedRepayPlan?.emi_interest, !emiInterest.isEmpty, let interest = Double(emiInterest) {
                totalInterest = interest
            }
        }
        
        totalAmountView.setCornerRadius()
        
        totalAmountView.setData(totalAmount: totalPayableAmount,
                                emiNumber: ("\(emiCount)", "Number of EMIs"),
                                approvedAmount: ("\(approvedAmount)".formatCurrency, "Approved Amount"),
                                interest: ("\(totalInterest)".formatCurrency, "Interest"),
                                fee: ("\(fee)".formatCurrency, feeTitle),
                                amount: (loanAmount.formatCurrency, "Disbursal Amount"),
                                showInfoIcon: showInfoIcon,
                                delegate: self)
    }
    
    private func setPayEMIView() {
        var emiTenure = 0
        var emiAmount = 0.0
        
        if let emi_tenure = selectedRepayPlan?.emi_tenure, let EMITenure = Int(emi_tenure) {
            emiTenure = EMITenure
        }
        
        if let emi_amount = selectedRepayPlan?.emi_amount, let EMIAmount = Double(emi_amount) {
            emiAmount = EMIAmount
        }
        
        if maxAmount >= 0 {
            emiAmount += maxAmount/Double(emiCount)
        }
        
        payYourEMILabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        payYourEMILabel.text = "Pay your 1st EMI after \(emiTenure) days"
        
        emiStackView.setCornerRadius()
        
        emiSubView.setProperties()
        emiSubView.setData(number: "EMI Number", date: "EMI Date", amount: "EMI Amount", textColor: .white, bgColor: Color.DARK_RED, hideDevider: true)
        
        emiSubStackView.removeFullyAllArrangedSubviews()
        emiSubStackHeight.constant = CGFloat(40 * emiCount)
        
        emiListData.removeAll()
        
        for i in 1...emiCount {
            let numberOfDays = emiTenure * i
            let nextEMIDate = Date().getFutureDateBy(days: numberOfDays)
            let date = nextEMIDate.getFormatedDateString(outputFormat: Constants.DATE_FORMAT_VIEW)
            
            let emiModel = Elv8ModelClasses.EMIModel(number: "\(CommonUtils.shared().getFormattedDay(day: i)) EMI", date: date, amount: "\(Int(emiAmount))".formatCurrency)
            
            emiListData.append(emiModel)
            
            let emiView = EMISubView()
            emiView.setProperties()
            emiView.setData(number: emiModel.number, date: emiModel.date, amount: emiModel.amount)
            emiSubStackView.addArrangedSubview(emiView)
        }
    }
    
    private func setStashCashLabel() {
        getStashCashView.setCornerRadius()
        
        getStashCashLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        if let amount = self.plan.level_info?.cashback_offer_amount, let totalAmount = Int(amount), totalAmount > 0 {
            getStashCashLabel.text = "Hurry! Get \(totalAmount) Stashcash instantly on timely repayment."
        }
        else {
            getStashCashView.isHidden = true
        }
    }
    
    private func updateAmount() {
        if let amount = self.plan.level_info?.offered_amount {
            loanAmount = amount
            
            let attributedString = NSMutableAttributedString()
            
            attributedString.append(NSAttributedString(string: "Loan Amount",
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(20)]))
            
            attributedString.append(NSAttributedString(string: "\n"+loanAmount.formatCurrency,
                                                       attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(30)]))
            
            amountTopLabel.attributedText = attributedString
        }
    }
    
    @IBAction func checkBoxButtonClicked(_ sender: UIButton) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
        
        if !checkBoxButton.isSelected {
            showCreditShieldPopup()
        }
        
        updateCreditShieldInfo()
    }
    
    @IBAction func checkBox2ButtonClicked(_ sender: Any) {
        checkBox2Button.isSelected = !checkBox2Button.isSelected
    }
    
    private func setDeclarationView() {
        
        let font1 = CustomFont.shared().GETFONT_REGULAR(14)
        let font2 = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I agree to the ",
                                                       attributes: [.font: font1]))
        
        fullAttributedString.append(NSAttributedString(string: "Terms & Conditions",
                                                       attributes:[.link: URL(string: "https://stashfin.com/prepaid_terms_and_conditions")!,
                                                                   .font: font2]))
        
        fullAttributedString.append(NSAttributedString(string: " to avail the ",
                                                       attributes: [.font: font1]))
        
        fullAttributedString.append(NSAttributedString(string: "Stashfin Credit Shield",
                                                       attributes: [.font: font2]))
        
        fullAttributedString.append(NSAttributedString(string: " pack ",
                                                       attributes: [.font: font1]))
        
        fullAttributedString.append(NSAttributedString(string: "Know More",
                                                       attributes: [.link: URL(string: "KnowMore")!,
                                                                    .font: font2,
                                                                    .foregroundColor: Color.DARK_RED]))
        
        declarationTextView.linkTextAttributes = [.foregroundColor: Color.DARK_RED]
        declarationTextView.setProperties(attributedText: fullAttributedString)
        declarationTextView.delegate = self
        
        checkBoxButton.setCheckboxProperties(isSelected: true)
    }
    
    private func setDeclaration2View() {
        
        let font = CustomFont.shared().GETFONT_REGULAR(14)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I have read and agree with all terms within the ",
                                                       attributes: [.font: font]))
        
        if let links = StoredData.shared().elv8DataModel?.agreement_links, let link = links.sanction_letter_new, !link.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Sanction Letter.",
                                                           attributes:[.link: URL(string: link)!,
                                                                       .font: font]))
        }
        
        fullAttributedString.append(NSAttributedString(string: " I hereby submit my acceptance to the terms.",
                                                       attributes: [.font: font]))
        
        declaration2TextView.linkTextAttributes = [.foregroundColor: Color.DARK_RED]
        declaration2TextView.setProperties(attributedText: fullAttributedString)
        declaration2TextView.delegate = self
        
        checkBox2Button.setCheckboxProperties()
    }
    
    private func showConfirmationPopup() {
        var totalTenure = "0"
        
        if let tenure = selectedRepayPlan?.total_tenure {
            totalTenure = tenure
        }
        
        self.confirmPopupView = .fromNib()
        self.confirmPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.confirmPopupView.setProperties(model: Elv8RepayPlanConfirmPopup.DataModel(loanAmount: loanAmount,
                                                                                       totalTenure: totalTenure,
                                                                                       approvedAmount: approvedAmount,
                                                                                       totalInterest: totalInterest,
                                                                                       totalPayableAmount: totalPayableAmount,
                                                                                       totalFee: totalFee),
                                            levelInfo: self.plan.level_info,
                                            delegate: self,
                                            emiListData: self.emiListData)
        
        CommonHandler.shared().homeNavController.view.addSubview(self.confirmPopupView)
        self.confirmPopupView.showPopup()
    }
    
    private func updateCreditShieldInfo() {
        if let selectedRepayPlan = selectedRepayPlan {
            var showInfoIcon = false
            var feeTitle = "Fee"
            
            if let amount = selectedRepayPlan.total_payable_amt, let totalAmount = Double(amount) {
                totalPayableAmount = totalAmount
            }
            if let amount = selectedRepayPlan.total_amount, let totalAmount = Double(amount) {
                approvedAmount = totalAmount
            }
            if let amount = selectedRepayPlan.platform_fee, let totalAmount = Double(amount) {
                totalFee = totalAmount
            }
            
            if let amount = selectedRepayPlan.max_amount, let max_amount = Double(amount), max_amount > 0, checkBoxButton.isSelected {
                maxAmount = max_amount
                totalPayableAmount += maxAmount
                approvedAmount += maxAmount
                totalFee += maxAmount
                
                showInfoIcon = true
            }
            else {
                maxAmount = 0
                
                if let _ = getCreditReportFees() {
                    showInfoIcon = true
                }
                else {
                    feeTitle = "Platform Fee"
                    showInfoIcon = false
                }
            }
            
            setPayableAmountView(totalPayableAmount: totalPayableAmount, approvedAmount: approvedAmount, fee: totalFee, showInfoIcon: showInfoIcon, feeTitle: feeTitle)
            
            setPayEMIView()
        }
    }
    
    private func getCreditReportFees() -> Double? {
        if let amount = selectedRepayPlan.credit_report_fees?.get(), let amountDouble = Double(amount), amountDouble > 0 {
            return amountDouble
        }
        
        return nil
    }
    
    private func showPCRLbl(show: Bool = true) {
        if let fees = getCreditReportFees(), show {
            pcrLbl.text = "Credit Report Fees is a one time payment charged only with first EMI"
            creditReportFees = fees
            planID = CommonUtils.shared().getValidatedString(string: selectedRepayPlan.plan_id?.get())
        }
        else {
            pcrLbl.text = ""
            creditReportFees = 0
            planID = ""
        }
    }
    
    private func showPCRGetReportPopUp(){
        self.pcrGetReportPopup = .fromNib()
        self.pcrGetReportPopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.pcrGetReportPopup.setProperties(delegate: self)
        CommonHandler.shared().homeNavController.view.addSubview(pcrGetReportPopup)
        self.pcrGetReportPopup.showPopup()
    }
    
    private func showCreditShieldPopup() {
        let loanProtection: GFLoanProtectionPopup! = .fromNib()
        if let data = StoredData.shared().elv8DataModel {
            loanProtection.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(loanProtection)
            loanProtection.setProperties(insuranceTitle: data.insurance_title, insuranceDescList: data.insurance_desc, delegate: self)
            loanProtection.showPopup()
        }
    }
}

extension Elv8ChooseRepaymentPlanVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if checkBox2Button.isSelected {
            showConfirmationPopup()
        }
        else {
            CommonAlert.shared().showAlert(message: "Please accept terms and condition")
        }
    }
}

extension Elv8ChooseRepaymentPlanVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if URL.absoluteString == "KnowMore" {
            showCreditShieldPopup()
        }
        else {
            if !URL.absoluteString.isEmpty
            {
                if self.webPopupView == nil
                {
                    self.webPopupView = .fromNib()
                    self.webPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                    CommonHandler.shared().currentNavController.view.addSubview(self.webPopupView)
                }
                
                self.webPopupView.setProperties(url: URL, title: "")
                self.webPopupView.showPopup()
            }
        }
        return false
    }
}

extension Elv8ChooseRepaymentPlanVC: RepayPlanConfirmPopupDelegate {
    func confirmCallBack() {
        let param: [String: Any] = ["mode"                      : "elv8_save_selected_plan",
                                    "repayment_plan_id"         : CommonUtils.shared().getValidatedString(string: self.selectedRepayPlan?.id),
                                    "level_id"                  : CommonUtils.shared().getValidatedString(string: self.plan.level_info?.id),
                                    "disbursal_mode"            : 1,
                                    "virtual_card_disbursal"    : self.plan.level_info?.virtual_card_disbursal ?? 0,
                                    "max_amount"                : self.maxAmount,
                                    "credit_report_fees"        : self.creditReportFees,
                                    "plan_id"                   : self.planID]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    Webservices.shared().fetchLoginData { isSuccess in
                        if isSuccess {
                            CommonHandler.shared().navigationHandleBasedOnLoginData()
                        }
                    }
                    
                    let analyticsParam = [AnalyticsParameterCurrency : "INR",
                                             AnalyticsParameterValue : "\(self.totalPayableAmount)"]
                    
                    Analytics.logEvent(AnalyticsEventPurchase, parameters: analyticsParam)
                    
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "elv8_12_btn_pop_confirm_plan", parameters: analyticsParam)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension Elv8ChooseRepaymentPlanVC : GFLoanProtectionPopupDelegate {
    func getProtectionButtonAction(tag: Int) {
        if checkBoxButton.isSelected == false {
            checkBoxButtonClicked(checkBoxButton)
        }
    }
}

extension Elv8ChooseRepaymentPlanVC : Elv8EMISliderViewDelegate {
    func selectedEMIPlan(repayPlan: Elv8ModelClasses.Elv8HomeModel.PlansDetails.RepaymentPlanInfo, emiCount: Int) {
        self.selectedRepayPlan = repayPlan
        self.emiCount = emiCount
        
        updateCreditShieldInfo()
    }
}

extension Elv8ChooseRepaymentPlanVC : TPASubViewDelegate {
    func infoButtonAction() {
        var arr = [KeyValueInfoCheckModel]()
        
        if let amount = selectedRepayPlan?.platform_fee {
            arr.append(KeyValueInfoCheckModel(leadingText: "Platform Fee", trailingText: "\(amount.formatCurrency)", chargeType: ChargeType.Processing_Fees))
        }
        
        if let amount = selectedRepayPlan.max_amount, let max_amount = Double(amount), max_amount > 0, checkBoxButton.isSelected {
            arr.append(KeyValueInfoCheckModel(leadingText: "Credit Shield", trailingText: amount.formatCurrency, chargeType: ChargeType.Credit_Shield_Fees))
        }
        
        if let fees = getCreditReportFees() {
            arr.append(KeyValueInfoCheckModel(leadingText: "Credit Report Fees", trailingText: "\(fees)".formatCurrency, chargeType: ChargeType.PCR, showInfoBtn: true, delegate:self, showCheckBox: true, isCheckBoxSelected: self.creditReportFees != 0, infoTag: pcrInfoTag, checkBoxTag: pcrCheckTag))
        }
        
        if self.repayPopupView == nil {
            self.repayPopupView = .fromNib()
            self.repayPopupView.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, arrList: arr)
            self.view.addSubview(self.repayPopupView)
        }
        else {
            self.repayPopupView.reloadData(arrList: arr)
        }
        
        self.repayPopupView.showPopup()
    }
}

extension Elv8ChooseRepaymentPlanVC: KVCCustomViewDelegate {
    func infoButtonAction(tag: Int) {
        if tag == pcrInfoTag {
            showPCRGetReportPopUp()
        }
    }
    
    func checkBoxAction(tag: Int, isSelected: Bool) {
        if tag == pcrCheckTag {
            showPCRLbl(show: isSelected)
            
            if !isSelected {
                showPCRGetReportPopUp()
            }
        }
    }
}

extension Elv8ChooseRepaymentPlanVC: GFPCRGetReportPopupDelegate {
    func getReportButtonAction(tag: Int) {
        showPCRLbl()
        repayPopupView.getObject(type: ChargeType.PCR)?.checkBoxBtn.isSelected = true
    }
}
