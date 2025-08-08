//
//  NewLoginVM.swift
//  Stashfin
//
//  Created by Kshitij Negi on 21/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit
import Bond
import CoreTelephony

class NewLoginVM {
    
    let randomString = Observable<String>("")
    let sendMsgFailCount = Observable<Int>(0)
    let verifyView = Observable<Bool>(false)
    let errorView = Observable<Bool>(false)
    let mobileNumber = Observable<String?>("")
    let resendSMS = Observable(false)
    let noSimError = Observable(false)
    let changeNumber = Observable(true)
    let requestOTP = Observable(false)
    let recipientNumber = Observable<String>("")
    
    func getTextForTitle1() -> String {
        return "Login or Create a\nNew Account"
    }
    
    func getPlaceHolderText() -> String {
        return "Enter your mobile number"
    }
    
    func nxtButtonText() -> String {
        return self.requestOTP.value ? "Request OTP" : "Proceed Securely"
    }
    
    var isAvailableSIM: Bool {
        
        let networkInfo = CTTelephonyNetworkInfo()
        if let carriers = networkInfo.serviceSubscriberCellularProviders, !carriers.isEmpty {
            // carriers have two keys - "0000000100000001" & "0000000100000002"
            // ["0000000100000002"] key is for eSIM
            // In airplane mode all sim information received
            // When SIM is not present only carrierName is received
            
            //Check Physical SIM
            if let carrier = carriers["0000000100000001"], carrier.carrierName?.isEmpty == false, carrier.mobileNetworkCode?.isEmpty == false {
                return true
            }
            
            //Check eSIM
            if let carrier = carriers["0000000100000002"], carrier.carrierName?.isEmpty == false, carrier.mobileNetworkCode?.isEmpty == false {
                return true
            }
        }
        
        return false
    }
            
    func setTermsAgreementView() -> NSMutableAttributedString {
        let font = CustomFont.shared().GETFONT_REGULAR(14)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "By creating an account, I agree with the ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "End User Licence Agreement",
                                                       attributes:[.link: URL(string: ServiceUrl.LICENCE_AGREEMENT)!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Privacy Policy",
                                                       attributes:[.link: URL(string: ServiceUrl.PRIVACY_POLICY)!,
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
        /*
        fullAttributedString.append(NSAttributedString(string: " , ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        
        fullAttributedString.append(NSAttributedString(string: "Credit Line General Terms and Conditions",
                                                       attributes:[.link: URL(string: ServiceUrl.CREDIT_LINE_TC)!,
                                                                   .font: font]))
        */
        
        fullAttributedString.append(NSAttributedString(string: " and ",
                                                       attributes: [.font: font, .foregroundColor: UIColor.lightGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Fair Practice Code",
                                                       attributes:[.link: URL(string: ServiceUrl.MAIN_WEB_URL+"fpc")!,
                                                                   .font: font]))
        
        fullAttributedString.append(NSAttributedString(string: " on the Stashfin app/ website.",
                                                       attributes: [.font: font,.foregroundColor: UIColor.lightGray]))
        return fullAttributedString
    }
    
    
    func showVerifyView() {
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "gc_1_btn_get_started", parameters: ["reverse_number" : self.recipientNumber.value])

        guard let vc = UIStoryboard(name: Storyboard.SENDSMS_STORY, bundle: nil).instantiateViewController(withIdentifier: "MessageVerifyViewController") as? MessageVerifyViewController else { return }
        vc.modalPresentationStyle = .overCurrentContext
        vc.delegate = self
        vc.phoneNumber = mobileNumber.value ?? ""
        vc.token = "login:\(randomString.value)"
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }
    
    func showErrorView() {
        guard let vc = UIStoryboard(name: Storyboard.SENDSMS_STORY, bundle: nil).instantiateViewController(withIdentifier: "MessageFailedViewController") as? MessageFailedViewController else { return }
        vc.modalPresentationStyle = .overCurrentContext
        vc.delegate = self
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }
    
    func showNoSimView() {
        guard let vc = UIStoryboard(name: Storyboard.SENDSMS_STORY, bundle: nil).instantiateViewController(withIdentifier: "NoSimAlertViewController") as? NoSimAlertViewController else { return }
        vc.modalPresentationStyle = .overCurrentContext
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }
    
    func showMobileMismatchView() {
        guard let vc = UIStoryboard(name: Storyboard.SENDSMS_STORY, bundle: nil).instantiateViewController(withIdentifier: "MobileMismatchViewController") as? MobileMismatchViewController else { return }
        vc.modalPresentationStyle = .overCurrentContext
        vc.delegate = self
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }
}


extension NewLoginVM: MessageActionProtocol {
    func resend() {
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_1_retry_sms_btn", parameters: ["reverse_number" : self.recipientNumber.value])

        CommonHandler.shared().currentNavController.dismiss(animated: true) {
            self.resendSMS.value = true
        }
    }
    
    func changeNumberAction() {
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_1_login_other_btn", parameters: ["reverse_number" : self.recipientNumber.value])

        CommonHandler.shared().currentNavController.dismiss(animated: true, completion: nil)
        mobileNumber.value = ""
        changeNumber.value = true
    }
    
    func raiseTicketAction() {
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_3_raise_ticket_btn")

        CommonHandler.shared().currentNavController.dismiss(animated: true) {
            CommonHandler.shared().createHeaderView()
            
            let vc = WebPageVC()
            vc.setData(url: "https://www.stashfin.com/contact-us?fic=true&", urlType: .WEB_LINK)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
    
    func continueWithOTP() {
        CommonHandler.shared().currentNavController.dismiss(animated: true) {
            self.requestOTP.value = true
        }
    }
    
    func onShowError() {
        CommonHandler.shared().currentNavController.dismiss(animated: true) {
            self.errorView.value = true
        }
    }
    
    func onSuccess(dataModel: LoginModelClasses.UserModel?) {
        CommonHandler.shared().currentNavController.dismiss(animated: true, completion: nil)
        
        guard let data = dataModel else { return }
        
        if !(data.mobile_match ?? true) {
            self.showMobileMismatchView()
            return
        }
        
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_1_rev_success", parameters: ["reverse_number" : self.recipientNumber.value])

        CommonHandler.shared().handleLoginSuccessNavigation(mobileNumber: mobileNumber.value, loginData: data)
    }
    
    func callGetOtpService(){
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "cf_2_send_otp_btn")

        Webservices.shared().callSendLoginOTP(mobileNumber: mobileNumber.value ?? "") { [weak self] isSuccess in
            guard let `self` = self else { return }
            StoredData.shared().mobileNumber = self.mobileNumber.value ?? ""
            if isSuccess {
                DispatchQueue.main.async {
                    guard let vc = UIStoryboard(name: Storyboard.LOGIN_FLOW, bundle: nil).instantiateViewController(withIdentifier: "EnterPasswordViewController") as? EnterPasswordViewController else { return }
                    vc.mobileNumber = self.mobileNumber.value
                    CommonHandler.shared().loginNavController.pushViewController(vc, animated: true)
                }
            }
        }
    }
}

