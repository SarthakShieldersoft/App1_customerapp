//
//  CardEMIDetailVC.swift
//  Stashfin
//
//  Created by Mac on 08/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class CardEMIDetailVC: UIViewController {
    
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var billDateView: UIView!
    @IBOutlet weak var billDateStaticLabel: UILabel!
    @IBOutlet weak var billDateLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var orLabel: UILabel!
    
    @IBOutlet weak var emiDetailView: UIView!
    @IBOutlet weak var emiTitleLabel: UILabel!
    @IBOutlet weak var monthLabel: UILabel!
    @IBOutlet weak var roiLabel: UILabel!
    @IBOutlet weak var emiDateLabel: UILabel!
    @IBOutlet weak var monthlyEmiLabel: UILabel!
    @IBOutlet weak var totalPaymentLabel: UILabel!
    @IBOutlet weak var processingFeeLabel: UILabel!
    
    @IBOutlet weak var impsSubView: UIView!
    @IBOutlet weak var accountNumberLabel: UILabel!
    @IBOutlet weak var ifscCodeLabel: UILabel!
    
    @IBOutlet weak var disbursalView: UIView!
    @IBOutlet weak var creditShieldView: UIView!
    
    @IBOutlet weak var detailTextView: NonSelectableLinkTextView!
    @IBOutlet weak var agreementTextView: NonSelectableLinkTextView!
    @IBOutlet weak var agreementTextView2: NonSelectableLinkTextView!
    
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var checkBoxButton2: UIButton!
    
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var infoButtonWidth: NSLayoutConstraint!
    private var infoPopupView: FeeDetailsPopupView!
    private var creditShieldInfoPopUp: CreditShieldInfoPopUp!
    private var chargeArray = [KeyValueModel]()
    private var webPopupView: WebPagePopup!

    private var response: [String: Any]!
    private var isBillingCustomer = false
    private var isFromIMPS = false
    private var isFromAmazonPay = false
    private var maxAmount : Int?
    private var textPopupView: CustomPopupView!
    private var feeTitle: String!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            if isFromIMPS {
                CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_IMPS_CONFIRM.rawValue
                
                header.setTitleWith(line1: "Instant Bank Transfer", showBack: true, showMenu: false, showCallButton: (StoredData.shared().mobileNumberStashFin != nil))
            }
            else if isFromAmazonPay {
                CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_IMPS_CONFIRM.rawValue
                
                header.setTitleWith(line1: "Transfer to Amazon Pay", showBack: true, showMenu: false, showCallButton: (StoredData.shared().mobileNumberStashFin != nil))
            }
            else {
                CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_CONFIRM_PAGE.rawValue
                
                header.setTitleWith(line1: "Load My Card", showBack: true, showMenu: false, showCallButton: (StoredData.shared().mobileNumberStashFin != nil))
            }
        }
        
        CommonHandler.shared().showFloatingButton()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(response: [String: Any], isFromIMPS: Bool, isFromAmazonPay: Bool, isBillingCustomer: Bool) {
        self.response = response
        self.isFromIMPS = isFromIMPS
        self.isFromAmazonPay = isFromAmazonPay
        self.isBillingCustomer = isBillingCustomer
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
#if STASHFIN
        feeTitle = "Platform Fees"
#elseif SENTINEL
        feeTitle = "Transaction Fees"
#endif
        
        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        let font = CustomFont.shared().GETFONT_REGULAR(17)
        let smallfont = CustomFont.shared().GETFONT_REGULAR(14)
        
        setBottomAmountView()
        
        if isBillingCustomer {
            billDateView.layer.cornerRadius = 5
            billDateView.layer.masksToBounds = true
            billDateView.layer.borderColor = UIColor.white.cgColor
            billDateView.layer.borderWidth = 1
            
            billDateStaticLabel.font = font
            billDateStaticLabel.textColor = Color.DARK_RED
            billDateStaticLabel.text = "Bill Date"
            
            billDateLabel.font = font
            
            billDateLabel.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: (CommonUtils.shared().getValidatedString(string: response["bill_date"])))
            
            descLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
            descLabel.text = "Pay \(CommonUtils.shared().getValidatedString(string: response["requested_amount"]).formatCurrency) | by \(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: (CommonUtils.shared().getValidatedString(string: response["bill_date"])))) | @ 0% interest"
            
            orLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            orLabel.layer.masksToBounds = true
            orLabel.layer.cornerRadius = 15
            orLabel.text = "OR"
            
            let emiTitleAttributedString = NSMutableAttributedString()
            
            if isFromIMPS {
                orLabel.isHidden = true
                
                emiTitleAttributedString.append(NSAttributedString(string: "If you're unable to pay by your Bill Date, your amount will automatically get converted into EMIs", attributes:[.font: smallfont]))
            }
            else {
                emiTitleAttributedString.append(NSAttributedString(string: "EMI Details", attributes: [.font: boldFont]))
                emiTitleAttributedString.append(NSAttributedString(string: " (if unpaid by Bill Date)", attributes: [.font: smallfont]))
                emiTitleAttributedString.append(NSAttributedString(string: "\nDon't worry, we will convert the amount into easy installments of your choice if you're unable to pay by your Bill Date", attributes:[.font: smallfont]))
            }
            emiTitleLabel.attributedText = emiTitleAttributedString
        }
        
        // EMI View
        
        emiDetailView.layer.cornerRadius = 10
        
        let tenure = response["tenure"] as? Int ?? 0
        
        setupEMIDetailLabels(line1: "\(CommonUtils.shared().getValidatedString(string: tenure))", line2: "Months", label: monthLabel)
        setupEMIDetailLabels(line1: "\(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: (CommonUtils.shared().getValidatedString(string: response["emi_date"]))))", line2: "EMI Date", label: emiDateLabel)
        setupEMIDetailLabels(line1: "\(CommonUtils.shared().getValidatedString(string: response["net_amount_payable"]))".formatCurrency, line2: "Total Payment", label: totalPaymentLabel)
        setupEMIDetailLabels(line1: "\(CommonUtils.shared().getValidatedString(string: response["rate_of_interest"]))%", line2: "Rate of Interest Per Month", label: roiLabel)
        setupEMIDetailLabels(line1: "\(CommonUtils.shared().getValidatedString(string: response["emi_amount"]))".formatCurrency, line2: "Monthly EMI", label: monthlyEmiLabel)
        setupEMIDetailLabels(line1: "\(setProcessingFees())".formatCurrency, line2: feeTitle, label: processingFeeLabel)
        impsSubView.isHidden = !isFromIMPS
        
        if isFromIMPS {
            setupEMIDetailLabels(line1: CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.account_no), line2: "Account Number", label: accountNumberLabel)
            
            setupEMIDetailLabels(line1: CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.ifsc_code), line2: "IFSC Code", label: ifscCodeLabel)
        }
        
        // Disbursal View
        disbursalView.layer.cornerRadius = 10

#if STASHFIN
        checkBoxButton2.setCheckboxProperties(isSelected: false)
        creditShieldCheckBoxClicked(checkBoxButton2)

        if let _ = response["max_amount"] as? Int {
            setCreditShieldView()
        }
        else{
            creditShieldView.isHidden = true
        }
#elseif SENTINEL
        creditShieldView.isHidden = true
        self.maxAmount = nil
        
        setTopHeaderAmount(amount: response["final_disbursal_amount"] as? Int)
#endif
        
        checkBoxButton.setCheckboxProperties()
        setTermsAgreementView()
        buttonView.setProperties(nextBtnTitle: "Confirm", delegate: self)
    }
    
    private func setProcessingFees() -> Double {
        chargeArray.removeAll()
        var totalAmount = 0.0
        var serviceCharge = 0.0
        var gst = 0.0
        var upfrontCharge = 0.0
        var csAmount = 0
        
        if let charge = response["processing_fees"] as? Double {
            serviceCharge = charge
        }
        
        if let charge = response["gst"] as? Double {
            gst = charge
        }
        
        if let charge = response["upfront_interest"] as? Double {
            upfrontCharge = charge
        }
        
        if let creditShieldAmount = maxAmount {
            csAmount = creditShieldAmount
        }
        
        if upfrontCharge > 0 || serviceCharge > 0 {
            if isBillingCustomer {
                chargeArray.append(KeyValueModel(field: feeTitle, value: "\(serviceCharge)".formatCurrency))
                if upfrontCharge > 0 {
                    chargeArray.append(KeyValueModel(field: "Upfront Charges", value: "\(upfrontCharge)".formatCurrency))
                }
                
                chargeArray.append(KeyValueModel(field: "GST", value: "\(gst)".formatCurrency))
                
                if let creditShieldValue = maxAmount {
                    chargeArray.append(KeyValueModel(field: "Credit Shield", value: "\(creditShieldValue)".formatCurrency))
                }
                
                chargeArray.append(KeyValueModel(field: "*Processing charges,if applicable,to be deducted by Akara Capital Advisors Private Limited", value: ""))
            }
            else {
                chargeArray.append(KeyValueModel(field: "Service Charges", value: "\(serviceCharge)".formatCurrency))
                chargeArray.append(KeyValueModel(field: "GST", value: "\(gst)".formatCurrency))
                
                if upfrontCharge > 0 {
                    chargeArray.append(KeyValueModel(field: "Upfront Charges", value: "\(upfrontCharge)".formatCurrency))
                }
                
                if let creditShieldValue = maxAmount {
                    chargeArray.append(KeyValueModel(field: "Credit Shield", value: "\(creditShieldValue)".formatCurrency))
                }
            }
        }
        else {
            self.infoButtonWidth.constant = 0
        }
        
        totalAmount = serviceCharge + gst + upfrontCharge + Double(csAmount)
        
        return totalAmount
    }
    
    private func setupEMIDetailLabels(line1: String, line2: String, label: UILabel) {
        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        let font = CustomFont.shared().GETFONT_REGULAR(14)
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: line1, attributes: [.font: boldFont]))
        attributedString.append(NSAttributedString(string: "\n\(line2)", attributes: [.font: font]))
        
        label.attributedText = attributedString
    }
    
    private func setCreditShieldView(){
        
        let font = CustomFont.shared().GETFONT_REGULAR(16)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I agree to the ",
                                                       attributes: [.font: font]))
        
        fullAttributedString.append(NSAttributedString(string: "Terms and Conditions",
                                                              attributes:[.link: URL(string: "https://stashfin.com/prepaid_terms_and_conditions")!,
                                                                          .font: font]))

        fullAttributedString.append(NSAttributedString(string: " to avail the Stash Credit Shield pack ",
                                                       attributes: [.font: font]))
        
        fullAttributedString.append(NSAttributedString(string: "Know More",
                                                              attributes:[.link: URL(string: "KnowMore")!,
                                                                          .font: font]))

        agreementTextView2.delegate = self
        agreementTextView2.setProperties(attributedText: fullAttributedString)
    }
    
    private func setTermsAgreementView() {
        let font = CustomFont.shared().GETFONT_REGULAR(16)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I have read and agree with all terms within the ",
                                                       attributes: [.font: font]))
        
        
        if let link = response["sanction_letter"] as? String, !link.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Sanction Letter.",
                                                           attributes:[.link: URL(string: link)!,
                                                                       .font: font]))
        }
        
        fullAttributedString.append(NSAttributedString(string: " I hereby submit my acceptance to the terms.",
                                                       attributes: [.font: font]))

        agreementTextView.setProperties(attributedText: fullAttributedString)
    }
    
    
    @IBAction func infoButtonClicked(_ sender: Any) {
        self.infoPopupView = .fromNib()
        self.infoPopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, title: feeTitle, arrList: chargeArray)
        self.view.addSubview(self.infoPopupView)
        self.infoPopupView.showPopup()
    }
    
    private func confirmLOCWithdrawal() {
        
        var param: [String: Any] = ["mode"      : "locWithdrawalConfirm",
                                    "amount"    : CommonUtils.shared().getValidatedString(string: response["requested_amount"]),
                                    "tenure"    : CommonUtils.shared().getValidatedString(string: response["tenure"])]
        
        if isFromIMPS {
            param["transfer_to"] = "bank"
        }
        else if isFromAmazonPay {
            param["transfer_to"] = "amazonpay"
        }
        
        if checkBoxButton2.isSelected, maxAmount != nil {
            param["max_amount"] = maxAmount
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" || status.lowercased() == "disbured" {
                    
                    if self.isFromIMPS || self.isFromAmazonPay {
                        let amount = CommonUtils.shared().getValidatedString(string: self.response["requested_amount"]).formatCurrency

                        self.showSuccessScreen(amount: amount)
                    }
                    else {
                        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)

                        //SA-2466
//                        if StoredData.shared().loginDataModel?.telegram_registered == false {
//                            if let vc = st.instantiateViewController(withIdentifier: "TelegramLoadCardSuccessVC") as? TelegramLoadCardSuccessVC{
//                                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
//                            }
//                        }
//                        else {
                            if let vc = st.instantiateViewController(withIdentifier: "LoadCardSuccessVC") as? LoadCardSuccessVC {
                                vc.setData(response: self.response, isBillingCustomer: self.isBillingCustomer)
                                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                            }
//                        }
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                if self.isFromAmazonPay, error.lowercased().contains("invalid amazon pay customer") {
                    //Error =======>>>>     {"error":"Invalid Amazon pay customer Error code (LOC_101)","error_code":"LOC_101","mode":"locWithdrawalConfirm"}
                    
                    let popup: AmazonNotRegisterPopUp = .fromNib()
                    popup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                    popup.setProperties()
                    self.view.addSubview(popup)
                    popup.showPopup()
                }
                else {
                    CommonAlert.shared().showAlert(message: error)
                }
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func showSuccessScreen(amount: String) {
        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "IMPSSuccessVC") as? IMPSSuccessVC {
            var options = IMPSOptions()
            
            options.onButtonAction = {
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                    menuVC.moveToHomeVC(refreshLOC: true)
                }
            }
                        
            options.title = "Congratulations!"
            options.subtitle = self.isFromIMPS ? "Your funds will be transferred to your Bank Account in the next few minutes" : "We have successfully transferred \(amount) to your Amazon Pay account"
            options.buttonTitle = self.isFromIMPS ? "Continue" : "Go to Home"
            options.logoImage = self.isFromIMPS ? "thankyou_round" : "success_green"
            vc.setData(config: options)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func checkBoxClicked(_ sender: UIButton) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
    }
    
    @IBAction func creditShieldCheckBoxClicked(_ sender: UIButton) {
        checkBoxButton2.isSelected = !checkBoxButton2.isSelected
                    
        var dAmount = 0
        
        if let disbersalAmount = response["final_disbursal_amount"] as? Int{
            dAmount = Int(disbersalAmount)
        }
        
        if checkBoxButton2.isSelected == false {
            self.creditShieldInfoPopUp = .fromNib()
            self.creditShieldInfoPopUp.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.creditShieldInfoPopUp.setProperties(delegate: self)
            CommonHandler.shared().homeNavController.view.addSubview(creditShieldInfoPopUp)
            self.creditShieldInfoPopUp.showPopup()
            
            maxAmount = nil
        }
        else {
            if let max_amount = response["max_amount"] as? Int {
                maxAmount = max_amount
                
                if !isBillingCustomer {
                    dAmount = dAmount - max_amount
                }
            }
        }
        
        setTopHeaderAmount(amount:dAmount)
        
        setupEMIDetailLabels(line1: "\(setProcessingFees())".formatCurrency, line2: feeTitle, label: processingFeeLabel)
    }
    
    private func setBottomAmountView() {
        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        let font = CustomFont.shared().GETFONT_REGULAR(17)

        let style = NSMutableParagraphStyle()
        style.alignment = NSTextAlignment.center

        let billAttributedString = NSMutableAttributedString()
        billAttributedString.append(NSAttributedString(string: "\(CommonUtils.shared().getValidatedString(string: response["requested_amount"]).formatCurrency)", attributes:[.font: boldFont, .paragraphStyle: style]))

        if isBillingCustomer {
            billAttributedString.append(NSAttributedString(string: "\nBill Amount", attributes: [.font: font, .paragraphStyle: style]))
        }
        else {
            billAttributedString.append(NSAttributedString(string: "\nRequested Amount", attributes: [.font: font, .paragraphStyle: style]))
        }
        
        if let charge = response["upfront_interest"] as? Double, charge > 0, isBillingCustomer, !isFromIMPS {
            
            billAttributedString.append(NSAttributedString(string: "\nWhy is there a deduction in my Disbursal Amount?",
                                                           attributes:[.link: URL(string: "local")!,
                                                                       .font: CustomFont.shared().GETFONT_SEMI_BOLD(15),
                                                                       .paragraphStyle: style]))
            
            detailTextView.linkTextAttributes = [.foregroundColor: Color.DARK_RED,
                                                 .underlineColor: Color.DARK_RED,
                                                 .underlineStyle: NSUnderlineStyle.single.rawValue]
            
            detailTextView.delegate = self
        }
        
        detailTextView.attributedText = billAttributedString
    }
    
    private func setTopHeaderAmount(amount: Int?) {

        let style = NSMutableParagraphStyle()
        style.alignment = NSTextAlignment.center
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Final Disbursal Amount",
                                                       attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(19),
                                                                    .paragraphStyle: style]))

        fullAttributedString.append(NSAttributedString(string: "\n\(CommonUtils.shared().getValidatedString(string:amount).formatCurrency)",
                                                       attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(30),
                                                                    .paragraphStyle: style]))
        
        amountLabel.attributedText = fullAttributedString
    }
}

extension CardEMIDetailVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if checkBoxButton.isSelected {
            if isFromIMPS {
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
}

extension CardEMIDetailVC: BankAccVeriViewDelegate {
    func confirmAction() {
        confirmLOCWithdrawal()
    }
}

extension CardEMIDetailVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
                
        if URL.absoluteString == "local"
        {
            if self.textPopupView == nil
            {
                let msg = "<html><body><p>Final Disbursal Amount is the difference between the load amount and the upfront interest, if any. upfront interest has been calculated on the Load Aount used over and above 30 days on your first EMI.</p><p>Don't worry, we will convert the amount into easy installments of your choice if your're unable to pay by your Bill Date).</p><a href=\"https://www.stashfin.com/faqs?fic=true\">Know More</a></body></html>"
                
                self.textPopupView = .fromNib()
                self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.textPopupView.setProperties(title: "", message: msg, showCloseButton: true, showHeaderImage: true, headerImage: "question", showNextButton: false)
                self.view.addSubview(self.textPopupView)
            }
            
            self.textPopupView.showPopup()
        }
        else if URL.absoluteString == "KnowMore" {
            self.creditShieldInfoPopUp = .fromNib()
            self.creditShieldInfoPopUp.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.creditShieldInfoPopUp.setProperties(delegate: self)
            CommonHandler.shared().homeNavController.view.addSubview(creditShieldInfoPopUp)
            self.creditShieldInfoPopUp.showPopup()
        }
        else {
            if !URL.absoluteString.isEmpty
            {
                if self.webPopupView == nil
                {
                    self.webPopupView = .fromNib()
                    self.webPopupView.setLayout(width: CommonHandler.shared().homeNavController.view.frame.size.width, height: CommonHandler.shared().homeNavController.view.frame.size.height)
                    CommonHandler.shared().homeNavController.view.addSubview(self.webPopupView)
                }
                            
                self.webPopupView.setProperties(url: URL, title: "")
                self.webPopupView.showPopup()
            }
        }
        return false
    }
}

extension CardEMIDetailVC : CreditShieldDelegate {
    
    func getBenefitButtonAction(tag: Int) {
        if checkBoxButton2.isSelected == false {
            creditShieldCheckBoxClicked(checkBoxButton2)
        }
    }
    
    func didTapOnCancelButton(tag: Int) {
        creditShieldInfoPopUp.removeFromSuperview()
    }
}
