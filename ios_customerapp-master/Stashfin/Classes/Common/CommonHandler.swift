//
//  CommonHandler.swift
//  Stashfin
//
//  Created by Mac on 06/01/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation
import YMChat
import Lottie
import FBSDKCoreKit
import FacebookCore
import Firebase
import Flutter

class CommonHandler: NSObject {
    
    private static var instance: CommonHandler?
    static func shared() -> CommonHandler{
        if instance == nil {
            instance = CommonHandler()
        }
        return instance!
    }
    
    var loginNavController: UINavigationController! //Used from Splash untill Menu/Dashboard
    var homeNavController: UINavigationController! //Used after Menu/Dashboard untill logout
    var currentNavController: UINavigationController! //Used at common places like CommonAlert/LOVField/Webservices Loader
    var leftMenuVC: UIViewController!
    
    private(set) var journeyHeaderView: JourneyHeaderView?
    private(set) var headerHomeView: HeaderHomeView?
    private(set) var mpinHeaderView: MPINHeaderView?
    private var statusBarView: UIView?
    private var textPopupView: CustomPopupView!
    
    private let TAG_TNC_POPUP           = 100001
    private let TAG_CARD_STATUS_POPUP   = 100002
    
    // MARK: - Manage Navigation
    
    func navigationHandleBasedOnLoginData(fromLogin: Bool = false)
    {
        if let loginData = StoredData.shared().loginDataModel
        {
            if fromLogin {
                StoredData.shared().setIsLoggedIn(status: true)
                CommonUtils.shared().saveData(value: true, key: UserDefaultKey.SKIP_REGISTRATION)
            }
            
            if let page = loginData.landing_page
            {
                if page == LandingPage.BASIC_CHECK_ELIGIBILITY {
                    //1:  check_eligibility (show next page of libr8 journey Thank You page of libr8 Forcely)
                    
                    self.navigateToScreen(id: LandingPage.THANK_YOU)
                }
                else {
                    self.navigateToScreen(id: page, updateBankAccount: loginData.bank_update_status?.isEmpty == false, bankUpdateStatus: loginData.bank_update_status)
                }
            }
            else {
                //5: if you not receive any landing page or blank landing page then show next page of libr8 journey Thank You page of libr8 Forcely
                
                self.navigateToScreen(id: LandingPage.THANK_YOU)
            }
        }
    }
    
    private func resetForJourney() {
        self.currentNavController = self.loginNavController
//        self.homeNavController = nil
        self.removeHeaderView()
        self.removeHeaderHomeView()
    }
    
    func navigateToScreen(id: String, mobileNumber: String? = "", response: [String : Any]? = nil, fromJourney: Bool? = true, updateBankAccount: Bool? = false, bankUpdateStatus: String? = "") {
        
        if fromJourney == true {
            resetForJourney()
        }
        
        //For Elv8 user landing_page = el_dashboard received in journey flow while from login landing_page = congratulations received so set the new landing_page
        //mode - ele8_references, congratulation_submitted, submitDocumentUpload, profile_pic_upload, submiteAddressProofDoc
        StoredData.shared().setLandingPage(page: id)

        if id == LandingPage.NEWLOGINVC {
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "NewLoginVC", storyboardName: Storyboard.LOGIN_FLOW), animated: true)
        }
        else if id == LandingPage.FORGOT {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ForgotPasswordVC", storyboardName: Storyboard.LOGIN_FLOW), animated: true)
        }
        else if id == LandingPage.BASIC_1 {
            self.createHeaderView()
            
            let st = UIStoryboard(name: Storyboard.USERJ1, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "BasicDetailVC") as? BasicDetailVC {
                vc.setMobileNumber(mobile: mobileNumber!)
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.ARMY_PROFFESSIONAL_DETAILS{
            self.createHeaderView()
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ArmyProfessionalDetailVC", storyboardName: Storyboard.USERJ1), animated: true)
        }
        else if id == LandingPage.SCAN_QR_CODE{
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "QRScannerViewController", storyboardName: Storyboard.USERJ1), animated: true)
        }
        else if id == LandingPage.BASIC_2 {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "BasicEmploymentDetailVC", storyboardName: Storyboard.USERJ1), animated: true)
        }
        else if id == LandingPage.BASIC_3 {
            self.createHeaderView()
            
#if SENTINEL
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SentinalBasicAddressDetailVC", storyboardName: Storyboard.USERJ1), animated: true)
            
#elseif STASHFIN
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "BasicAddressDetailVC", storyboardName: Storyboard.USERJ1), animated: true)
#endif
        }
        else if id == LandingPage.BASIC_CONFIRM {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ConfirmBasicDetailVC", storyboardName: Storyboard.USERJ1), animated: true)
        }
        else if id == LandingPage.BASIC_CHECK_ELIGIBILITY {
            let st = UIStoryboard(name: Storyboard.USERJ1, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "BasicWaitLoaderVC") as? BasicWaitLoaderVC {
                if let dictionary = response, let eligibilityTimer = dictionary["check_eligibility_timer"] as? Int {
                    vc.setData(time: eligibilityTimer)
                }
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.BASIC_UPDATE_ADDRESS {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "UpdateAddressVC", storyboardName: Storyboard.USERJ1), animated: true)
        }
        else if id == LandingPage.UNDER_MAINTAINENCE {
            self.createHeaderView()
            
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                var options = TYOptions()
                options.title = "System under maintenance"
                options.subtitle = NSMutableAttributedString(string: "We are undergoing a system upgrade. We request you to try again after \(StoredData.shared().loginDataModel?.maintenance_time ?? "") to complete the onboarding process.", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(18)])
                options.logoImage = "under_maintainence"
                options.showJourneyHeader = true
                vc.setData(config: options)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.BASIC_REJECT || id == LandingPage.WAITLIST {
            self.createHeaderView()
            
            if let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "RejectVC", storyboardName: Storyboard.USERJ1) as? RejectVC {
                vc.setData(landingPage: id)
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.BASIC_CONGRATS {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "CongratulationVC", storyboardName: Storyboard.USERJ1), animated: true)
        }
        else if id == LandingPage.PERSONAL {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PersonalDetailVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.PROFESSIONAL_SALARIED || id == LandingPage.PROFESSIONAL_SALARIED_M40 || id == LandingPage.PROFESSIONAL_SALARIED_140K {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ProfessionalDetailVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.PROFESSIONAL_BUSINESS {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "BusinessDetailVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.DEDUPE_HOLD {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "DedupeHoldVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.BANK_STATEMENT_SALARIED || id == LandingPage.BANK_STATEMENT_BUSINESS {
            self.createHeaderView()
            
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "BankStatementVC") as? BankStatementVC {
                vc.setData(isSalaried: (id == LandingPage.BANK_STATEMENT_SALARIED))
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.DOCUMENTS_SALARY || id == LandingPage.DOCUMENTS_BUSINESS || id == LandingPage.DOCUMENTS_ADDRESS_PROOF || id == LandingPage.ARMY_DOC || id == LandingPage.DOCUMENTS_PL || id == LandingPage.PROFILE_PICTURE_UPLOAD || id == LandingPage.DOCUMENTS_ELV8 {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "DocumentDetailVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.THANK_YOU || id == LandingPage.THANK_YOU_LOC {
            
            if fromJourney == true {
                self.createHeaderView()
            }
            
            if updateBankAccount == true {
                
                if id == LandingPage.THANK_YOU {
                    let action: onButtonCallback? = {
                        //User will move to Dashboard
                        Webservices.shared().fetchLoginData { isSuccess in
                            if isSuccess {
                                CommonHandler.shared().navigationHandleBasedOnLoginData()
                            }
                        }
                    }
                    
                    //SA-4123
                    var attributedText = NSMutableAttributedString(string: "", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                    
                    if bankUpdateStatus?.lowercased() == "passed" {
                        attributedText = NSMutableAttributedString(string: "VERIFIED!!\nWe have successfully updated your new bank account details. All your future transactions will be reflected in your verified bank account.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                    }
                    else if bankUpdateStatus?.lowercased() == "rejected" {
                        attributedText = NSMutableAttributedString(string: "Verification Failed!!\nWe regret that your new bank account details could not be verified successfully. Please try again after sometime.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                    }
                    else if bankUpdateStatus?.lowercased() == "manual" {
                        attributedText = NSMutableAttributedString(string: "Verification Pending!!\nYour new bank account details is under review, Please wait for 24 hours to check the status.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                    }
                    
                    self.handleThankYouScreen(onButtonAction: action, title: "Thank you!", subtitle: attributedText, buttonTitle: fromJourney == true ? "Continue" : "Go to Home", logoImage: "thankyou_round")
                }
            }
            else {
                
#if SENTINEL
                let action: onButtonCallback? = {
                    exit(-1)
                }
                
                let attributedText = NSMutableAttributedString(string: "Your application for Sentinel Line of Credit is successfully submitted.\n\nYour request will be processed within 24 hours.\n\nJai Hind", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                
                self.handleThankYouScreen(onButtonAction: action, title: "Thank you!", subtitle: attributedText, buttonTitle: "Close", logoImage: "SaluteThankYouPage.gif")
                
#elseif STASHFIN
                if id == LandingPage.THANK_YOU {
                    let action: onButtonCallback? = {
                        exit(-1)
                    }
                    
                    let attributedText = NSMutableAttributedString(string: "We sincerely thank you for providing us with your details. Your application has been successfully submitted. You will receive a notification on the Stashfin App once your credit line is unlocked.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                    
                    self.handleThankYouScreen(onButtonAction: action, title: "Thank you!", subtitle: attributedText, buttonTitle: "Close", logoImage: "thankyou_round")
                }
                else if id == LandingPage.THANK_YOU_LOC {
                    let action: onButtonCallback? = {
                        //User will move to Dashboard
                        Webservices.shared().fetchLoginData { isSuccess in
                            if isSuccess {
                                CommonHandler.shared().navigationHandleBasedOnLoginData()
                            }
                        }
                    }
                    
                    let attributedText = NSMutableAttributedString(string: "Your application has been successfully submitted! You will receive a notification once your credit limit will be increased.\nTill then you can use your current sanctioned limit.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                    
                    
                    self.handleThankYouScreen(onButtonAction: action, title: "Thank you!", subtitle: attributedText, buttonTitle: "Use Current Limit", logoImage: "thankyou_round")
                }
#endif
            }
        }
        else if id == LandingPage.VERIFY_ADDRESS {
            self.createHeaderView()
            
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "AddressVerificationVC") as? AddressVerificationVC {
#if SENTINEL
                vc.setData(urlType: .ARMY_APP)
#elseif STASHFIN
                vc.setData(urlType: .ENHANCE_LOC)
#endif
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.LOAN_APPROVED || id == LandingPage.LOAN_SANCTION || id == LandingPage.LOAN_APPROVE_MIN || id == LandingPage.LOAN_APPROVE_LOC {
            self.createHeaderView()
            
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            if let vc = st.instantiateViewController(withIdentifier: "ApprovedVC") as? ApprovedVC {
                vc.setData(landingPage: id)
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.ACCOUNT_DETAIL_SALARY || id == LandingPage.ACCOUNT_DETAIL_BUSINESS {
            
            if fromJourney == true {
                self.createHeaderView()
            }
            
            //User can update bank account from journey 3 dot menu and from Profile
            if updateBankAccount == true {
                //SA-4024:: Update Bank account will work with only PD, RPD will not use for Update Bank Account, So please do this for only PD.
                let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "BankDetailVC", storyboardName: Storyboard.USERJ2) as! BankDetailVC
                vc.setData(fromJourney: fromJourney!, updateBankAccount: updateBankAccount!)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
            else {
                if let showRPDPage = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .rpd_banking, subKey: "showRPDPage") as? Bool, showRPDPage {
                    self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "RPDAccountVerifyVC", storyboardName: Storyboard.USERJ2), animated: true)
                }
                else {
                    self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "BankDetailVC", storyboardName: Storyboard.USERJ2), animated: true)
                }
            }
        }
        else if id == LandingPage.ENACH {
            if fromJourney == true {
                self.createHeaderView()
            }

            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "GenerateeNACHVC", storyboardName: Storyboard.USERJ2) as! GenerateeNACHVC
            vc.setData(fromJourney: fromJourney!, updateBankAccount: updateBankAccount!)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else if id == LandingPage.REFERENCE {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ReferenceVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.ARMY_REFERENCE {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ReferenceDetailsVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.OFFLINE_KYC {
            self.createHeaderView()
            
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "OfflineKYCVC") as? OfflineKYCVC {
                vc.setData(data: response)
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.ESIGN {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ESignVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.SCHEDULE_PICKUP {
            self.createHeaderView()
            
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "SchedulePickupVC") as? SchedulePickupVC {
                vc.setData(data: response)
                self.loginNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.SIGNATURE {
            self.createHeaderView()
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SignatureIntroVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.TELEGRAM {
            self.createHeaderView()
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "TelegramVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.FCRSelection {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "FCRSelectionViewController", storyboardName: Storyboard.USERJ3), animated: true)
        }
        else if id == LandingPage.FCRIntro {
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "FCRIntroViewController", storyboardName: Storyboard.USERJ3), animated: true)
        }
        else if id == LandingPage.APPLICATION_STATUS {
            self.createHeaderView()
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ApplicationStatusVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.MissingDetails {
            self.createHeaderView()
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "MissingDetailsVC", storyboardName: Storyboard.USERJ1), animated: true)
        }
        else if id == LandingPage.REF_VERIFICATION_PENDING {
            self.createHeaderView()

            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                var options = TYOptions()
                
                let attributedText = NSMutableAttributedString(string: "Just one more step before you unlock instant funds into your bank account.\n\nPlease ask your reference to authenticate your details by clicking on the link sent via SMS.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
                                
                options.title = "Reference verification pending"
                options.subtitle = attributedText
                options.logoImage = "ic_pending_reference"
                vc.setData(config: options)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.RFD_HOLD {
            self.createHeaderView()

            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "RFDHoldVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else if id == LandingPage.CB_ELIGIBLE {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "CBLowCreditScoreVC", storyboardName: Storyboard.CREDIT_BUILDER), animated: true)
        }
        else if id == LandingPage.CB_INTRO {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "CBCreditIntroVC", storyboardName: Storyboard.CREDIT_BUILDER), animated: true)
        }
        else if id == LandingPage.CB_CHECK_ELIGIBLITY {
            self.createHeaderView()

            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                var options = TYOptions()
                
                options.onButtonAction = {
                    Webservices.shared().callCBCheckEligiblity()
                }
                
                let attributedText = NSMutableAttributedString()
                
                attributedText.append(NSMutableAttributedString(string: "You have unlocked your balance disbursal amount.\n\nYou will be notified once the money is disbursed into your bank account.\n\n\n\n", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)]))
                attributedText.append(NSMutableAttributedString(string: "Check your eligiblity for the next offer with Stashfin.", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(18)]))

                options.title = "Congratulations!"
                options.subtitle = attributedText
                options.buttonTitle = "Check Eligiblity"
                options.logoImage = "trophy"
                vc.setData(config: options)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.CB_PAYMENT_SUCCESS {
            self.createHeaderView()

            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                var options = TYOptions()
                
                let attributedText = NSMutableAttributedString()
                
                attributedText.append(NSMutableAttributedString(string: "Congratulations on beginning your financial wellness journey with Stashfin Credit Builder.\n\nYou will be notified when the money is disbursed into your Bank Account.\n\n\n\n", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)]))
                attributedText.append(NSMutableAttributedString(string: "It can take up to 2 working days for the funds to reflect in your Bank Account.", attributes: [.font : CustomFont.shared().GETFONT_ITALIC(14)]))

                options.title = "Payment Successful!"
                options.subtitle = attributedText
                options.logoImage = "trophy"
                vc.setData(config: options)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
        else if id == LandingPage.CB_PROCESSING_FEE {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "CBProcessingFeesVC", storyboardName: Storyboard.CREDIT_BUILDER), animated: true)
        }
        else if id == LandingPage.CB_APPROVAL {
            self.createHeaderView()
            
            self.loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "CBLoanApprovedVC", storyboardName: Storyboard.CREDIT_BUILDER), animated: true)
        }
        else if id == LandingPage.FCRDashBoard || id == LandingPage.ELV8_DashBoard || StoredData.shared().isElv8User() || StoredData.shared().isCreditBuilderUser() {
            
            if id == LandingPage.ELV8_DashBoard || StoredData.shared().isElv8User() {
                Webservices.shared().callElv8HomeDashboardMode { isSuccess in
                    let storyboard = UIStoryboard.init(name: Storyboard.HOME, bundle: nil)
                    self.loginNavController.pushViewController(storyboard.instantiateInitialViewController()!, animated: false)
                }
            }
            else {
                let storyboard = UIStoryboard.init(name: Storyboard.HOME, bundle: nil)
                self.loginNavController.pushViewController(storyboard.instantiateInitialViewController()!, animated: false)
            }
        }
        else {
            Webservices.shared().getCardDetailsFromServer { isSuccess in

                //we will not call locDetails api for self funding rejected customers.
                if StoredData.shared().isSelfFundingUser() {
                    let storyboard = UIStoryboard.init(name: Storyboard.HOME, bundle: nil)
                    self.loginNavController.pushViewController(storyboard.instantiateInitialViewController()!, animated: false)
                }
                else {
                    Webservices.shared().getLOCDetailsFromServer { (success, error) in
                        let storyboard = UIStoryboard.init(name: Storyboard.HOME, bundle: nil)
                        self.loginNavController.pushViewController(storyboard.instantiateInitialViewController()!, animated: false)

                        if let error = error {
                            CommonAlert.shared().showAlert(message: error)
                        }
                    }
                }
            }
        }
        
        self.showFloatingButton()
    }
    
    private func handleThankYouScreen(onButtonAction: onButtonCallback?, title: String, subtitle: NSMutableAttributedString, buttonTitle: String, logoImage: String) {
        let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
            var options = TYOptions()
            
            options.onButtonAction = onButtonAction
            options.title = title
            options.subtitle = subtitle
            options.buttonTitle = buttonTitle
            options.logoImage = logoImage
            vc.setData(config: options)
            self.currentNavController.pushViewController(vc, animated: true)
        }
    }
    
    private func checkSessionAndMove() {
        
        Webservices.shared().fetchLoginData(allowOfflineAlert: false) { isSuccess in
            if isSuccess {
                self.handleLoginScreen(waitTime: 2.0)
                
                //mpin is not set
                let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                
                if let vc = st.instantiateViewController(withIdentifier: "ManageMPinVC") as? ManageMPinVC {
                    vc.setData(fromDirectLogin: true)
                    self.loginNavController.pushViewController(vc, animated: true)
                }
            }
            else {
                CommonHandler.shared().navigateToScreen(id: LandingPage.NEWLOGINVC)
            }
        }
    }
    
    func downloadAndSavePDF(url: URL, fileName: String) {
        
        let task = URLSession.shared.downloadTask(with: url) { localURL, urlResponse, error in
            if let localURL = localURL, let documentsUrl = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                
                let destinationFileUrl = documentsUrl.appendingPathComponent("\(fileName)")
                
                // check if file exists
                if FileManager.default.fileExists(atPath: destinationFileUrl.path) {
                    do {
                        // delete file
                        try FileManager.default.removeItem(atPath: destinationFileUrl.path)
                        
                        self.downloadAndSavePDF(url: url, fileName: fileName)
                    }
                    catch { }
                }
                else {
                    do {
                        try FileManager.default.copyItem(at: localURL, to: destinationFileUrl)
                        
                        //Show UIActivityViewController to save the downloaded file
                        let activityViewController = UIActivityViewController(activityItems: [destinationFileUrl], applicationActivities: nil)
                        DispatchQueue.main.async {
                            Webservices.shared().hideLoader(hideLoader: true)
                            CommonHandler.shared().currentNavController.present(activityViewController, animated: true, completion: nil)
                        }
                    }
                    catch { }
                }
            }
            else {
                DispatchQueue.main.async {
                    Webservices.shared().hideLoader(hideLoader: true)
                    CommonAlert.shared().showAlert(message: "Error while downloading")
                }
            }
        }
        
        task.resume()
    }

    func downloadCreditReport(){
        
        Webservices.shared().showLoader(showLoader: true)
        
        let param: [String : Any] = ["mode"         : "loan_agreement_email",
                                     "is_download"  : true,
                                     "cibil_sent"   : true]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    
                    guard let pdfUrl = dictionary["loan_agrements"] as? String, !pdfUrl.isEmpty, let url = URL(string: pdfUrl) else {
                        Webservices.shared().hideLoader(hideLoader: true)
                        
                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["loan_agrements"]))
                        return
                    }
                    
                    self.downloadAndSavePDF(url: url, fileName: "CreditReport_\(Date().timeStamp()).pdf")
                }
            }
            
        }, failure: { (error, responseObj) in
            
            Webservices.shared().hideLoader(hideLoader: true)
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            Webservices.shared().hideLoader(hideLoader: true)
        })
    }
    
    func handleLoginFromSplash() {
        GPSInfoUtil.shared().initializeLocationManager()
        GPSInfoUtil.shared().startUpdatingLocation()

        //Conndition1 -> If MPIN is set show MPIN screen
        //Conndition2 -> If MPIN is not set, check session -> A). If session is active -> move to Enable MPIN screen.   B). If session is not active -> move to login screen
        if StoredData.shared().getMPINStatus()
        {
            //when user back from AppLock - show login screen
            CommonHandler.shared().handleLoginScreen(waitTime: 0.5)

            CommonHandler.shared().openValidateMPINScreen()
        }
        else {
            checkSessionAndMove()
        }
    }
    
    func logFBAndAnalyticsEvent(eventName: String, parameters: [String : Any]? = nil) {
#if STASHFIN
        
        if !ServiceUrl.TESTING_MODE {
            //Facebook Events
            
            if let params = parameters {
                var dict: [AppEvents.ParameterName : Any] = [:]
                
                for (key, value) in params {
                    dict[AppEvents.ParameterName(key)] = value
                }
                
                AppEvents.shared.logEvent(AppEvents.Name(rawValue: eventName), parameters: dict)
            }
            else {
                AppEvents.shared.logEvent(AppEvents.Name(rawValue: eventName))
            }
            
            /*
             let params: [AppEvents.ParameterName : Any] = [AppEvents.ParameterName("client")        : "iOS",
             AppEvents.ParameterName("app_version")   : ServiceUrl.API_VERSION,
             AppEvents.ParameterName("customer_id")   : CommonUtils.shared().getValidatedString(string: loginData.customer_id),
             AppEvents.ParameterName("device_id")     : CommonUtils.shared().getDeviceID(),
             AppEvents.ParameterName("is_release")    : 1,
             AppEvents.ParameterName("screen_class")  : "NewLoginVC",
             AppEvents.ParameterName("screen_name")   : "Login"]
             AppEvents.shared.logEvent(AppEvents.Name(rawValue: "UserLoggenIn"), parameters: params)
             */
            
            
            //Firebase Events
            /*
             https://firebase.google.com/docs/analytics/get-started?platform=ios
             
             To view this event in the Xcode debug console, enable Analytics debugging:
             
             In Xcode, select Product > Scheme > Edit scheme...
             Select Run from the left menu.
             Select the Arguments tab.
             In the Arguments Passed On Launch section, add -FIRAnalyticsDebugEnabled, -FIRDebugEnabled
             
             To disable debug logging set the following application argument: -noFIRAnalyticsDebugEnabled
             */
            Analytics.logEvent(AnalyticsEventScreenView, parameters: [
                AnalyticsParameterScreenName: eventName,
            ])
            
            if let params = parameters {
                Analytics.logEvent(eventName, parameters: params)
            }
            else {
                Analytics.logEvent(eventName, parameters: [:])
            }
        }
        
#endif
    }
    
    //if user login via sms/otp - this method called
    func handleLoginSuccessNavigation(mobileNumber: String?, loginData: LoginModelClasses.UserModel)
    {
        StoredData.shared().mobileNumber = mobileNumber ?? ""
        StoredData.shared().setLoginData(model: loginData)
        StoredData.shared().setNewVirCardPopupAfterLogin(status: true)

        if StoredData.shared().loginDataModel?.new_user ?? false {
            CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "login_phone")

            self.navigateToScreen(id: LandingPage.BASIC_1)
        }
        else {
            handleLoginScreen(waitTime: 2.0)

            if StoredData.shared().getMPINStatus() {
                self.managePopupsAndNavigation()
            }
            else {
                //If MPIN is not set, move to Enable MPIN screen.
                let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)

                if let vc = st.instantiateViewController(withIdentifier: "ManageMPinVC") as? ManageMPinVC {
                    vc.setData(fromDirectLogin: true)
                    self.loginNavController.pushViewController(vc, animated: true)
                }
            }
        }
        
        Webservices.shared().uploadDeviceInfoService()

        Webservices.shared().updateFirebaseTokenService()

        Webservices.shared().updateHelpVideoStatusOnServer()

        //If login from other user then clear data from local for other user
        CoreDataOperations.shared().deleteAllHelpVideoDetail(ForLoggedinUser: false)
        
        self.showFloatingButton()
    }
    
    private func managePopupsAndNavigation() {
        self.navigationHandleBasedOnLoginData(fromLogin: true)
        
        //Note- As we have used many popups which come at home screen, so we need to handle these popups, 1 popup should come in 1 login, multiple popups should not come in 1 login
        
        //show terms and condition popup on any page after login.
        if StoredData.shared().loginDataModel?.tnc_acceptance == true {
            self.showTNCPopup()
        }
        //show card status popup on any page after login.
        else if let status = StoredData.shared().loginDataModel?.card_use_status, status.lowercased() == "activate" || status.lowercased() == "enable" {
            self.showCardStatusPopup(isActivate: status.lowercased() == "activate")
        }
    }
    
    func openValidateMPINScreen() {
        var options = ALOptions()
        options.onSuccessfulDismiss = { (mode: ALMode?) in
            if mode != nil {
                self.managePopupsAndNavigation()
                
                //Redirect to respective Push Notification Redirection Page after MPIN Login
                if let apnsInfo = StoredData.shared().apnsInfo {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        DispatchQueue.main.async {
                            self.handlePushNotificationRedirection(redirectionPage: apnsInfo.redirectionPage, notifiationID: apnsInfo.notificationID, type: apnsInfo.type, videoURL: apnsInfo.videoURL)
                            
                            //Reset APNS Info After Redirection
                            StoredData.shared().setAPNSNotificationInfo()
                        }
                    }
                }
                else if let deepLinkInfo = StoredData.shared().deepLinkInfo {
                    if let redirectPage = deepLinkInfo.redirectPage, let tab = deepLinkInfo.tab {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            DispatchQueue.main.async {
                                CommonHandler.shared().deepLinkPushNotificationNavigation(redirectionPage: redirectPage, tab: tab)

                                //Reset DeepLink Info After Redirection
                                StoredData.shared().setDeepLinkInfo()
                            }
                        }
                    }
                }
            }
        }
        
        AppLockVC.openScreen(with: .validate, and: options, fromDirectLogin: true)
    }
    
    private func handleLoginScreen(waitTime: Float) {
        //Insert login screen on navigation stack after moving to desired screen so that navigation flow appears seemless
        //Delay execution of block
        let time = DispatchTime(uptimeNanoseconds: DispatchTime.now().uptimeNanoseconds + (UInt64(waitTime) * 1000000000))
        
        DispatchQueue.main.asyncAfter(deadline: time) {
            
            DispatchQueue.main.async {
                if let _ = CommonUtils.shared().getSpecificVC(targetClass: NewLoginVC.self, navController: self.loginNavController) {
                    //NewLoginVC is already in navigation stack
                }
                else {
                    let vc: UIViewController = CommonUtils.shared().intializeViewController(vcIdentifier: "NewLoginVC", storyboardName: Storyboard.LOGIN_FLOW)
                    self.loginNavController.viewControllers.insert(vc, at: 1)
                }
            }
        }
    }
    
    func handleLOCErrors(responseObj: Any?, bgView: UIView) {
        //Error =======>>>>     {"status":200,"error":"Your credit history has changed. Upload NOC of recently closed loan to proceed. Error code (LOC_042)","error_code":"LOC_042","mode":"locWithdrawalRequest"}
        //Error =======>>>>     {"status":200,"error":"Amount is required","error_code":"","mode":"locGetTenure"}
        //Error =======>>>>     {"error":"Invalid Amazon pay customer Error code (LOC_101)","error_code":"LOC_101","mode":"locWithdrawalConfirm"}

        if let dictionary = responseObj as? [String : Any] {
            if let error = dictionary["error"] as? String {
                if error.lowercased().contains("invalid amazon pay customer") {
                    let popup: AmazonNotRegisterPopUp = .fromNib()
                    popup.setLayout(width: bgView.frame.size.width, height: bgView.frame.size.height)
                    popup.setProperties()
                    bgView.addSubview(popup)
                    popup.showPopup()
                }
                else {
                    var errorCode = ""
                    if let error_code = dictionary["error_code"] as? String {
                        errorCode = error_code
                    }
                    
                    var showTicket = false
                    if let ticket = dictionary["ticket"] as? Bool {
                        showTicket = ticket
                    }
                    
                    let cardPopup: LOCErrorPopupView = .fromNib()
                    cardPopup.setLayout(width: bgView.frame.size.width, height: bgView.frame.size.height)
                    cardPopup.setProperties(message: error, errorCode: errorCode, showTicket: showTicket)
                    bgView.addSubview(cardPopup)
                    cardPopup.showPopup()
                }
            }
        }
    }
    
    //SK Change - Unused
    func handleLOCNavigation(showIntro: Bool) {
        
        if StoredData.shared().checkLOCAvailable() {
            if ((StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical) && !StoredData.shared().isCardBlocked(cardType: .Physical)) || (StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual) && !StoredData.shared().isCardBlocked(cardType: .Virtual))) {
                
                openGetFundsScreen(showIntro: showIntro)
            }
            else {
                CommonAlert.shared().showAlert(message: "No Stashfin Card Found. Apply for Stashfin Card", okTitle: "Ok", okAction: { (action) in
                    
                    if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_CARDS) {
                        menuVC.tableCellTapAction(index: index)
                    }
                })
            }
        }
    }
    
    func isBillingOrFCPCustomer() -> Bool {
        
        if StoredData.shared().loginDataModel?.free_loc_eligible == true {
            //true means Billing/FCP cutomer
            return true
        }
        
        //false means Non Billing/Non FCP cutomer
        return false
    }
    
    func openGetFundsScreen(showIntro: Bool = false, transferMode: GFModel.TransferMode = .Bank) {
        if showIntro {
            //CAROUSEL_FREE_CARD - Move to free credit product - Get Funds
            homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "LoadCardIntroVC", storyboardName: Storyboard.HOME), animated: true)
        }
        else {
            let st = UIStoryboard(name: Storyboard.GET_FUNDS, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "GFSelectAmountVC") as? GFSelectAmountVC {
                vc.setData(transferMode: transferMode)
                homeNavController.pushViewController(vc, animated: true)
            }
        }
    }
    
    func presentLoginViewController() {
        
        if let vc = CommonUtils.shared().getSpecificVC(targetClass: NewLoginVC.self, navController: self.loginNavController) {
            Webservices.shared().logoutService()
            
            resetForJourney()
            
            self.currentNavController.popToViewController(vc, animated: !StoredData.shared().getMPINStatus())
            
            if !StoredData.shared().getMPINStatus() {
                //Do not reset login data model if MPIN is enabled as it is used in MPIN validation
                StoredData.shared().setLoginData(model: nil)
                self.removeMPINHeaderView()
            }
            else {
                openValidateMPINScreen()
            }
                        
            StoredData.shared().setCardData(model: nil)
            StoredData.shared().setLOCData(model: nil)
            StoredData.shared().setIsLoggedIn(status: false)
            StoredData.shared().setOpenPayBillEMIScreen(show: true)
        }
    }
    
    func checkPCREnabled() -> Bool {
        
#if SENTINEL
        if FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .sentinel_pcr_enable) {
            return true
        }
        else {
            return false
        }
        
#elseif STASHFIN
        if FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .pcr_enable_new) {
            return true
        }
        else {
            return false
        }
#endif
    }
    
    func moveToPaymentScreen(urlType: URLType = .BILL_EMI, showMenu: Bool = false) {
        if FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .payment_new_ios) == true {
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "PayNowVC", storyboardName: Storyboard.PAY_NOW) as! PayNowVC
            vc.setData(urlType: urlType, showMenu: showMenu)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else {
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "PayBillEMIVC", storyboardName: Storyboard.HOME) as! PayBillEMIVC
            vc.setData(urlType: urlType)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
    
    // MARK: - Manage Push Notification Redirection
    
    func handlePushNotificationRedirection(redirectionPage: Any?, notifiationID: Any?, notificationUrl: Any? = nil, type: String, videoURL: Any? = nil) {

        if let id = notifiationID as? String, !id.isEmpty {
            Webservices.shared().updateNotificationClick(notifiationID: id, type: type)
        }

        if let webUrl = notificationUrl as? String, let _ = URL(string: webUrl) {
            let vc = WebPageVC()
            vc.setData(url: webUrl, urlType: .WEB_LINK)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            return
        }
        
        self.deepLinkPushNotificationNavigation(redirectionPage: redirectionPage)
        
        //Display video only when user click on notification and url is not empty
        if let videoURL = videoURL as? String, !videoURL.isEmpty {
            // Delay execution of my block for 2 seconds.
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                DispatchQueue.main.async {
                    self.playVideo(url: videoURL)
                }
            }
        }
    }
    
    // MARK: - Manage Deep Link and Push Notification Redirection

    func deepLinkPushNotificationNavigation(redirectionPage: Any?, tab: String? = nil) {
        
        if let redirectionPage = redirectionPage as? String, !redirectionPage.isEmpty {
            
            switch redirectionPage.uppercased() {
                
            case "PAY NOW":
                //Move to Pay bills & EMI, if user is not on same screen
                if FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .payment_new_ios) == true {
                    if homeNavController.viewControllers.last?.isKind(of: PayNowVC.self) == false {
                        homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PayNowVC", storyboardName: Storyboard.PAY_NOW), animated: true)
                    }
                }
                else {
                    if homeNavController.viewControllers.last?.isKind(of: PayBillEMIVC.self) == false {
                        homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PayBillEMIVC", storyboardName: Storyboard.HOME), animated: true)
                    }
                }
                
            case "HOME":
                //Move to Home
                if let menuVC = leftMenuVC as? MenuVC {
                    menuVC.moveToHomeVC()
                }
                
            case "PAYMENT HISTORY", "PROFILE", "LOAN CALCULATOR", "CONTACT US", "APP LOCK":
                //Move to Respective Page
                if let menuVC = leftMenuVC as? MenuVC {
                    if let index = menuVC.getMenuIndex(menuID: redirectionPage) {
                        menuVC.tableCellTapAction(index: index)
                    }
                }
                
            case "MUTE NOTIFICATION":
                //Move to Mute Notification, if user is not on same screen
                self.showMuteNotification()
                
            case "SNOOZE EMI":
                //Move to Snooze Emi, if user is not on same screen
                if homeNavController.viewControllers.last?.isKind(of: SnoozeEMIVideoVC.self) == false
                {
                    if let snooze = StoredData.shared().loginDataModel?.snooze_my_emi, snooze.get() == "1" {
                        homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SnoozeEMIVideoVC", storyboardName: Storyboard.HOME), animated: true)
                    }
                }
                
            case "NOTIFICATION":
                //Move to Notification list, if user is not on same screen
                if homeNavController.viewControllers.last?.isKind(of: NotificationVC.self) == false {
                    homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "NotificationVC", storyboardName: Storyboard.HOME), animated: true)
                }
               
            case "ONGOING_EMI":
                //Move to FuturePaymentVC, if user is not on same screen
                if homeNavController.viewControllers.last?.isKind(of: FuturePaymentVC.self) == false {
                    let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                    
                    if let vc = st.instantiateViewController(withIdentifier: "FuturePaymentVC") as? FuturePaymentVC {
                        if let tab = tab {
                            vc.setData(preSelectedTab: tab)
                        }
                        homeNavController.pushViewController(vc, animated: true)
                    }
                }
                
            default:
                print("Do not navigate")
            }
        }
    }

    private func showMuteNotification() {
        if let showMuteNotification = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .flutter_switch, subKey: "muteNotification") as? Bool, showMuteNotification {
            if homeNavController.viewControllers.last?.isKind(of: FlutterViewController.self) == false {
                let flutterVC = FlutterViewController(project: nil, initialRoute: "/mute_notification_screen", nibName: nil, bundle: nil)
                flutterVC.modalPresentationStyle = .overCurrentContext
                CommonHandler.shared().currentNavController.present(flutterVC, animated: false, completion: nil)
                AppDelegate.instance.prepareMethodChannel(flutterVC: flutterVC)
            }
        }
        else {
            if homeNavController.viewControllers.last?.isKind(of: MuteNotificationVC.self) == false {
                homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "MuteNotificationVC", storyboardName: Storyboard.USERJ2), animated: true)
            }
        }
    }
    
    // MARK: - Manage Header Views
    
    func setStatusBarHeader(color: UIColor = Color.DARK_RED) {
        if self.statusBarView == nil {
            self.statusBarView = UIView(frame: CGRect(x: 0, y: 0, width: AppDelegate.instance.window!.frame.size.width, height: CommonUtils.shared().getTopPadding()))
            self.loginNavController.view.addSubview(self.statusBarView!)
        }
        self.statusBarView!.backgroundColor = color
    }
    
    func removeHeaderView() {
        if let header = self.journeyHeaderView {
            header.removeFromSuperview()
            self.journeyHeaderView = nil
        }
    }
    
    func createHeaderView() {
        if self.journeyHeaderView == nil {
            self.journeyHeaderView = JourneyHeaderView(frame: CGRect(x: 0, y: CommonUtils.shared().getTopPadding(), width: AppDelegate.instance.window!.frame.size.width, height: Constants.HEADER_HEIGHT))
            self.journeyHeaderView!.setProperties()
            self.loginNavController.view.addSubview(self.journeyHeaderView!)
        }
    }
    
    func removeMPINHeaderView() {
        if let header = self.mpinHeaderView {
            header.removeFromSuperview()
            self.mpinHeaderView = nil
        }
    }
    
    func createMPINHeaderView() {
        if self.mpinHeaderView == nil {
            self.mpinHeaderView = MPINHeaderView(frame: CGRect(x: 0, y: CommonUtils.shared().getTopPadding(), width: AppDelegate.instance.window!.frame.size.width, height: Constants.HEADER_HEIGHT))
            self.currentNavController.view.addSubview(self.mpinHeaderView!)
        }
    }
    
    func removeHeaderHomeView() {
        if let header = self.headerHomeView {
            header.removeFromSuperview()
            self.headerHomeView = nil
        }
    }
    
    func createHeaderHomeView() {
        if self.headerHomeView == nil {
            self.headerHomeView = HeaderHomeView(frame: CGRect(x: 0, y: CommonUtils.shared().getTopPadding(), width: AppDelegate.instance.window!.frame.size.width, height: Constants.HEADER_HEIGHT))
            self.headerHomeView!.setProperties()
            self.homeNavController.view.addSubview(self.headerHomeView!)
        }
    }
    
    func startAnimation(baseView: UIView, autoStop: Bool = true) {
        
        let animationView: AnimationView = .init(name: "celebration")
        
        animationView.frame = baseView.bounds
        
        // 3. Set animation content mode
        animationView.contentMode = .scaleAspectFit
        
        // 4. Set animation loop mode
        animationView.loopMode = .loop
        
        // 5. Adjust animation speed
        animationView.animationSpeed = 0.5
        animationView.isUserInteractionEnabled = false //This allows touches on baseView
        
        baseView.addSubview(animationView)
        
        // 6. Play animation
        animationView.play()
        
        if autoStop {
            DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                animationView.removeFromSuperview()
                // Put any code you want to be delayed here
            }
        }
    }
    
    // MARK: - Manage CardStatus Popup
    
    private func showCardStatusPopup(isActivate: Bool) {
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: AppDelegate.instance.window!.frame.size.width, height: AppDelegate.instance.window!.frame.size.height)
            self.currentNavController.view.addSubview(self.textPopupView)
        }
        
        if isActivate {
            self.textPopupView?.setProperties(title: "Activate Online Transactions", message: "<center>If you would like to use your Stashfin Card online click on the <b>'Activate'</b> button</center>", delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "ecom_header", nextButtonTitle: "Activate", enableDismissOnTouch: true, tag: TAG_CARD_STATUS_POPUP)
        }
        else {
            self.textPopupView?.setProperties(title: "Enable Online Transactions", message: "<center>As per RBI's guidelines, online transactions on your Stashfin Card have been disabled.</br></br>To enable online transactions click on the <b>'Enable'</b> button</center>", delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "ecom_header", nextButtonTitle: "Enable", enableDismissOnTouch: true, tag: TAG_CARD_STATUS_POPUP)
        }
        
        self.textPopupView.showPopup()
    }
    
    // MARK: - Manage TNC Popup
    
    private func showTNCPopup() {
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: AppDelegate.instance.window!.frame.size.width, height: AppDelegate.instance.window!.frame.size.height)
            self.currentNavController.view.addSubview(self.textPopupView)
        }
        self.textPopupView?.setProperties(title: "Terms & Conditions", message: "As part of our regular updates, we're making a few changes to our Terms of Service to reflect new features, streamline our policies and help you better control your experience on Stashfin. You can preview our updated End User License Agreement, Privacy Policy, Other Terms & Conditions and Credit Line General Terms and Conditions on Stashfin website.", delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "terms", nextButtonTitle: "I Accept", enableDismissOnTouch: false, tag: TAG_TNC_POPUP)
        
        self.textPopupView.showPopup()
    }
    
    // MARK: - Manage Need Help Videos
    
    //SA-931 -> SA-3715
    private func getHelpVideoFor(page: NeedHelpPage) -> String? {
//        if page == .verify_mobile {
//            return "https://youtu.be/q0jbhBN3stk"
//        }
//        else if page == .basic_referral {
//            return "https://youtu.be/Wq1FkG00_Ik"
//        }
//        else if page == .forgot_password {
//            return "https://youtu.be/uknqKsMCebM"
//        }
//        else if page == .refer_earn {
//            return "https://youtu.be/GhRRcepOK3A"
//        }
//        else
        if page == .okyc || page == .enach || page == .bank_account_details || page == .upload_document {
            if let links = StoredData.shared().loginDataModel?.videos_link, !links.isEmpty {
                if let data = links.first(where: { $0.page?.lowercased() == page.rawValue.lowercased() && $0.link?.isEmpty == false }) {
                    return data.link!
                }
            }
        }
        
        return nil
    }
    
    //SA-931 -> SA-3715
    func hasHelpVideoFor(page: NeedHelpPage) -> Bool {
        if let url = getHelpVideoFor(page: page), !url.isEmpty {
            return true
        }
        
        return false
    }
    
    func needHelpButtonAction(pageName: NeedHelpPage) {
        if pageName == .verify_mobile || pageName == .basic_referral || pageName == .forgot_password || pageName == .refer_earn {
            playVideo(url: getHelpVideoFor(page: pageName))
        }
        else {
            //set page name and delegate to update click count of video and completion status in DB and Server (in background)
            playVideo(url: getHelpVideoFor(page: pageName), pageName: pageName, delegate: self)
        }
    }
    
    func addDraggableHelpButtonWith(pageName: NeedHelpPage) {
        if hasHelpVideoFor(page: pageName), let topVC = currentNavController.topViewController {
            let view = DraggableHelpButton(frame: CGRect(x: topVC.view.frame.size.width - 80, y: topVC.view.frame.size.height - 120, width: 70, height: 70))
            topVC.view.addSubview(view)
            
            view.setProperties(pageName: pageName)
        }
    }
    
    // MARK: - Play Youtube Video in Popup
    
    func playVideo(url: String?, pageName: NeedHelpPage? = nil, delegate: CommonHandler? = nil) {
        if let url = url, !url.isEmpty {
            let videoView: VideoPopup = .fromNib()
            AppDelegate.instance.window?.addSubview(videoView)
            videoView.setProperties(width: AppDelegate.instance.window!.frame.size.width, height: AppDelegate.instance.window!.frame.size.height, videoURL: url, delegate: delegate, pageName: pageName)
            videoView.showPopup()
        }
    }
    
    func getIconName(labelName: String?) -> String {

        if let labelName = labelName?.lowercased() {
            if labelName == "crown" || labelName == "diamond" || labelName == "star" || labelName == "platinum" || labelName == "gold" || labelName == "silver" || labelName == "bronze" {
                return labelName
            }
            else if labelName == "bronze lite" {
                return "bronze_lite"
            }
        }
        
        return "bronze"
    }
}

extension CommonHandler: VideoPopupDelegate {
    func videoClosed(pageName: NeedHelpPage, completionStatus: Bool) {
        CoreDataOperations.shared().saveHelpVideoDetailInDB(pageName: pageName.rawValue, completeStatus: completionStatus)
    }
}

extension CommonHandler: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        if tag == TAG_TNC_POPUP {
            Webservices.shared().updateTNCFlag(acceptStatus: "1")
        }
        else if tag == TAG_CARD_STATUS_POPUP {
            Webservices.shared().updateCardUseStatus()
        }
    }
    
    func closeButtonAction(tag: Int) {
        if tag == TAG_TNC_POPUP {
            Webservices.shared().updateTNCFlag(acceptStatus: "0")
        }
    }
}


extension CommonHandler {

    func showFloatingButton(hide: Bool = false) {
        
        if let ymChat = StoredData.shared().loginDataModel?.ym_chat, let callback = StoredData.shared().loginDataModel?.click_to_call, !hide {
            if callback == 0, ymChat == 0 {
                AppDelegate.instance.floatingButtonControl?.buttonView.isHidden = true
                return
            }
            if callback == 0, ymChat == 2 {
                //** show icon only on load my card & bank page and payment page, on other screens icon should be hide
                
                switch CallBack_Current_Screen.shared.screenName {
                    
                case Callback_ScreenNames.LOC_SLIDER_PAGE.rawValue, Callback_ScreenNames.LOC_BILL_SLIDE_PAGE.rawValue, Callback_ScreenNames.LOC_IMPS_CONFIRM.rawValue, Callback_ScreenNames.LOC_CONFIRM_PAGE.rawValue, Callback_ScreenNames.LOC_DONE_PAGE.rawValue, Callback_ScreenNames.EMI_PAYMENT.rawValue, Callback_ScreenNames.PAYMENT_PAGE.rawValue:
                    
                    AppDelegate.instance.floatingButtonControl?.buttonView.isHidden = false
                    return
                    
                default:
                    AppDelegate.instance.floatingButtonControl?.buttonView.isHidden = true
                    return
                }
            }
            else {
                AppDelegate.instance.floatingButtonControl?.buttonView.isHidden = false
                return
            }
        }
        
        AppDelegate.instance.floatingButtonControl?.buttonView.isHidden = true
    }

    func configureChatBot() {
        guard let cId = StoredData.shared().getCustomerID() else { return }
        do {
            let config = YMConfig(botId: ServiceUrl.CHAT_BOT_KEY)
            
            if CallBack_Current_Screen.shared.screenName != "" {
                debugPrint("chat page_name: \(CallBack_Current_Screen.shared.screenName)")
                config.payload = ["page_name": CallBack_Current_Screen.shared.screenName, "c_id": cId]
            }
            else {
                config.payload = ["c_id": cId]
            }
            YMChat.shared.config = config
            YMChat.shared.delegate = self
            
            if let topVC = self.currentNavController.topViewController {
                try YMChat.shared.startChatbot(on: topVC, completion: {
                    self.showFloatingButton(hide: true)
                })
            }
        }
        catch {
            debugPrint("Error occured while loading chatbot \(error)")
        }
    }
    
    func chatCallBackAction() {
//        0                        0              hide icon       N/A
//        1                        0              show icon     Redirect on Callback flow
//        1                        1              show icon     Redirect on Ym chat
//        0                        1              show icon     Redirect on Ym chat
//        0                        2              show icon**     Redirect on Ym chat
//        ** (show icon only on load my card & bank page and payment page, on other screens icon should be hide)
//
//        1                        2             show icon      Redirect on Callback and Ym Chat both**
//        **(on click of load my card & bank page and payment page redirect on Ym Chat and for rest screens redirect on Request callback flow).

        if let ymChat = StoredData.shared().loginDataModel?.ym_chat, let callback = StoredData.shared().loginDataModel?.click_to_call {
            
            if callback == 0, ymChat == 0 {
                return
            }
            else if callback == 1, ymChat == 0 {
                self.openCallBackView()
                return
            }
            else if ymChat == 1 {
                self.configureChatBot()
                return
            }
            else if callback == 0, ymChat == 2 {
                //** show icon only on load my card & bank page and payment page, on other screens icon should be hide
                self.configureChatBot()
                return
            }
            else if callback == 1, ymChat == 2 {
                //Redirect on Callback and Ym Chat both**
                //** on click of load my card & bank page and payment page redirect on Ym Chat and for rest screens redirect on Request callback flow
                
                switch CallBack_Current_Screen.shared.screenName {
                case Callback_ScreenNames.LOC_SLIDER_PAGE.rawValue, Callback_ScreenNames.LOC_BILL_SLIDE_PAGE.rawValue, Callback_ScreenNames.LOC_IMPS_CONFIRM.rawValue, Callback_ScreenNames.LOC_CONFIRM_PAGE.rawValue, Callback_ScreenNames.LOC_DONE_PAGE.rawValue, Callback_ScreenNames.EMI_PAYMENT.rawValue, Callback_ScreenNames.PAYMENT_PAGE.rawValue:
                    self.configureChatBot()
                    return
                default:
                    self.openCallBackView()
                    return
                }
            }
        }
    }

    func openCallBackView() {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "RequestCallbackViewController", storyboardName: Storyboard.REQUEST_CALLBACK)
        vc.modalPresentationStyle = .overCurrentContext
        var baseVC: UIViewController?
        
        if let topVC = self.currentNavController.topViewController {
            baseVC = UIApplication.topViewController(controller: topVC)
        }
        else if let topVC = self.loginNavController.topViewController {
            baseVC = UIApplication.topViewController(controller: topVC)
        }
        else if let topVC = self.homeNavController.topViewController {
            baseVC = UIApplication.topViewController(controller: topVC)
        }
        
        baseVC?.present(vc, animated: true, completion: nil)
    }

    func showIntroView() {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "IntroPageViewController", storyboardName: Storyboard.MAIN)
        vc.modalPresentationStyle = .fullScreen
        self.loginNavController.present(vc, animated: true, completion: nil)
    }
}

extension CommonHandler: YMChatDelegate {
    func onBotClose() {
        showFloatingButton()
    }
}

extension UIApplication {
   class func topViewController(controller: UIViewController? = CommonHandler.shared().currentNavController.topViewController) -> UIViewController? {
       if let navigationController = controller as? UINavigationController {
           return topViewController(controller: navigationController.visibleViewController)
       }
       if let tabController = controller as? UITabBarController {
           if let selected = tabController.selectedViewController {
               return topViewController(controller: selected)
           }
       }
       if let presented = controller?.presentedViewController {
           return topViewController(controller: presented)
       }
       return controller
   }
}
