//
//  GenerateeNACHVC.swift
//  Stashfin
//
//  Created by Mac on 20/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class GenerateeNACHVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var accountNoLabel: UILabel!
    @IBOutlet weak var ifscCodeLabel: UILabel!
    @IBOutlet weak var bankNameLabel: UILabel!
    @IBOutlet weak var detailTextView: NonSelectableLinkTextView!
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var reminderLbl: UILabel!
    @IBOutlet weak var autoDebitLbl: UILabel!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var accountNo: UILabel!
    @IBOutlet weak var ifscCode: UILabel!
    @IBOutlet weak var bankName: UILabel!
    
    @IBOutlet weak var separator1: UIView!
    @IBOutlet weak var separator2: UIView!
    @IBOutlet weak var creditScoreLbl: UILabel!
    private var textPopupView: CustomPopupView!
    
    private var enach_url: String!
    private var isFromJourney = true
    private var updateBankAccount = false

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        getENACHDetails()
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, isTransparentHeader: true)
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

    func showSkipButton(skip: Int?) {
        if let skip = skip, skip == 1 {
            self.skipButton.isHidden = false
        }
        else {
            self.skipButton.isHidden = true
        }
    }
    
    private func setupView() {
        separator1.backgroundColor = Color.LIGHTER_GRAY
        separator2.backgroundColor = Color.LIGHTER_GRAY
        
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(30)
        headingLabel.textColor = Color.DARK_BLUE
        headingLabel.text = "eNACH"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        descriptionLabel.text = "Maximize your credit limit by placing\nstanding instructions"
        
        reminderLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        reminderLbl.text = "No annoying reminders & late fees"
        
        autoDebitLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        autoDebitLbl.text = "Auto debit of EMIs"
        
        creditScoreLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        creditScoreLbl.text = "Healthy credit score"
        
        mainStackView.setCornerRadius(radius: 15)
        mainStackView.layer.borderWidth = 1
        mainStackView.layer.borderColor = Color.DARK_RED.cgColor
        
        ifscCodeLabel.text = "IFSC Code :"
        accountNoLabel.text = "Account No :"
        bankNameLabel.text = "Bank Name :"

        accountNo.font = CustomFont.shared().GETFONT_REGULAR(15)
        ifscCode.font = CustomFont.shared().GETFONT_REGULAR(15)
        bankName.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        accountNoLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        ifscCodeLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        bankNameLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        buttonView.setProperties(nextBtnTitle: "Generate eNACH", delegate: self)
        
        let style = NSMutableParagraphStyle()
        style.alignment = NSTextAlignment.center
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Know more about ",
                                                       attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                    .paragraphStyle: style]))
        
        fullAttributedString.append(NSAttributedString(string: "eNACH",
                                                       attributes:[.link: URL(string: "local")!,
                                                                   .font: CustomFont.shared().GETFONT_SEMI_BOLD(15),
                                                                   .paragraphStyle: style]))
        
        detailTextView.setProperties(attributedText: fullAttributedString)
        detailTextView.delegate = self
        
        skipButton.setTitle("Skip", for: .normal)
        skipButton.setUnderline()
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .enach)
    }
    
    private func getENACHDetails() {
        let param: [String: Any] = ["mode" : "getEnachDetails"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    self.enach_url = CommonUtils.shared().getValidatedString(string: dictionary["enach_url"])
                    let enach_skip = dictionary["enach_skip"] as? Int
                    self.showSkipButton(skip: enach_skip)
                    self.ifscCode.text = CommonUtils.shared().getValidatedString(string: dictionary["ifsc_code"])
                    self.bankName.text = CommonUtils.shared().getValidatedString(string: dictionary["bank_name"])
                    self.accountNo.text = CommonUtils.shared().getValidatedString(string: dictionary["account_no"])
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
    
    /*
     {"enach_url":"https:\/\/dev.stashfin.com\/surl\/ZVSxVg?source=app","account_no":"2626262626","ifsc_code":"UTIB0002587","bank_name":"Axis Bank","enach_skip":1,"help_video_link":"9MbyILz_WnA","http_code":200,"status":"success","landing_page":"approved_loc","stasheasy_site":"https:\/\/uat.stashfin.com\/","redirect_url":"https:\/\/uat.stashfin.com\/"}
     */
    
    @IBAction func skipButtonAction(_ sender: Any) {
        
        if self.isFromJourney {
            let param: [String: Any] = ["mode" : "enachSkipped"]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any] {
                    if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                        if page.lowercased() == "profile"{
                            Webservices.shared().fetchLoginData { isSuccess in
                                if isSuccess {
                                    CommonHandler.shared().navigationHandleBasedOnLoginData()
                                }
                            }
                        }else{
                            CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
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
        else {
            CommonHandler.shared().currentNavController.popViewController(animated: true)
        }
    }
    
    /*
     {"status":"success","message":"Request saved successfully","landing_page":"pickup","address":"A647 Main Apartment  Noida","city_name":"Delhi","state_name":"Delhi NCR","pincode":"201301","landmark":"ysuh hsiejr kis","current_date":"2020-04-30 16:09:27","bank_details":{"bank":"ICICI Bank","branch":"Noida - Sector 61\u00a0","city":"NOIDA","state":"UTTAR PRADESH","account":"9999999999","ifsc_code":"ICIC0000253"},"occupation":"Salaried","agreement_links":{"required":true,"error_msg":"","applicant_pdf_url":"https:\/\/devapi.stashfin.com\/WebServicesMobile\/applicationform?token=bnNMcHBpWnJsSlc2alVKMGw4YTh1dz09&file=applicationform.pdf","co_applicant_pdf_url":"","colender_agreement":"","colender":""},"ovd_id_name":"Passport","stasheasy_site":"https:\/\/dev.stashfin.com\/"}
     */
}

extension GenerateeNACHVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if let url = self.enach_url {
            let param: [String: Any] = ["mode" : "enachStarted"]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                let vc = WebPageVC()
                
#if SENTINEL
                vc.setData(url: self.enach_url, urlType: self.isFromJourney == true ? .ARMY_APP : .ENACH_PROFILE_UPDATE_BANK)
#elseif STASHFIN
                vc.setData(url: self.enach_url, urlType: self.isFromJourney == true ? .ENACH : .ENACH_PROFILE_UPDATE_BANK)
#endif
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
                
            }, failure: { (error, responseObj) in
                
                let vc = WebPageVC()
                vc.setData(url: url, urlType: self.isFromJourney == true ? .ENACH : .ENACH_PROFILE_UPDATE_BANK)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)

            }, noNetwork: { (noNetwork) in })
        }
        else {
            CommonAlert.shared().showAlert(message: "Sorry! eNach can not be initiated.")
        }
    }
}

extension GenerateeNACHVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if URL.absoluteString == "local"
        {
            if self.textPopupView == nil
            {
                let msg = "<html><body>e-NACH stands for Electronic National Automated Clearing House and is one of the newest methods of electronic payment. With e-NACH, a customer can digitally give one's Aadhaar Number to Stashfin for auto-charging of his/her account. e-NACH is an eaiser way for Stashfin and its borrowers to handle all recurring payments. For instance, if you are availing a loan through e-NACH, you can schedule all your payments through a simple online process at the start of the loan period, instead of manually keeping track and making individual monthly payments. No more pesky reminder or late fees!</br></body></html>"
                
                self.textPopupView = .fromNib()
                self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.textPopupView.setProperties(title: "Know more about eNACH", message: msg, showCloseButton: true, showNextButton: false)
                self.view.addSubview(self.textPopupView)
            }
            
            self.textPopupView.showPopup()
        }
        return false
    }
}
