//
//  WebPageVC.swift
//  Stashfin
//
//  Created by Mac on 30/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import WebKit

enum URLType {
    case ENACH //external url
    case ENACH_PROFILE_UPDATE_BANK //external url
    case OKYC //external url
    case ESIGN
    case SNOOZE //external url
    case BILL_EMI //external url
    case PCR_PAYMENT //external url
    case CB_FEE_PAYMENT //external url
    case ELV8_EMI //external url
    case SELF_FUND //external url
    case CARD_REPLACE
    case OFFER
    case ACTIVATE_NEW_CARD
    case WEB_LINK //SA-542 since courier link page is designed by courier company so in order to fix UI issue, SA-2379
    case WAIVER_CAMPAIGN
    case VERIFY_ADDRESS
    case CHANGE_ADDRESS
    case ENHANCE_LOC
    case ARMY_APP
    case CVP
    case T_AND_C
    case KNOW_MORE
    case OKYC_FROM_HOME //external url
    case INTRO_KNOWMORE
    case VERIFY_ADDRESS_HOME
}

class WebPageVC: UIViewController {
    
    private var url: URL!
    private var urlType: URLType?
    private var webView: WKWebView!
    private var popupWebView: WKWebView?
    private var newEMIDate: String!
    private var addressID: String?
    private var selfFundAmount: String?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        // init and load request in webview.
        self.view.backgroundColor = .white

        let preferences = WKPreferences()
        preferences.javaScriptEnabled = true
        preferences.javaScriptCanOpenWindowsAutomatically = true
        
        let configuration = WKWebViewConfiguration()
        configuration.preferences = preferences
        
        cleanCookies()
        
        self.webView = WKWebView(frame: self.view.bounds, configuration: configuration)
        self.webView.navigationDelegate = self
        self.webView.uiDelegate = self
        self.webView.backgroundColor = .white
        self.view.addSubview(self.webView)
        
        if let url = self.url {
            var request = URLRequest(url: url)
            
            if urlType == .SNOOZE || urlType == .BILL_EMI || urlType == .SELF_FUND || urlType == .ELV8_EMI || urlType == .CB_FEE_PAYMENT || self.urlType == .PCR_PAYMENT {
                request.setValue(ServiceUrl.API_VERSION, forHTTPHeaderField: "device_version")
            }
            
            self.webView.load(request)
            Webservices.shared().showLoader(showLoader: true)
        }
        else {
            CommonAlert.shared().showAlert(message: ToastMessages.ERROR_MESSAGE)
        }
        
        if urlType == .CVP {
            addBottomAtButton()
        }
        else if urlType == .INTRO_KNOWMORE {
            addClosebutton()
        }
        else if  urlType == .T_AND_C  || urlType == .KNOW_MORE {
            CommonHandler.shared().createHeaderView()
        }
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if self.urlType == .BILL_EMI || self.urlType == .SELF_FUND || self.urlType == .ELV8_EMI || self.urlType == .CB_FEE_PAYMENT || self.urlType == .PCR_PAYMENT {
            CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PAYMENT_PAGE.rawValue
        }
        
        if self.urlType == .VERIFY_ADDRESS_HOME || self.urlType == .OFFER || self.urlType == .ACTIVATE_NEW_CARD || self.urlType == .WEB_LINK || self.urlType == .WAIVER_CAMPAIGN || self.urlType == .VERIFY_ADDRESS || self.urlType == .ENHANCE_LOC || self.urlType == .CHANGE_ADDRESS || self.urlType == .OKYC_FROM_HOME  ||  self.urlType == .T_AND_C || self.urlType == .KNOW_MORE || self.urlType == .ENACH_PROFILE_UPDATE_BANK
        {
            if let header = CommonHandler.shared().headerHomeView
            {
                if let headerJourney = CommonHandler.shared().journeyHeaderView {
                    headerJourney.isHidden = true
                }
                
                if self.urlType == .ACTIVATE_NEW_CARD || self.urlType == .WEB_LINK || self.urlType == .WAIVER_CAMPAIGN || self.urlType == .VERIFY_ADDRESS || self.urlType == .ENHANCE_LOC || self.urlType == .VERIFY_ADDRESS_HOME || self.urlType == .OKYC_FROM_HOME || self.urlType == .KNOW_MORE || self.urlType == .ENACH_PROFILE_UPDATE_BANK
                {
                    header.setTitleWith(showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, showReferIcon: false, isTransparentHeader: true)
                    
                    if self.urlType == .WEB_LINK || self.urlType == .WAIVER_CAMPAIGN {
                        setWebViewFrame(height: header.frame.size.height)
                    }
                }
                else if self.urlType == .CHANGE_ADDRESS {
                    header.setTitleWith(line1: "Verify Address", showBack: true, showMenu: false, showRightMenu: false)
                }
                else if self.urlType == .OFFER {
                    header.setTitleWith(line1: "Offer", showBack: true, showMenu: false, showRightMenu: false)
                }
            }
            else if let header = CommonHandler.shared().journeyHeaderView
            {
                if self.urlType == .WEB_LINK || self.urlType == .VERIFY_ADDRESS || self.urlType == .ENHANCE_LOC  ||  self.urlType == .T_AND_C   || self.urlType == .KNOW_MORE {
                    header.setTitleWith(showBack: true, isTransparentHeader: true)
                    
                    if self.urlType == .WEB_LINK {
                        setWebViewFrame(height: header.frame.size.height)
                    }
                }
                else if  self.urlType == .ARMY_APP || self.urlType == .CVP {
                    header.setTitleWith()
                }
            }
        }
        
        CommonHandler.shared().showFloatingButton(hide: true)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if self.urlType == .OFFER || self.urlType == .ACTIVATE_NEW_CARD || self.urlType == .WEB_LINK || self.urlType == .WAIVER_CAMPAIGN || self.urlType == .VERIFY_ADDRESS || self.urlType == .ENHANCE_LOC || self.urlType == .ENACH_PROFILE_UPDATE_BANK {
            if let header = CommonHandler.shared().headerHomeView {
                header.isHidden = true
            }
            else if let header = CommonHandler.shared().journeyHeaderView {
                header.isHidden = true
            }
        }
        
        CommonHandler.shared().showFloatingButton()
    }
    
    private func setWebViewFrame(height: CGFloat) {
        let yCord = height + CommonUtils.shared().getTopPadding()
        
        self.webView.frame = CGRect(x: 0, y: yCord, width: AppDelegate.instance.window!.frame.size.width, height:  AppDelegate.instance.window!.frame.size.height - yCord)
    }
    
    private func addClosebutton() {
        let closeBtn:UIButton = UIButton(frame: CGRect(x: self.view.frame.width - 40, y: 20, width: 35, height: 35))
        closeBtn.setTitleColor(.black, for: .normal)
        closeBtn.setImage(UIImage(named: "cross_new"), for: .normal)
        closeBtn.imageView?.contentMode = .scaleAspectFill
        closeBtn.addTarget(self, action:#selector(self.closeButtonClicked), for: .touchUpInside)
        self.view.addSubview(closeBtn)
    }
    
    @objc func closeButtonClicked(sender : UIButton){
        NotificationCenter.default.post(name: NSNotification.Name("StartTimer"), object: nil, userInfo: nil)
        self.dismiss(animated: true, completion: nil)
    }
    
    
    private func addBottomAtButton() {
        let button:UIButton = UIButton(frame: CGRect(x: 100, y: 400, width: 100, height: 40))
        let button1 = UIButton(frame: CGRect(x: 100, y: button.frame.origin.y + 20  , width: 230, height: 40))
        button.backgroundColor = Color.DARK_RED
        button.titleLabel?.textColor = UIColor.white
        button.setTitle("Apply Now", for: .normal)
        button.addTarget(self, action:#selector(self.buttonClicked), for: .touchUpInside)
        self.view.addSubview(button)
        button.setRoundButtonProperties()
        button1.backgroundColor = UIColor.clear
        button1.titleLabel?.textColor = UIColor.white
        button1.setTitle("Know More", for: .normal)
        button1.setUnderline()
        button1.addTarget(self, action:#selector(self.knowMoreButtonClick), for: .touchUpInside)
        self.view.addSubview(button1)
        let centreConstraintButton = button1.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        let horizontalConstraintButton = button1.bottomAnchor.constraint(equalTo: view.bottomAnchor , constant: -20)
        let heightConstraintButton = button1.heightAnchor.constraint(equalToConstant: 40)
        let widthConstrainsButton = button1.widthAnchor.constraint(equalToConstant: 230)
        button.translatesAutoresizingMaskIntoConstraints = false
        view.addConstraints([centreConstraintButton,horizontalConstraintButton,heightConstraintButton,widthConstrainsButton])
        let centreConstraint = button.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        let horizontalConstraint = button.bottomAnchor.constraint(equalTo: button1.bottomAnchor , constant: -45)
        let heightConstraint = button.heightAnchor.constraint(equalToConstant: 40)
        let widthConstrains = button.widthAnchor.constraint(equalToConstant: 230)
        view.addConstraints([horizontalConstraint,heightConstraint,widthConstrains,centreConstraint])
        button1.translatesAutoresizingMaskIntoConstraints = false
        CommonUtils.shared().saveData(value: true , key: "isCVP")
    }
    
    func cleanCookies() {
        guard #available(iOS 9.0, *) else {return}
        
        HTTPCookieStorage.shared.removeCookies(since: Date.distantPast)
        
        WKWebsiteDataStore.default().fetchDataRecords(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes()) { records in
            records.forEach { record in
                WKWebsiteDataStore.default().removeData(ofTypes: record.dataTypes, for: [record], completionHandler: {})
            }
        }
    }
    
    @objc func buttonClicked(sender : UIButton){
        
        CommonHandler.shared().currentNavController.dismiss(animated: true, completion: nil)
    }
    
    @objc func knowMoreButtonClick(sender : UIButton){
        let link =  ServiceUrl.MAIN_WEB_URL+"page1"
        let vc = WebPageVC()
        vc.setData(url: link, urlType: .KNOW_MORE)
        CommonHandler.shared().currentNavController.dismiss(animated: true, completion: {
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        })
    }
    
    
    func setData(url: String, urlType: URLType, date: String = "", addressID: String? = nil, selfFundAmount: String? = nil) {
        if let url = URL(string: url){
            self.url = url
        }else{
            CommonAlert.shared().showAlert(message: ToastMessages.ERROR_MESSAGE)
        }
        self.urlType = urlType
        self.newEMIDate = date
        self.addressID = addressID
        self.selfFundAmount = selfFundAmount
    }
    
    private func fetchSnoozePaymentStatus() {
        
        let param: [String: String] = ["mode" : "snooze_payment_status"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    self.showPaymentSuccessScreen()
                }
                else {
                    self.showPaymentFailedScreen()
                }
            }
            
        }, failure: { (error, responseObj) in
            
            self.showPaymentFailedScreen()
            
        }, noNetwork: { (noNetwork) in
            
            self.showPaymentFailedScreen()
        })
    }
    
    private func showPaymentSuccessScreen() {
        if self.urlType == .SNOOZE {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "PaymentSuccessVC") as? PaymentSuccessVC {
                vc.setData(date: self.newEMIDate)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
        else {
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                var options = TYOptions()
                
                options.onButtonAction = {
                    if self.urlType == .ELV8_EMI {
                        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                            menuVC.moveToHomeVC()
                        }
                    }
                    else {
                        Webservices.shared().getCardDetailsFromServer(showLoader: true) { isSuccess in
                            if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                                menuVC.moveToHomeVC(refreshLOC: true) //refresh loc is not required for self funding rejected customer as its DashboardSFVC is different
                            }
                        }
                    }
                }
                
                options.title = "Payment Successful"
                if self.urlType == .SELF_FUND {
                    let attributedText = NSMutableAttributedString(string: "Congratulations! Your payment of \(self.selfFundAmount?.formatCurrency ?? "") has been processed and will be added to your card balance soon.\n\nShould you wish to add more funds to your card from your Bank Account, please try again in 5 minutes.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])

                    options.subtitle = attributedText
                }
                else {
                    let attributedText = NSMutableAttributedString(string: "We have received your payment", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])

                    options.subtitle = attributedText
                }
                options.buttonTitle = "Go to Dashboard"
                options.logoImage = "thankyou_round"
                vc.setData(config: options)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
    }
    
    private func showPaymentFailedScreen() {
        if self.urlType == .SNOOZE {
            CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PaymentFailVC", storyboardName: Storyboard.HOME), animated: true)
        }
        else {
            let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "ThankYouVC") as? ThankYouVC {
                var options = TYOptions()
                
                options.onButtonAction = {
                    if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                        menuVC.moveToHomeVC()
                    }
                }
                
                let attributedText = NSMutableAttributedString(string: "Your payment is being processed, it will get updated on the App within 24-48 hrs.", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])

                options.title = "Payment Under Process"
                options.subtitle = attributedText
                options.buttonTitle = "Go to Dashboard"
                options.logoImage = "payment_processing"
                vc.setData(config: options)
                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
            }
        }
    }
    
    private func handlePCRNavigation() {
        
        Webservices.shared().fetchLoginData { isSuccess in
            if isSuccess {
                CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
                
                //Refresh Dashboard Card - PCR Banner
                if let vc = CommonUtils.shared().getSpecificVC(targetClass: DashboardVC.self, navController: CommonHandler.shared().currentNavController) as? DashboardVC
                {
                    vc.setupCardCarouselData()
                }
                
                //Refresh PCR Menu
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                    menuVC.reLoadSideMenu()
                }
                
                // Delay execution of block
                // Remove PCRIntroVC and PCRSubscriptionPage and WebPageVC from navigation stack after delay so that when user click back button, user lands on First screen
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    DispatchQueue.main.async {
                        var vcs = CommonHandler.shared().currentNavController.viewControllers
                        for controller in vcs.reversed() {
                            if controller.isKind(of: WebPageVC.self) || controller.isKind(of: PCRIntroVC.self) || controller.isKind(of: PCRSubscriptionPage.self) {
                                vcs.remove(at: vcs.firstIndex(of: controller)!)
                            }
                        }
                        CommonHandler.shared().currentNavController.viewControllers = vcs
                    }
                }
            }
        }
    }
    
    private func handleCBNavigation() {
        //Delay execution as DB operation is taking few seconds to get the updated landing page
        Webservices.shared().showLoader(showLoader: true)
        
        // Delay execution of my block for 5 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            DispatchQueue.main.async {
                Webservices.shared().hideLoader(hideLoader: true)
                self.goToNextPage()
            }
        }
    }
    
    private func goToNextPage() {
        
        switch self.urlType {
        case .ENACH_PROFILE_UPDATE_BANK:
            //In case user coming from Profile - on eNach simulation cancel/Reject, bank_update_status is empty/null - handle to go back to Profile
            //In case user coming from Journey - the normal journey flow will follow
            
            Webservices.shared().getProfileData { responseObj in
                if let dictionary = responseObj?["customerBankAccountDetail"] as? [String: Any], let bankUpdateStatus = dictionary["bank_update_status"] as? String, !bankUpdateStatus.isEmpty, let page = dictionary["landing_page_bank"] as? String, page == LandingPage.THANK_YOU
                {
                    CommonHandler.shared().navigateToScreen(id: page, fromJourney: false, updateBankAccount: true, bankUpdateStatus: bankUpdateStatus)
                }
                else {
                    if let vc = CommonUtils.shared().getSpecificVC(targetClass: ProfileVC.self, navController: CommonHandler.shared().currentNavController) as? ProfileVC {
                        CommonHandler.shared().currentNavController.popToViewController(vc, animated: true)
                    }
                }
            }
            
        case .ENACH, .ENHANCE_LOC:
            Webservices.shared().callEnhanceLimitService()
            
        case .OKYC, .ESIGN, .VERIFY_ADDRESS, .ARMY_APP, .CB_FEE_PAYMENT :
            Webservices.shared().fetchLoginData { isSuccess in
                if isSuccess {
                    if let loginData = StoredData.shared().loginDataModel, let page = loginData.landing_page, page == LandingPage.ENACH, let vc = CommonUtils.shared().getSpecificVC(targetClass: GenerateeNACHVC.self, navController: CommonHandler.shared().loginNavController) as? GenerateeNACHVC {
                        
                        vc.showSkipButton(skip: loginData.enach_skip)
                        CommonHandler.shared().currentNavController.popViewController(animated: true)
                    }
                    else {
                        CommonHandler.shared().navigationHandleBasedOnLoginData()
                    }
                }
            }
            
        case .SNOOZE, .BILL_EMI, .SELF_FUND, .ELV8_EMI :
            self.fetchSnoozePaymentStatus()
                        
        case .OFFER, .CHANGE_ADDRESS, .VERIFY_ADDRESS_HOME, .WAIVER_CAMPAIGN :
            if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                menuVC.moveToHomeVC(refreshLOC: true)
            }
            
        case .OKYC_FROM_HOME :
            if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                StoredData.shared().isOkycHome = true
                menuVC.moveToHomeVC(refreshLOC: true)
            }
            
        case .CARD_REPLACE:
            
            Webservices.shared().showLoader(showLoader: true)
            
            // Delay execution of my block for 5 seconds.
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                DispatchQueue.main.async {
                    Webservices.shared().hideLoader(hideLoader: true)
                    
                    let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                    
                    if let vc = st.instantiateViewController(withIdentifier: "PaymentStatusVC") as? PaymentStatusVC {
                        vc.setData(addressID: self.addressID)
                        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                    }
                }
            }
            
        case .ACTIVATE_NEW_CARD:
            Webservices.shared().getCardDetailsFromServer(showLoader: true) { isSuccess in
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                    menuVC.moveToHomeVC(refreshLOC: true)
                }
            }
            
        default:
            debugPrint("default case")
        }
    }
}

extension WebPageVC: WKUIDelegate {
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        
        popupWebView = WKWebView(frame: self.webView.frame, configuration: configuration)
        popupWebView!.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        popupWebView!.navigationDelegate = self
        popupWebView!.uiDelegate = self
        popupWebView!.backgroundColor = .white
        view.addSubview(popupWebView!)
        return popupWebView!
    }
    
    func webViewDidClose(_ webView: WKWebView) {
        if webView == popupWebView {
            popupWebView?.removeFromSuperview()
            popupWebView = nil
        }
    }
}

extension WebPageVC: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        Webservices.shared().hideLoader(hideLoader: true)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Webservices.shared().hideLoader(hideLoader: true)
                
        //In OKYC, digilocker, payment gateway (and may be other external url) include "login" keyword in the url while "login" keyword should be checked for internal urls only
        if let url = webView.url?.absoluteString {
//            print("\n\n====>>>>>\(url)")

            if url.lowercased().contains("returntoapp") || (url.lowercased().contains("login") && !(urlType == .OKYC || urlType == .OKYC_FROM_HOME || urlType == .ENACH || urlType == .ENACH_PROFILE_UPDATE_BANK || urlType == .SNOOZE || urlType == .BILL_EMI || urlType == .SELF_FUND || urlType == .ELV8_EMI || urlType == .CB_FEE_PAYMENT || urlType == .PCR_PAYMENT)) {
                if urlType == .SNOOZE || urlType == .BILL_EMI || urlType == .SELF_FUND || urlType == .ELV8_EMI || urlType == .CB_FEE_PAYMENT || urlType == .PCR_PAYMENT
                {
                    //success=1 for success
                    if url.lowercased().contains("success=1") {
                        if urlType == .CB_FEE_PAYMENT {
                            self.handleCBNavigation()
                            return
                        }
                        else if urlType == .PCR_PAYMENT {
                            self.handlePCRNavigation()
                            return
                        }
                    }
                    else if url.lowercased().contains("success=0") {
                        //success=0 - on closing via cross button on payment page
                        CommonHandler.shared().currentNavController.popViewController(animated: true)
                        return
                    }
                }

                self.goToNextPage()
            }
        }
    }
    
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        
        completionHandler()
    }
    
    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        
        CommonAlert.shared().showAlert(message: message, cancelTitle: "Cancel",  okAction: { action in
            completionHandler(true)
            
        }, cancelAction: { action in
            completionHandler(false)
        })
    }
    
    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        
        let alertController = UIAlertController(title: nil, message: prompt, preferredStyle: .actionSheet)
        
        alertController.addTextField { (textField) in
            textField.text = defaultText
        }
        
        alertController.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action) in
            if let text = alertController.textFields?.first?.text {
                completionHandler(text)
            } else {
                completionHandler(defaultText)
            }
        }))
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .default, handler: { (action) in
            completionHandler(nil)
        }))
        
        present(alertController, animated: true, completion: nil)
    }
}
