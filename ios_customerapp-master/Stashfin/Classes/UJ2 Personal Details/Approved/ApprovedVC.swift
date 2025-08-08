//
//  ApprovedVC.swift
//  Stashfin
//
//  Created by Mac on 20/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class StepView: UIView {
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var dotImage: UIImageView!
    @IBOutlet weak var lineView: UIView!
    @IBOutlet weak var bgView: UIView!
    
    func setProperties(text: NSAttributedString, iconImage: String, lineColorArray: [UIColor], bgColor: UIColor = .clear) {
        title.attributedText = text
        
        if lineColorArray.isEmpty {
            lineView.backgroundColor = .clear
        }
        else {
            lineView.addVerticalGradient(colorArray: lineColorArray)
        }
        
        dotImage.image = UIImage(named: iconImage)
        bgView.backgroundColor = bgColor
    }
}

class ApprovedVC: UIViewController {
    
    struct FormModel: Codable {
        let required : Bool?
        let error_msg : String?
        let applicant_pdf_url : String?
        let co_applicant_pdf_url : String?
        let colender_agreement : String?
        let colender : String?
        let credit_line_detail_sheet : String?
        let is_pl:Int?
        let payment_undertaking : String?
        let tc_online_disbursal : String?
        let schedule_for_charges : String?
        let acknowledge_by_borrower : String?
        let sanction_of_credit_line : String?
        let sanction_letter_new : String?
        let venacular_declaration : String?
        let Declaration : String?
        let approved_amount : MetadataType?
        let approved_tenure : MetadataType?
        let emi_amount : MetadataType?
        let max_loc_limit : MetadataType?
        let approved_loc_limit : MetadataType?
        let okyc_status : Bool?
        let min_loc_limit : MetadataType?
        let okyc_status_max : Bool?
    }
    
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var amountDescLabel: UILabel!
    @IBOutlet weak var monthLabel: UILabel!
    @IBOutlet weak var monthDescLabel: UILabel!
    @IBOutlet weak var emiAmountLabel: UILabel!
    @IBOutlet weak var emiDescLabel: UILabel!
    
    @IBOutlet weak var step1View: StepView!
    @IBOutlet weak var step2View: StepView!
    
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
    private var webPopupView: WebPagePopup!
    
    @IBOutlet weak var continueToButton: UIButton!
    
    private var landingPage: String!
    private var minAmount: Double = 0
    private var maxAmount: Double = 0
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        getLimits()
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    func setData(landingPage: String) {
        self.landingPage = landingPage
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(26)
        headingLabel.text = "Congratulations!"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        if landingPage == LandingPage.LOAN_APPROVED || landingPage == LandingPage.LOAN_APPROVE_MIN || landingPage == LandingPage.LOAN_APPROVE_LOC {
            descriptionLabel.text = "Your application has been successfully approved"
        }
        else {
            descriptionLabel.text = "Your loan has been sanctioned.\n\nYou will be notified when the money is disbursed into your account."
        }
        
        amountLabel.font = CustomFont.shared().GETFONT_BOLD(40)
        monthLabel.font = CustomFont.shared().GETFONT_BOLD(40)
        emiAmountLabel.font = CustomFont.shared().GETFONT_BOLD(40)
        
        amountDescLabel.font = CustomFont.shared().GETFONT_REGULAR(20)
        monthDescLabel.font = CustomFont.shared().GETFONT_REGULAR(20)
        emiDescLabel.font = CustomFont.shared().GETFONT_REGULAR(20)
        
        amountDescLabel.textColor = .gray
        monthDescLabel.textColor = .gray
        emiDescLabel.textColor = .gray

        amountDescLabel.text = "Limit Unlocked"
        monthDescLabel.text = "Months\nMax Tenure"
        emiDescLabel.text = "Minimum\nEMI"
        
        CommonHandler.shared().startAnimation(baseView: self.view)
        
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "libr8_7_view_loan_approv")
    }
    
    private func updateLimits(model: FormModel) {
        
        if let value = model.approved_loc_limit, let val = Double(value.get()) {
            self.minAmount = val
        }
        if let value = model.max_loc_limit, let val = Double(value.get()) {
            self.maxAmount = val
        }
        
        if let value = model.approved_amount, let val = Double(value.get()) {
            self.amountLabel.text = "\(val)".formatCurrency
        }
        
        if let value = model.approved_tenure {
            self.monthLabel.text = "\(value.get())"
        }
        
        if let value = model.emi_amount, let val = Double(value.get()) {
            self.emiAmountLabel.text = "\(val)".formatCurrency
        }
        
        if landingPage == LandingPage.LOAN_APPROVE_LOC {
            step1View.isHidden = true
            step2View.isHidden = true
            continueToButton.isHidden = true
            
            buttonView.setProperties(nextBtnTitle: "Use Funds Now", delegate: self)
        }
        else {
            if maxAmount == 0 || maxAmount <= minAmount {
                step1View.isHidden = true
                step2View.isHidden = true
                
                if model.okyc_status == true, landingPage == LandingPage.LOAN_APPROVED {
                    buttonView.setProperties(nextBtnTitle: "Next", delegate: self, isEnabled: false)
                }
                else {
                    buttonView.setProperties(nextBtnTitle: "Get Funds Now", delegate: self)
                }
                
                continueToButton.isHidden = true
            }
            else {
                step1View.setProperties(text: getTrackText(line1: "\("\(minAmount)".formatCurrency)", line2: ""), iconImage: "lock_open_white", lineColorArray: [Color.LIGHT_GREEN, Color.LIGHTER_GRAY], bgColor: Color.LIGHT_GREEN)
                
                step2View.setProperties(text: getTrackText(line1: "\("\(maxAmount)".formatCurrency)", line2: "Address Proof"), iconImage: "lock_close_black", lineColorArray: [], bgColor: Color.LIGHT_GRAY)
                
                if model.okyc_status_max == true, landingPage == LandingPage.LOAN_APPROVED {
                    buttonView.setProperties(nextBtnTitle: "Continue to \("\(maxAmount)".formatCurrency)", delegate: self, isEnabled: false)
                }
                else {
                    buttonView.setProperties(nextBtnTitle: "Continue to \("\(maxAmount)".formatCurrency)", delegate: self)
                }
                
                if model.okyc_status == true, landingPage == LandingPage.LOAN_APPROVED {
                    continueToButton.setTitle("Get \("\(minAmount)".formatCurrency) Now!", for: .normal)
                    continueToButton.setUnderline(color: .lightGray)
                    continueToButton.isEnabled = false
                }
                else {
                    continueToButton.setTitle("Get \("\(minAmount)".formatCurrency) Now!", for: .normal)
                    continueToButton.setUnderline()
                }
            }
            #if SENTINEL
            buttonView.setProperties(nextBtnTitle: "Continue", delegate: self, isEnabled: true)
            #endif
        }
    }
    
    private func checkValidation() -> Bool {
        if !checkBoxButton.isHidden, !checkBoxButton.isSelected {
            CommonAlert.shared().showAlert(message: "Please select checkbox to accept declaration")
            return false
        }
        
        return true
    }
    
    private func getTrackText(line1: String, line2: String) -> NSAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: line1, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(22)]))
        
        if !line2.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "\n\(line2)", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        }
        
        return fullAttributedString
    }
    
    private func setDeclarationView(model: FormModel) {
        
        if landingPage == LandingPage.LOAN_APPROVED || landingPage == LandingPage.LOAN_SANCTION {
            
            let font = CustomFont.shared().GETFONT_REGULAR(16)
            
            let fullAttributedString = NSMutableAttributedString()
                        
            fullAttributedString.append(NSAttributedString(string: "You may now proceed to the next page, where you can choose your amount, and view and execute inancing documents.",
                                                           attributes: [.font: font]))
/*
            fullAttributedString.append(NSAttributedString(string: "I have read and agree with all terms within the ",
                                                           attributes: [.font: font]))

            if let link = model.sanction_letter_new, !link.isEmpty {
                fullAttributedString.append(NSAttributedString(string: "Sanction Letter.",
                                                               attributes:[.link: URL(string: link)!,
                                                                           .font: font]))
            }

            fullAttributedString.append(NSAttributedString(string: " I hereby submit my acceptance to the terms.",
                                                           attributes: [.font: font]))
*/
            
            declarationTextView.setProperties(attributedText: fullAttributedString)
//            declarationTextView.delegate = self
            checkBoxButton.setCheckboxProperties()
        }
        else {
            declarationTextView.isHidden = true
            checkBoxButton.isHidden = true
        }
    }
    
    private func updateViewForPLJourney(){
        self.amountDescLabel.text = "Approved Amount"
        self.monthDescLabel.text = "Tenure"
        self.emiDescLabel.text = "EMI Amount"
    }
    
    @IBAction func checkBoxButtonAction(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
    }
    
    private func getLimits() {
        
        let param: [String: Any] = ["mode" : "getApplicationForms"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: FormModel.self) { data in
                    
                    self.updateLimits(model: data)
                    self.setDeclarationView(model: data)

                    if let is_pl = data.is_pl , is_pl == 1 {
                        self.updateViewForPLJourney()
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
        })
    }
    
    private func callApproveNextService() {
        //Get 30,000 Now
        
        let param: [String: Any] = ["mode"          : "approve_next",
                                    "ip_address"    : CommonUtils.shared().getIPAddress(for: CommonUtils.Network.wifi)]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, requestTimeOut: 90.0, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "libr8_7_btn_next")

                    //User will move to Dashboard so Menu option should be updated as per login data
                    Webservices.shared().fetchLoginData { isSuccess in
                        if isSuccess {
                            CommonHandler.shared().navigateToScreen(id: page)
                        }
                    }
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
    
    private func get1LLOC() {
        //Get 1,00,000 Now
        
        let param: [String: Any] = ["mode" : "getOneLacLoc"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    //User will move to Dashboard so 1L card should not appear when user click on "increase credit limit to 1L" from Dashboard and completes the journey
                    Webservices.shared().fetchLoginData { isSuccess in
                        if isSuccess {
                            CommonHandler.shared().navigateToScreen(id: page)
                        }
                    }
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
    
    private func callEnhanceMaxLOC() {
        //Continue to 3,00,000
        
        let param: [String: Any] = ["mode" : "getEnhanceMaxLOC"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page)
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
    
    @IBAction func continueToButtonAction(_ sender: UIButton) {
        
        if checkValidation() {
            if landingPage == LandingPage.LOAN_APPROVED || landingPage == LandingPage.LOAN_SANCTION {
                callApproveNextService()
            }
            else if landingPage == LandingPage.LOAN_APPROVE_MIN {
                get1LLOC()
            }
        }
    }
}

extension ApprovedVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if checkValidation() {
            
            if landingPage == LandingPage.LOAN_APPROVED || landingPage == LandingPage.LOAN_SANCTION {
                if maxAmount == 0 || maxAmount <= minAmount {
                    callApproveNextService()
                }
                else {
                    callEnhanceMaxLOC()
                }
            }
            else if landingPage == LandingPage.LOAN_APPROVE_LOC {
                get1LLOC()
            }
            else if landingPage == LandingPage.LOAN_APPROVE_MIN {
                if maxAmount == 0 || maxAmount <= minAmount {
                    get1LLOC()
                }
                else {
                    callEnhanceMaxLOC()
                }
            }
        }
    }
}
/*
extension ApprovedVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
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
        return false
    }
}
*/
/*
 
 loan_sanction / approved -
 
 1. Get Funds Now! (Red button) - single button and no steps -> approve_next
 2. Continue to 75,0000 - enable/disable -> getEnhanceMaxLOC
 +
 Get 30,000 Now - enable/disable -> approve_next
 
 
 approved_loc
 
 1. Use Funds Now (Red button) - single button and no steps -> get1LacLOC
 
 
 
 approve_loc_min -
 
 1. Get Funds Now! (Red button) - single button and no steps -> get1LacLOC
 2. Continue to 1,87,000 -> getEnhanceMaxLOC
 +
 Get 1,00,000 Now -> get1LacLOC
 
 
{"status":"success","message":"","landing_page":"bankdetails_salary","approved_amount":"100000","approved_tenure":"12","emi_amount":"8885","agreement_links":{"required":true,"error_msg":"","applicant_pdf_url":"https:\/\/devapi.stashfin.com\/WebServicesMobile\/applicationform?token=bnNMcHBpWnJsSlc2alVKMGw4YTh1dz09&file=applicationform.pdf","co_applicant_pdf_url":"","colender_agreement":"","colender":""},"stasheasy_site":"https:\/\/dev.stashfin.com\/"}
 
 {"required":true,"error_msg":"","applicant_pdf_url":"https:\/\/uatapi.stashfin.com\/WebServicesMobile\/applicationform?token=WWltaGI0cXZIVWZud0ZncUFYOUxHdz09&file=applicationform.pdf","co_applicant_pdf_url":"","colender_agreement":"","colender":"","credit_line_detail_sheet":"https:\/\/uat.stashfin.com\/credit_line_detail_sheet?auth=49b8d15cc73a94baa5c91824ec278e0aac081c25c5de65b9ce9c56735a1742bf&device_id=54574206366017084","payment_undertaking":"https:\/\/uat.stashfin.com\/payment_undertaking?auth=49b8d15cc73a94baa5c91824ec278e0aac081c25c5de65b9ce9c56735a1742bf&device_id=54574206366017084","tc_online_disbursal":"https:\/\/uat.stashfin.com\/tc_online_disbursal?auth=49b8d15cc73a94baa5c91824ec278e0aac081c25c5de65b9ce9c56735a1742bf&device_id=54574206366017084","schedule_for_charges":"https:\/\/uat.stashfin.com\/schedule_for_charges?auth=49b8d15cc73a94baa5c91824ec278e0aac081c25c5de65b9ce9c56735a1742bf&device_id=54574206366017084","acknowledge_by_borrower":"https:\/\/uat.stashfin.com\/acknowledge_by_borrower?auth=49b8d15cc73a94baa5c91824ec278e0aac081c25c5de65b9ce9c56735a1742bf&device_id=54574206366017084","venacular_declaration":"https:\/\/uat.stashfin.com\/venacular_declaration?auth=49b8d15cc73a94baa5c91824ec278e0aac081c25c5de65b9ce9c56735a1742bf&device_id=54574206366017084","Declaration":"https:\/\/uat.stashfin.com\/Declaration","approved_amount":"30000","approved_tenure":"12","emi_amount":"3243","max_loc_limit":"80000.00","approved_loc_limit":"30000","okyc_status":false,"min_loc_limit":100000,"okyc_status_max":false}
 */
