//
//  BasicDetailVC.swift
//  Stashfin
//
//  Created by Mac on 16/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import Firebase


class BasicDetailVC: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var nameView: CustomTextFieldView!
    @IBOutlet weak var incomeView: CustomTextFieldView!
    @IBOutlet weak var salesCodeView: CustomTextFieldView!
    
    @IBOutlet weak var panNumberView: CustomTextFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var companyLOV: LOVFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!

    @IBOutlet weak var passwordStaticLabel: UILabel!
    @IBOutlet weak var createPwdView: CustomTextFieldView!
    @IBOutlet weak var confirmPwdView: CustomTextFieldView!
    @IBOutlet weak var receiveOfferLbl: UILabel!
    @IBOutlet weak var referalCodeButton: UIButton!
    @IBOutlet weak var aggrementTextView: NonSelectableLinkTextView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var helpBtnView: NeedHelpButtonView!
    @IBOutlet weak var helpBtnViewHeight: NSLayoutConstraint!
    @IBOutlet weak var employeeNumber: CustomTextFieldView!
    
    
    private let TAG_NAME        = 1000
    private let TAG_INCOME      = 1001
    private let TAG_CITY        = 1002
    private let TAG_COMPANY     = 1003
    private let TAG_SALES_CODE  = 1004
    private let TAG_PINCODE     = 1005
    private let TAG_EMPLOYEE_NUMBER = 1006
    
    private var exceedPanLimit = false
    private var referalCode = ""
    private var mobileNumber: String!
    private var referalpopupView: ReferalCodePopup!
    private var selectedLOVDic: [String: DropDown] = [:]
//    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE_DETAILS.rawValue
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "", isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    func setMobileNumber(mobile: String) {
        self.mobileNumber = mobile
    }
    
    private func setupView() {
        
#if SENTINEL
        panNumberView.isHidden = true
        
        pincodeView.setProperties(type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_code_home")
        pincodeView.setFieldAttributedPlaceholder(string1: "PIN Code", string2: " (as per Aadhaar)")
        employeeNumber.setProperties(placeHolder: "Employee Number", delegate: self, tag: TAG_EMPLOYEE_NUMBER, showLeftIcon: true, leftIcon: "employee Number")
        companyLOV.isHidden = true
        companyLOV.setLOVProperties(lovListTitle: "Organization", tag: TAG_COMPANY, delegate: self, optionArray: [], showLeftIcon: true, leftIcon: "Conmapany name")
        
        salesCodeView.isHidden = false
        salesCodeView.setProperties(placeHolder: "Sales Code", delegate: self, tag: TAG_SALES_CODE, showLeftIcon: true, leftIcon: "salesCode")
        
        if let code = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.REFERRAL_CODE) as? String, !code.isEmpty {
            salesCodeView.setFieldValue(text: code)
        }
        
        referalCodeButton.isHidden = true
        
        self.fetchOrganizationMaster()
        
#elseif STASHFIN
        panNumberView.setProperties(placeHolder: "PAN Number", type: .PAN, showLeftIcon: true, showRightIcon: true, leftIcon: "pan_2")
        
        companyLOV.isHidden = true
        salesCodeView.isHidden = true
        employeeNumber.isHidden = true
        pincodeView.isHidden = true
        referalCodeButton.setCheckboxProperties(title: "Yes! I have a referral code")

        if let code = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.REFERRAL_CODE) as? String, !code.isEmpty {
            referalCodeButton.sendActions(for: .touchUpInside)
        }
#endif
        cityLOV.isHidden = true
        incomeView.isHidden = true
        
        titleLbl.text = "You're just 2 steps\naway from checking\nyour eligiblity for\ninstant funds"
        titleLbl.textColor = Color.DARK_BLUE
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        
        nameView.setProperties(delegate: self, tag: TAG_NAME, showLeftIcon: true, leftIcon: "name")
        nameView.setFieldAttributedPlaceholder(string1: "Full Name", string2: " (as per PAN card)")
        
//        incomeView.setProperties(type: .Number, delegate: self, tag: TAG_INCOME, showLeftIcon: true, leftIcon: "view_transaction_grey")
//        incomeView.setFieldAttributedPlaceholder(string1: "Monthly Income", string2: " (As per Bank Records)")

//        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        
        
        //14-04-21 : Registration > "Basic Details" page > Remove  "Create Password" field in app.
//        let fullAttributedString = NSMutableAttributedString()
//
//        fullAttributedString.append(NSAttributedString(string: "\nCreate a password for your Stashfin Account.", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(19)]))
//
//        SK Change - VAPT
//        fullAttributedString.append(NSAttributedString(string: "\n\n*\(ToastMessages.ENTER_VALID_PASSWORD).", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15)]))
//
//        passwordStaticLabel.attributedText = fullAttributedString
//
//        createPwdView.setProperties(placeHolder: "Create Password", type: .Password, showLeftIcon: true, showRightIcon: true, leftIcon: "password")
//        confirmPwdView.setProperties(placeHolder: "Confirm Password", type: .Password, showLeftIcon: true, leftIcon: "password")
        
        
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "Receive offers and notifications on WhatsApp\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        attributedText.append(NSAttributedString(string: "We'll only send welcome or regulatory messages. You may mute/unmute them later on your Stashfin App!\n", attributes: [.font: CustomFont.shared().GETFONT_ITALIC(13)]))
        attributedText.append(NSAttributedString(string: "*The receipt and provision of such information is based upon your earlier acceptance of our privacy policy", attributes: [.font: CustomFont.shared().GETFONT_ITALIC(13)]))  //SA-3703
        attributedText.addParagraphSpacing()
        receiveOfferLbl.attributedText = attributedText
        
        buttonView.setProperties(nextBtnTitle: "Submit", delegate: self)
        self.helpBtnView.setProperties(pageName: .basic_referral)
        helpBtnViewHeight.constant = self.helpBtnView.showHelpButton() ? 50 : 0

        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "jour_1_view_basic_details1")

        //setTermsAgreementView()
    }
    
    private func setTermsAgreementView() {
        let font = CustomFont.shared().GETFONT_REGULAR(14)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "By creating an account, I agree with the ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "End User Licence Agreement",
                                                       attributes:[.link: URL(string: ServiceUrl.LICENCE_AGREEMENT)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Privacy Policy for EQX",
                                                       attributes:[.link: URL(string: ServiceUrl.PRIVACY_POLICY)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Privacy Policy for AKARA",
                                                       attributes:[.link: URL(string: ServiceUrl.MAIN_WEB_URL+"privacy_policy/akara")!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: ", ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        
        fullAttributedString.append(NSAttributedString(string: "Stashfin Platform General Terms and Conditions",
                                                       attributes:[.link: URL(string: ServiceUrl.GENERAL_TC)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Platform Declaration",
                                                       attributes:[.link: URL(string: ServiceUrl.PLATFORM_DECLARATION)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "User consent for KYC",
                                                       attributes:[.link: URL(string: ServiceUrl.USER_CONSENT_FOR_KYC)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        
        fullAttributedString.append(NSAttributedString(string: "Credit Line General Terms and Conditions",
                                                       attributes:[.link: URL(string: ServiceUrl.CREDIT_LINE_TC)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Fair Practice Code",
                                                       attributes:[.link: URL(string: ServiceUrl.MAIN_WEB_URL+"fpc")!,
                                                                   .font: font]))
        
        
        fullAttributedString.append(NSAttributedString(string: " and ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Other Terms and Conditions",
                                                       attributes:[.link: URL(string: ServiceUrl.OTHER_TC)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " on the Stashfin app/ website.",
                                                       attributes: [.font: font,.foregroundColor: UIColor.lightGray]))
        
        aggrementTextView.setProperties(attributedText: fullAttributedString)
    }
    
    @IBAction func referalCodeButtonAction(_ sender: Any) {
        if self.referalpopupView == nil {
            self.referalpopupView = .fromNib()
            self.referalpopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
            self.view.addSubview(self.referalpopupView)
        }
        self.referalpopupView.showPopup()
    }
        
    private func callRegisterService() {
        
        if self.exceedPanLimit {
            CommonAlert.shared().showAlert(message: "Exceed pan limit")
            return
        }
        
        var param: [String : Any] = ["mode"                     : "register_v2",
                                     "name"                     : nameView.getFieldValue(),
                                     "phone"                    : CommonUtils.shared().getValidatedString(string: StoredData.shared().mobileNumber ?? self.mobileNumber),
//                                     "salary"                   : incomeView.getFieldValue(),
//                                     "city"                     : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name),
                                     "referral_code"            : self.referalCode,
                                     "device_id"                : CommonUtils.shared().getDeviceID(),
                                     "device"                   : UIDevice.current.model,
                                     "whatsapp_notification"    : "1",
                                     "firebase_reg_id"          : CommonUtils.shared().getValidatedString(string: Messaging.messaging().fcmToken)
        ]
        
        if  StoredData.shared().isFCR {
            param["deep_link_code"] = "FCR"
        }
        
        let metaData: [String : Any] = ["applicantName" : nameView.getCopyPasteFlag(),
//                                        "salary"        : incomeView.getCopyPasteFlag()
        ]
                
#if SENTINEL
        param["app_type"] = "army"
        param["agent_code"] = salesCodeView.getFieldValue()
        param["org_name"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_COMPANY)"]?.name)
        param["emp_number"] = employeeNumber.getFieldValue()
        param["pin_code"] = pincodeView.getFieldValue()
        
#elseif STASHFIN
        param["pan"] = panNumberView.getFieldValue()
#endif
        
        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)

        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "jour_1_btn_submit")

                    StoredData.shared().setIsLoggedIn(status: true)
                    
                    Webservices.shared().uploadDeviceInfoService()
                    
                    //Refresh data to update top right menu options
                    Webservices.shared().fetchLoginData { isSuccess in
                        
                        CommonUtils.shared().saveData(value: true, key: UserDefaultKey.SKIP_REGISTRATION)
                        CommonHandler.shared().navigateToScreen(id: page)
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let message = dictionary["message"] as? String, message.lowercased().contains("exceed pan limit") {
                self.exceedPanLimit = true
            }
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func fetchOrganizationMaster() {
        
        let param: [String: String] = ["mode" : "army_organisation"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, allowOfflineAlert: false, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    
                    if let listArray = dictionary["orgaisation"] as? [[String : Any]], !listArray.isEmpty {
                        let array = listArray.map { obj -> DropDown in
                            return DropDown(code: CommonUtils.shared().getValidatedString(string: obj["id"]), name: CommonUtils.shared().getValidatedString(string: obj["company_name"]))
                        }
                        
                        self.companyLOV.isHidden = false
                        self.companyLOV.resetLOVWith(list: array)
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension BasicDetailVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
//        if btntag == TAG_CITY {
//            selectedLOVDic["\(btntag)"] = selectedObj
//        }
//        else
        if btntag == TAG_COMPANY {
            selectedLOVDic["\(btntag)"] = selectedObj
        }
    }
}

extension BasicDetailVC: CustomTFViewDelegate {
    
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
//        if tag == TAG_INCOME {
//            return text.count <= Constants.INCOME_LENGTH
//        }
//        else
        if tag == TAG_NAME {
            return text.validateName
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        return true
    }
}

extension BasicDetailVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
      
        if nameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_NAME)
            return
        }
#if STASHFIN
        if !panNumberView.getFieldValue().validatePAN {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PAN)
            return
        }
#elseif SENTINEL
        if employeeNumber.getFieldValue().isEmpty{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMP_NUM)
            return
        }
        if pincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return
        }
        if salesCodeView.getFieldValue().isEmpty{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_SALES_CODE)
            return
        }
        else if !companyLOV.isHidden, selectedLOVDic["\(TAG_COMPANY)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ORGANIZATION)
            return
        }
#endif
        callRegisterService()
    }
}

extension BasicDetailVC: ReferalCodeDelegate {
    func applyReferalCode(code: String) {
        dismissPopup()
        
        let param = ["mode"             : "referral_check",
                     "referral_code"    : code]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_ANDROID_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            self.referalCodeButton.isSelected = true
            self.referalCode = code
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
                                  noNetwork: { (noNetwork) in })
    }
    
    func dismissPopup() {
        referalCodeButton.isSelected = false
        self.referalCode = ""
    }
}
