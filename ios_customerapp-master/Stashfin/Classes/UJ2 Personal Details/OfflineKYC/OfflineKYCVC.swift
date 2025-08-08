//
//  OfflineKYCVC.swift
//  Stashfin
//
//  Created by Mac on 20/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class OfflineKYCVC: UIViewController {
    
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var detailTextView1: NonSelectableLinkTextView!
    
    @IBOutlet weak var step1Label: UILabel!
    @IBOutlet weak var step1DescLabel: UILabel!
    @IBOutlet weak var step2Label: UILabel!
    @IBOutlet weak var step2DescLabel: UILabel!
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var mobileNotLinkedButton: UIButton!

    private var okyc_skip: Bool?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.E_KYC.rawValue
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
    
    func setData(data: [String : Any]?) {
        
        if let data = data {
            self.okyc_skip = data["okyc_skip"] as? Bool
        }
        else {
            if let loginData = StoredData.shared().loginDataModel {
                self.okyc_skip = loginData.okyc_skip
            }
        }
    }
    
    func showSkipButton(skip: Bool?) {
        if skip == true {
            self.skipButton.isHidden = false
        }
        else {
            self.skipButton.isHidden = true
        }
    }
    
    private func setupView() {
        topLbl.text = "Verify your Aadhaar details to get funds"
        topLbl.textColor = Color.DARK_BLUE
        topLbl.font = CustomFont.shared().GETFONT_BOLD(28)
        
        step1Label.font = CustomFont.shared().GETFONT_BOLD(15)
        step2Label.font = CustomFont.shared().GETFONT_BOLD(15)
        
        step1DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step2DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        step1Label.text = "Step 1"
        step2Label.text = "Step 2"
        
        step1DescLabel.text = "Enter the Aadhaar Number and Security Code"
        step2DescLabel.text = "Create 4-Digit Share Code and Enter OTP"
        
        buttonView.setProperties(nextBtnTitle: "Complete e-KYC", delegate: self)
        
        let style = NSMutableParagraphStyle()
        style.alignment = NSTextAlignment.center
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Complete Aadhaar based e-KYC for faster loan processing ",
                                                              attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                           .paragraphStyle: style]))
        fullAttributedString.append(NSAttributedString(string: "Know more\n",
                                                              attributes:[.link: URL(string: "local")!,
                                                                          .font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                          .paragraphStyle: style]))
        detailTextView1.setProperties(attributedText: fullAttributedString)
        detailTextView1.delegate = self

        mobileNotLinkedButton.setTitle("Mobile Number not linked with Aadhaar?", for: .normal)
        mobileNotLinkedButton.setUnderline(font: CustomFont.shared().GETFONT_REGULAR(15))
        
        skipButton.setTitle("Skip", for: .normal)
        skipButton.setUnderline()
        
        self.showSkipButton(skip: self.okyc_skip)
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .okyc)
    }
    
    @IBAction func mobileNotLinkedButtonAction(_ sender: Any) {
        let textPopupView: CustomPopupView = .fromNib()
        textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.view.addSubview(textPopupView)

        let msg = "<font color=#a52025><b>Here are 2 easy ways to link your mobile number to Aadhaar-</b></font> <br/><br/><font color=#000000><b>Visit your nearest telecom provider store</b><br/><br/>1. Head over to your nearest telecom provider store<br/>2. Carry a self-attested copy of your Aadhaar card<br/>3. Provide the number to be linked to the store executive<br/>4. Share the OTP for authentication sent by the store executive.<br/>5. Authenticate the request with your biometrics.<br/>6. You will receive a confirmation SMS from your telecom operator<br/>7. Reply \'Y\' to complete the e-KYC process.<br/><br/><b>Visit the nearest Aadhaar Enrollment Centre</b><br/><br/>1. Head over to your nearest Aadhaar Enrollment or Update Centre<br/>2. Fill out the Aadhaar Correction Form with your current mobile number that you want to update in your Aadhaar<br/>3. Submit the form and help them with your biometrics for authentication<br/>4. Receive the acknowledgement slip. This slip mentions an Update Request Number (URN)<br/>5. The Update Request Number can be used to check the updated status of your Aadhaar.</font>"
                           
        textPopupView.setProperties(title: "", message: msg, delegate: self, showCloseButton: true, showNextButton: false)
        textPopupView.showPopup()
    }
    
    @IBAction func skipButtonAction(_ sender: Any) {
        
        let param: [String: Any] = ["mode" : "oKycVerificationSkip"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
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
    private func mobileNotLinked() {

        let param: [String: Any] = ["mode"          : "click_manual_kyc",
                                    "accept_status" : 1,
                                    "device_id"     : CommonUtils.shared().getDeviceID(),
                                    "ip_address"    : CommonUtils.shared().getIPAddress(for: CommonUtils.Network.wifi)]

     if let productID = StoredData.shared().productID {
         param["product_id"] = productID
     }
     
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in

            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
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
     */
    
    /*
     {"message":"success","status":"success","landing_page":"pickup","address":"A647 Main Apartment  Noida","city_name":"Delhi","state_name":"Delhi NCR","pincode":"201301","landmark":"ysuh hsiejr kis","current_date":"2020-04-30 18:03:41","bank_details":{"bank":"ICICI Bank","branch":"Noida - Sector 61\u00a0","city":"NOIDA","state":"UTTAR PRADESH","account":"9999999999","ifsc_code":"ICIC0000253"},"occupation":"Salaried","agreement_links":{"required":true,"error_msg":"","applicant_pdf_url":"https:\/\/devapi.stashfin.com\/WebServicesMobile\/applicationform?token=bnNMcHBpWnJsSlc2alVKMGw4YTh1dz09&file=applicationform.pdf","co_applicant_pdf_url":"","colender_agreement":"","colender":""},"ovd_id_name":"Passport","stasheasy_site":"https:\/\/dev.stashfin.com\/"}
     */
    
    private func startOKYC() {
        let param: [String: Any] = ["mode" : "oKycVerification"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                    let vc = WebPageVC()
                    vc.setData(url: url, urlType: .OKYC)
                    CommonHandler.shared().loginNavController.pushViewController(vc, animated: true)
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

extension OfflineKYCVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        startOKYC()
    }
}

extension OfflineKYCVC: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if URL.absoluteString == "local"
        {
            let textPopupView: CustomPopupView = .fromNib()
            textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(textPopupView)

            let msg = "<html><body><p>As you are unable to complete your Aadhaar based o-KYC verification, the KYC documents that you have uploaded are being checked. This process can take up to 5 working days.</br></br>On successful verification of your KYC documents, a Stashfin card will be dispatched to your chosen address and you will be notified about the same via SMS.</p></body></html>"

            textPopupView.setProperties(title: "Know More", message: msg, showCloseButton: true, showNextButton: false)
            textPopupView.showPopup()
        }
        return false
    }
}

extension OfflineKYCVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
//        mobileNotLinked()
    }
}
