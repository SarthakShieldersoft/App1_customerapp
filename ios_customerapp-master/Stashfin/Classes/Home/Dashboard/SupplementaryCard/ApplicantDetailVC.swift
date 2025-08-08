//
//  ApplicantDetailVC.swift
//  Stashfin
//
//  Created by Mac New on 01/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ApplicantDetailVC: UIViewController {

    @IBOutlet weak var nameView: CustomTextFieldView!
    @IBOutlet weak var nickNameView: CustomTextFieldView!
    @IBOutlet weak var mobileView: CustomTextFieldView!
    @IBOutlet weak var genderLOV: LOVFieldView!
    @IBOutlet weak var emailView: CustomTextFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var aggrementTextView: NonSelectableLinkTextView!
    @IBOutlet weak var buttonView: NextButtonView!

    private let TAG_GENDER      = 1001
    private let TAG_CITY        = 1002
    
    
    private var selectedLOVDic: [String: DropDown] = [:]
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    private var textPopupView: CustomPopupView!

    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1:"Applicant Details", showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false)
            header.applyDarkRedTheme()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY

        nameView.setProperties(placeHolder: "Name", showLeftIcon: true, leftIcon: "profile_dark")
        
        nickNameView.setProperties(placeHolder: "Nick Name (for your reference)", showLeftIcon: true, leftIcon: "profile_dark")

        mobileView.setProperties(placeHolder: "Mobile Number", type: .Mobile, showLeftIcon: true, leftIcon: "reference_phone")
        
        genderLOV.setLOVProperties(lovListTitle: "Gender", tag: TAG_GENDER, delegate: self, optionArray: StoredData.shared().genderDropDownArray(), showLeftIcon: true, leftIcon: "gender")

        emailView.setProperties(placeHolder: "Email ID (optional)", type: .Email, showLeftIcon: true, leftIcon: "mail_2")
        
        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)

        setTermsAgreementView()
    }
    
    private func setTermsAgreementView() {
        let font1 = CustomFont.shared().GETFONT_REGULAR(16)
        let font2 = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "By creating an account, I agree with the ",
                                                       attributes: [.font: font1]))
        
        fullAttributedString.append(NSAttributedString(string: "End User Licence Agreement",
                                                       attributes:[.link: URL(string: ServiceUrl.LICENCE_AGREEMENT)!,
                                                                   .font: font2]))
        
        fullAttributedString.append(NSAttributedString(string: ", ",
                                                       attributes: [.font: font1]))
        
        fullAttributedString.append(NSAttributedString(string: "Privacy Policy",
                                                       attributes:[.link: URL(string: ServiceUrl.PRIVACY_POLICY)!,
                                                                   .font: font2]))
        
        fullAttributedString.append(NSAttributedString(string: ", ",
                                                       attributes: [.font: font1]))
        
        fullAttributedString.append(NSAttributedString(string: "Credit Line General Terms and Conditions",
                                                       attributes:[.link: URL(string: ServiceUrl.CREDIT_LINE_TC)!,
                                                                   .font: font2]))
        
        fullAttributedString.append(NSAttributedString(string: " and ",
                                                       attributes: [.font: font1]))
        
        fullAttributedString.append(NSAttributedString(string: "Other Terms and Conditions",
                                                       attributes:[.link: URL(string: ServiceUrl.OTHER_TC)!,
                                                                   .font: font2]))
        
        fullAttributedString.append(NSAttributedString(string: " on the Stashfin App/Website.",
                                                       attributes: [.font: font1]))
        
        aggrementTextView.setProperties(attributedText: fullAttributedString)
    }
    
    private func callRegisterService() {
        
        let param: [String : Any] = ["mode"         : "register_supp_user",
                                     "name"         : nameView.getFieldValue(),
                                     "nick_name"    : nickNameView.getFieldValue(),
                                     "phone"        : mobileView.getFieldValue(),
                                     "gender"       : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_GENDER)"]?.name),
                                     "email"        : emailView.getFieldValue(),
                                     "city"         : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name)]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_SUP_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    self.moveToListScreen()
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
    
    private func moveToListScreen() {
        if let vc = CommonUtils.shared().getSpecificVC(targetClass: SCListVC.self, navController: CommonHandler.shared().homeNavController) as? SCListVC {
            vc.getAllCardDetails()
            CommonHandler.shared().homeNavController.popToViewController(vc, animated: true)
        }
        else {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)

            if let vc = st.instantiateViewController(withIdentifier: "SCListVC") as? SCListVC {
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
    }
}

extension ApplicantDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        moveToListScreen()
        return
        
        if nameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_NAME)
            return
        }
        else if nickNameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_NICK_NAME)
            return
        }
        else if mobileView.getFieldValue().count != Constants.MOBILE_NUMBER_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_MOBILE_NUMBER)
            return
        }
        else if selectedLOVDic["\(TAG_GENDER)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_GENDER)
            return
        }
        else if !emailView.getFieldValue().isEmpty && !emailView.getFieldValue().isValidEmail {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
            return
        }
        else if selectedLOVDic["\(TAG_CITY)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
            return
        }
        
        callRegisterService()
    }
}

extension ApplicantDetailVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}
