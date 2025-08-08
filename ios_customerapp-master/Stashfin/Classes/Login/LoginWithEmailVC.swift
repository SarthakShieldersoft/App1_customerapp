//
//  LoginWithEmailVC.swift
//  Stashfin
//
//  Created by Mac on 08/02/17.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation
import UIKit
import CoreData
import Firebase


class LoginWithEmailVC: UIViewController {
    
    @IBOutlet weak var staticLavel1: UILabel!
    @IBOutlet weak var staticLavel2: UILabel!
    
    @IBOutlet weak var emailIdView: CustomTextFieldView!
    @IBOutlet weak var passwordView: CustomTextFieldView!
    
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var forgotPasswordButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
        
    private let TAG_CHECK_PASSWORD_EXIST = 10000
    private let TAG_LOGIN_WITH_PASSWORD  = 10001

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = Color.LIGHTER_GRAY
        
        setProperties()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        //Reset to default
        resetScreen()
        clearData()
    }
    
    private func clearData() {
        
        emailIdView.setFieldValue()
        passwordView.setFieldValue()
    }
    
    private func setProperties() {
        staticLavel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        staticLavel2.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        emailIdView.setProperties(placeHolder: "Email ID / Mobile No.", type: .Email)
        passwordView.setProperties(placeHolder: "Password", type: .Password, showRightIcon: true)
       
        forgotPasswordButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        forgotPasswordButton.isEnabled = true
        forgotPasswordButton.setTitleColor(Color.DARK_RED, for: .normal)
        
        staticLavel2.text = "Enter your registered Email ID / Mobile Number"
    }
    
    private func resetScreen() {
        passwordView.isHidden = true
        forgotPasswordButton.isHidden = true
        
        setButtonTitle()
    }
    
    private func setButtonTitle() {
        if passwordView.isHidden {
            self.buttonView.setProperties(nextBtnTitle: "Continue", delegate: self, tag: TAG_CHECK_PASSWORD_EXIST)
        }
        else {
            self.buttonView.setProperties(nextBtnTitle: "Log In", delegate: self, tag: TAG_LOGIN_WITH_PASSWORD)
        }
    }
    
    private func refreshFields() {
        emailIdView.setFieldValue()
        passwordView.setFieldValue()
    }
    
    @IBAction func backButtonAction(_ sender: UIButton) {
        CommonHandler.shared().loginNavController.popViewController(animated: true)
    }
    
    @IBAction func forgotPasswordButtonAction(_ sender: UIButton) {        
        CommonHandler.shared().navigateToScreen(id: LandingPage.FORGOT)
    }
    
    private func checkEmailMobileField() -> Bool {
        if emailIdView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: "Please enter valid email id / mobile number")
            return false
        }
        else if emailIdView.getFieldValue().isNumeric {
            if !emailIdView.getFieldValue().isValidPhone {
                CommonAlert.shared().showAlert(message: "Please enter valid mobile number")
                return false
            }
        }
        else if !emailIdView.getFieldValue().isValidEmail {
            CommonAlert.shared().showAlert(message: "Please enter valid email id")
            return false
        }
        return true
    }
}

extension LoginWithEmailVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if tag == TAG_CHECK_PASSWORD_EXIST {
            self.view.endEditing(true)
            
            if checkEmailMobileField() {
                checkPasswordExist()
            }
        }
        else if tag == TAG_LOGIN_WITH_PASSWORD {
            self.view.endEditing(true)

            if checkEmailMobileField() {
                if passwordView.getFieldValue().isEmpty {
                    CommonAlert.shared().showAlert(message: "Please enter password")
                    return
                }
                
                let param: [String : String] = ["phone_email"   : emailIdView.getFieldValue(),
                                                "password"      : passwordView.getFieldValue()]
                
                callLoginService(param: param)
            }
        }
    }
    
    private func checkPasswordExist() {
        var param: [String : String] = ["mode"          : "password_Chk",
                                        "phone_email"   : emailIdView.getFieldValue()]
                
        
#if SENTINEL
        param["app_type"] = "army"
#endif

        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                
                if dictionary["password_found"] as? Bool == true {
                    self.passwordView.isHidden = false
                    self.forgotPasswordButton.isHidden = false
                    self.setButtonTitle()
                }
                else {
                    self.forgotPasswordButtonAction(self.forgotPasswordButton)
                }
            }
            
        }, failure: { (error, responseObj) in
                        
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func callLoginService(param: [String : String]) {
        
        var param = param
        param["device_id"]  = CommonUtils.shared().getDeviceID()
        param["source"]     = CommonUtils.shared().getSourceOS()
        param["lang"]       = Constants.LANGUAGE
        param["mode"]       = "login"
        
#if SENTINEL
        param["app_type"] = "army"
#endif

        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: LoginModelClasses.UserModel.self) { data in
                    CommonHandler.shared().handleLoginSuccessNavigation(mobileNumber: nil, loginData: data)
                }
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}
