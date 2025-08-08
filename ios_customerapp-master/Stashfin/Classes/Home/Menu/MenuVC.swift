//
//  MenuVC.swift
//  Stashfin
//
//  Created by Mac on 21/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class MenuTableCell: UITableViewCell {
    @IBOutlet weak var menuImageLogo: UIImageView!
    @IBOutlet weak var menuLabelText: UILabel!
    @IBOutlet weak var menuImageLogoWidth: NSLayoutConstraint!
}

class MenuVC: UIViewController {
    
    @IBOutlet weak private var tableView: UITableView!
    
    private var menuArray: [MenuModel] = []
    private var selectedIndex = 0
    
    let MENU_HOME               = "Home"
//    let MENU_SF_HOME            = "SF_HOME"
    let MENU_ELV8_HOME          = "MENU_ELV8_HOME"
    let MENU_CB_PAY_NOW_HOME    = "MENU_CB_PAY_NOW_HOME"
    let MENU_CB_SCORE_HOME      = "MENU_CB_SCORE_HOME"

    //for Free credit report
    let FCR_RECOMMENDATION      = "Recommendation"
    let FCR_Analysis            = "Analysis"
    let FCR_Home                = "FCRHome"
//    let MENU_SU_HOME            = "SU_HOME" //SA-1825 Not Used
    let MENU_PAY_BILL_EMI       = "Pay Now"
    let MENU_PAYMENT_HISTORY    = "Payment History"
    let MENU_CARDS              = "Stashfin Cards" //SA-1825 Not Used
//    let MENU_ACTIVATE_CARD      = "Activate Card" //Activate Card and Stashfin Cards both are same handlled on single screen //SA-1825 Not Used
    let MENU_TRANSFER_FUNDS     = "Transfer Funds"
    let MENU_TRACK_CARD         = "Track Your Card" //SA-1825 Not Used
    let MENU_STASH_EARN         = "Stashearn"
    let MENU_PAYBACK            = "Payback"
    let MENU_REFER_EARN         = "Refer & Earn"
    let MENU_MY_REWARDS         = "My Rewards"
    let MENU_MY_VOUCHERS        = "My Vouchers"
    let MENU_PROFILE            = "Profile"
    let MENU_OFFER              = "Offer"
    let MENU_CALCULATOR         = "Loan Calculator"
    let MENU_FAQ                = "FAQs"
//    let MENU_MANAGE_CARD        = "Manage Card" //SA-1825 Not Used
    let MENU_CONTACT_US         = "Contact Us"
    let MENU_APP_LOCK           = "App Lock"
    let MENU_JOIN_US_ON_TELEGRAM = "Join us on Telegram"
//    let MENU_ALL_TRANSACTION    = "View all Transactions" //SA-1825 Not Used
    let MENU_TRANSFER_TO_BANK   = "Transfer to Bank"
    let MENU_LOGOUT             = "Logout"
    let MENU_REGISTER_FOR_CALL_BACK = "Request Callback"
    let MENU_PCR_DOWNLOAD_REPORT    = "Download Credit Report"
    let MENU_PCR_CHECK_REPORT   = "Check Your Credit Report"

    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.tableFooterView = UIView()

        // Do any additional setup after loading the view.
//        if let landingPage = StoredData.shared().loginDataModel?.landing_page, landingPage.lowercased() == LandingPage.FCRDashBoard {
//            showSideMenuForFCR()
//        }
//        else {
            reLoadSideMenu()
            
            //For self fund user - show Self Funding Dashboard
            //For Elv8 user - show Elv8 Dashboard
            //For Credit Builder - show Credit Builder Dashboard
            if StoredData.shared().locDataModel != nil || StoredData.shared().isSelfFundingUser() || StoredData.shared().isElv8User() || StoredData.shared().isCreditBuilderUser() {
                self.selectMenuActionWith(index: 0)
            }
            else {
                //No Line of Credit found. Please contact us for Line of Credit Error code (LOC_001)
                //Show Profile
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_PROFILE) {
                    menuVC.tableCellTapAction(index: index)
                }
            }
//        }
    }
    
    func reLoadSideMenu() {
        menuArray.removeAll()
        
//        if StoredData.shared().isSelfFundingUser() {
//            showSelfFundingUserMenu()
//        }
//        else
        if StoredData.shared().isElv8User() {
            showElv8UserMenu()
        }
        else if StoredData.shared().isCreditBuilderUser() {
            showCreditBuilderUserMenu()
        }
        else {
            showNormalUserMenu()
        }
        
        //SA-1825 Hide all card options
//        showCardOptions()
        
        handleStashearnMenu()
        
        menuArray.append(MenuModel(title: MENU_PROFILE, menuID: MENU_PROFILE, imageName: "menu_profile"))
        
//        menuArray.append(MenuModel(title: MENU_OFFER, menuID: MENU_OFFER, imageName: "menu_offer"))
//
//        if StoredData.shared().loginDataModel?.paybackStatus == true {
//            menuArray.append(MenuModel(title: MENU_PAYBACK, menuID: MENU_PAYBACK, imageName: "menu_payback"))
//        }
//
//        if StoredData.shared().hasStashFinCard() {
//            menuArray.append(MenuModel(title: MENU_ALL_TRANSACTION, menuID: MENU_ALL_TRANSACTION, imageName: "menu_view_transaction"))
//        }
        
#if STASHFIN
        //SA-856 Show this option here when rewards module is not available to user
        if StoredData.shared().loginDataModel?.refer_eligible == false {
            menuArray.append(MenuModel(title: MENU_MY_VOUCHERS, menuID: MENU_MY_VOUCHERS, imageName: "menu_my_voucher"))
        }
        
        //SA-2466
//        if StoredData.shared().loginDataModel?.telegram_registered == false {
//            menuArray.append(MenuModel(title: MENU_JOIN_US_ON_TELEGRAM, menuID: MENU_JOIN_US_ON_TELEGRAM, imageName: "menu_telegram"))
//        }
#endif
        
//        if StoredData.shared().loginDataModel?.refer_eligible == true {
//            menuArray.append(MenuModel(title: MENU_REFER_EARN, menuID: MENU_REFER_EARN, imageName: "menu_refer_and_earn"))
//        }
//
//        if StoredData.shared().loginDataModel?.cb_intro?.get() == "1" {
//            menuArray.append(MenuModel(title: MENU_MY_REWARDS, menuID: MENU_MY_REWARDS, imageName: "menu_my_rewards"))
//        }
//
//        if StoredData.shared().loginDataModel?.card_bank_transfer ?? false {
//            menuArray.append(MenuModel(title: MENU_TRANSFER_TO_BANK, menuID: MENU_TRANSFER_TO_BANK, imageName: "menu_bankIcon"))
//        }
//        menuArray.append(MenuModel(title: MENU_CALCULATOR, menuID: MENU_CALCULATOR, imageName: "menu_calc"))
//        menuArray.append(MenuModel(title: MENU_FAQ, menuID: MENU_FAQ, imageName: "menu_faq"))
        menuArray.append(MenuModel(title: MENU_CONTACT_US, menuID: MENU_CONTACT_US, imageName: "menu_customer_care"))
        
#if SENTINEL
        menuArray.append(MenuModel(title: MENU_REGISTER_FOR_CALL_BACK, menuID: MENU_REGISTER_FOR_CALL_BACK, imageName: "menu_request_callback"))
#endif
        
        menuArray.append(MenuModel(title: MENU_APP_LOCK, menuID: MENU_APP_LOCK, imageName: "menu_lock_icon"))
        menuArray.append(MenuModel(title: MENU_LOGOUT, menuID: MENU_LOGOUT, imageName: "menu_logout"))
        
        tableView.reloadData()
    }
    
    private func handleStashearnMenu() {
#if STASHFIN
        if StoredData.shared().loginDataModel?.pp_url?.isValidURL ?? false {
            menuArray.append(MenuModel(title: MENU_STASH_EARN, menuID: MENU_STASH_EARN, imageName: "menu_stashearn"))
        }
#endif
    }
    
    private func showSideMenuForFCR(){
        menuArray.append(MenuModel(title: "Home", menuID: FCR_Home, imageName: "menu_home"))
        menuArray.append(MenuModel(title: FCR_RECOMMENDATION, menuID: FCR_RECOMMENDATION, imageName: "recommendation"))
        menuArray.append(MenuModel(title: FCR_Analysis, menuID: FCR_Analysis, imageName: "analysis"))
        
        handleStashearnMenu()
        
        menuArray.append(MenuModel(title: MENU_PROFILE, menuID: MENU_PROFILE, imageName: "menu_profile"))
//        menuArray.append(MenuModel(title: MENU_REFER_EARN, menuID: MENU_REFER_EARN, imageName: "menu_refer_and_earn"))
        menuArray.append(MenuModel(title: MENU_CALCULATOR, menuID: MENU_CALCULATOR, imageName: "menu_calc"))
        menuArray.append(MenuModel(title: MENU_FAQ, menuID: MENU_FAQ, imageName: "menu_faq"))
        menuArray.append(MenuModel(title: MENU_CONTACT_US, menuID: MENU_CONTACT_US, imageName: "menu_customer_care"))
        menuArray.append(MenuModel(title: MENU_APP_LOCK, menuID: MENU_APP_LOCK, imageName: "menu_lock_icon"))
        menuArray.append(MenuModel(title: MENU_LOGOUT, menuID: MENU_LOGOUT, imageName: "menu_logout"))

        self.selectMenuActionWith(index: 0)
    }
    
    private func showNormalUserMenu() {
        //SA-3131:: let loanStatus = StoredData.shared().getAppStatus(), (loanStatus == ApplicationStatus.DISBURSED || loanStatus == ApplicationStatus.CLOSED || loanStatus == ApplicationStatus.CANCELLED)
        if let _ = StoredData.shared().locDataModel, let landingPage = StoredData.shared().loginDataModel?.landing_page {
            if (landingPage.lowercased() == LandingPage.DASHBOARD) || (landingPage.lowercased() == LandingPage.PROFILE) {
                menuArray.append(MenuModel(title: MENU_HOME, menuID: MENU_HOME, imageName: "menu_home"))
                menuArray.append(MenuModel(title: MENU_PAYMENT_HISTORY, menuID: MENU_PAYMENT_HISTORY, imageName: "menu_payment_history"))
            }
        }
    }
    
    private func showCreditBuilderUserMenu() {
        if StoredData.shared().loginDataModel?.landing_page == LandingPage.CB_PAY_NOW {
            menuArray.append(MenuModel(title: "Home", menuID: MENU_CB_PAY_NOW_HOME, imageName: "menu_home"))
            
            menuArray.append(MenuModel(title: MENU_PAY_BILL_EMI, menuID: MENU_PAY_BILL_EMI, imageName: "menu_card"))
            menuArray.append(MenuModel(title: MENU_PAYMENT_HISTORY, menuID: MENU_PAYMENT_HISTORY, imageName: "menu_payment_history"))
        }
        else {
            menuArray.append(MenuModel(title: "Home", menuID: MENU_CB_SCORE_HOME, imageName: "menu_home"))
        }
    }
    
    private func showElv8UserMenu() {
        menuArray.append(MenuModel(title: "Home", menuID: MENU_ELV8_HOME, imageName: "menu_home"))
        
        //SA-4132 show Pay Now and Payment History always 
        menuArray.append(MenuModel(title: MENU_PAY_BILL_EMI, menuID: MENU_PAY_BILL_EMI, imageName: "menu_card"))
        menuArray.append(MenuModel(title: MENU_PAYMENT_HISTORY, menuID: MENU_PAYMENT_HISTORY, imageName: "menu_payment_history"))
        
        if CommonHandler.shared().checkPCREnabled() {
            if StoredData.shared().loginDataModel?.pcr_active_subscriber == true {
                menuArray.append(MenuModel(title: MENU_PCR_DOWNLOAD_REPORT, menuID: MENU_PCR_DOWNLOAD_REPORT, imageName: "menu_payment_history"))
            }
            else {
                menuArray.append(MenuModel(title: MENU_PCR_CHECK_REPORT, menuID: MENU_PCR_CHECK_REPORT, imageName: "menu_payment_history"))
            }
        }
    }

//    private func showSelfFundingUserMenu() {
//        menuArray.append(MenuModel(title: "Home", menuID: MENU_SF_HOME, imageName: "menu_home"))
//    }
    
    func handleTransferFundsMenu() {
        
        if !StoredData.shared().isSupplementaryCardUser() {
            let menu = MenuModel(title: MENU_TRANSFER_FUNDS, menuID: MENU_TRANSFER_FUNDS, imageName: "menu_fund_transfer")
            
            if menuArray.contains(where: { $0.menuID == menu.menuID }) == false
            {
                if let loginData = StoredData.shared().loginDataModel, loginData.sup_enable == true, StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical), StoredData.shared().isCardUnlocked(vendorType: .OLD, cardType: .Physical), StoredData.shared().locDataModel?.can_reload_card == true
                {
                    if let index = getMenuIndex(menuID: MENU_PROFILE) {
                        menuArray.insert(menu, at: index)
                        tableView.reloadData()
                    }
                }
            }
        }
    }
    
    /*
    private func showCardOptions() {
        
        if StoredData.shared().loginDataModel?.is_card_enabled == true {
            
            if StoredData.shared().cardDataModel?.new_vendor?.cards?.isEmpty == false {
                menuArray.append(MenuModel(title: MENU_ACTIVATE_CARD, menuID: MENU_CARDS, imageName: "menu_card_block"))
                
                handleTrackCardMenu()
            }
            else if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) || StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual)
            {
                menuArray.append(MenuModel(title: MENU_MANAGE_CARD, menuID: MENU_MANAGE_CARD, imageName: "menu_manage_card"))
                
                if StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical) || StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual)
                {
                    if StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual) {
                    }
                    else if StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual) {
                        menuArray.append(MenuModel(title: MENU_ACTIVATE_CARD, menuID: MENU_CARDS, imageName: "menu_card_block"))
                    }
                    else {
                        if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) {
                            menuArray.append(MenuModel(title: MENU_ACTIVATE_CARD, menuID: MENU_CARDS, imageName: "menu_card_block"))
                        }
                    }
                }
                else {
                    menuArray.append(MenuModel(title: MENU_ACTIVATE_CARD, menuID: MENU_CARDS, imageName: "menu_card_block"))
                }
                
                handleTrackCardMenu()
            }
            else {
                if let cardoverview = StoredData.shared().cardDataModel, cardoverview.signature_upload == true {
                    menuArray.append(MenuModel(title: MENU_CARDS, menuID: MENU_CARDS, imageName: "menu_card"))
                }
                else {
                    //No Stashfin Card Found. Apply for Stashfin Card
                    menuArray.append(MenuModel(title: MENU_CARDS, menuID: MENU_CARDS, imageName: "menu_card"))
                }
            }
        }
    }
    
    private func handleTrackCardMenu() {
        let hasNewVendorPhysicalCard = StoredData.shared().hasCard(vendorType: .NEW, cardType: .Physical)
        
        let oldPhysicalCardUnlocked = (StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) && StoredData.shared().getShippingDetails(vendorType: .OLD)?.enable == true && StoredData.shared().isCardUnlocked(vendorType: .OLD, cardType: .Physical))
        
        if hasNewVendorPhysicalCard || oldPhysicalCardUnlocked {
            menuArray.append(MenuModel(title: MENU_TRACK_CARD, menuID: MENU_TRACK_CARD, imageName: "menu_card"))
        }
    }
     */

    func moveToHomeVC(refreshLOC: Bool = false) {
        
        if let vc = CommonUtils.shared().getSpecificVC(targetClass: DashboardSFVC.self, navController: CommonHandler.shared().homeNavController) as? DashboardSFVC {
            //If DashboardSFVC is in navigation Stack
            //Self Funding Rejected Customer Dashboard

            CommonHandler.shared().homeNavController.popToViewController(vc, animated: true)
            return
        }
        else if let vc = CommonUtils.shared().getSpecificVC(targetClass: DashboardVC.self, navController: CommonHandler.shared().homeNavController) as? DashboardVC {
            //If DashboardVC is in navigation Stack

            if refreshLOC {
                vc.setLOCDisplayData()
            }
            CommonHandler.shared().homeNavController.popToViewController(vc, animated: true)
            return
        }
        
        //else move to first index
        self.selectMenuActionWith(index: 0)
    }
    
    private func selectMenuActionWith(index: Int) {
        if index < menuArray.count
        {
            let model = menuArray[index]
            let obj = getVCIdentifierAndStoryboard(menuID: model.menuID)
            
            if let navigationController = self.sideMenuViewController.contentViewController as? UINavigationController, let obj = obj
            {
                self.selectedIndex = index
                tableView.reloadData()

                let vc = CommonUtils.shared().intializeViewController(vcIdentifier: obj.0, storyboardName: obj.1)
                navigationController.viewControllers = [vc]
                self.sideMenuViewController.hideViewController()
            }
        }
    }
    
    func getMenuIndex(menuID: String) -> Int? {
        return menuArray.firstIndex { (model) -> Bool in
            return model.menuID.uppercased() == menuID.uppercased()
        }
    }
    
    func moveToCardsScreen() {
//        if let index = getMenuIndex(menuID: MENU_CARDS) {
//            tableCellTapAction(index: index)
//        }
//        else {
//            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
//
//            if let vc = st.instantiateViewController(withIdentifier: "StashFinCardsVC") as? StashFinCardsVC {
//                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
//            }
//        }
    }
    
    private func getVCIdentifierAndStoryboard(menuID: String) -> (String, String)? {
        
        if menuID == MENU_HOME                  { return ("DashboardVC", Storyboard.HOME) }
//        else if menuID == MENU_SU_HOME          { return ("DashboardSUVC", Storyboard.HOME) }
//        else if menuID == MENU_SF_HOME          { return ("DashboardSFVC", Storyboard.HOME) }
        else if menuID == MENU_PAYMENT_HISTORY  { return ("PaymentHistoryVC", Storyboard.HOME) }
//        else if menuID == MENU_CARDS            { return ("StashFinCardsVC", Storyboard.HOME) }
        else if menuID == MENU_PAYBACK          { return ("PaybackVC", Storyboard.HOME) }
        else if menuID == MENU_PROFILE          { return ("ProfileVC", Storyboard.HOME) }
        else if menuID == MENU_OFFER            { return ("OffersVC", Storyboard.HOME) }
        else if menuID == MENU_CALCULATOR       { return ("CalculatorVC", Storyboard.HOME) }
        else if menuID == MENU_APP_LOCK         { return ("ManageMPinVC", Storyboard.HOME) }
//        else if menuID == MENU_TRACK_CARD       { return ("TrackCardVC", Storyboard.HOME) }
        else if menuID == MENU_REFER_EARN       { return ("ReferEarnVC", Storyboard.HOME) }
        else if menuID == MENU_MY_REWARDS       { return ("MyRewardsVC", Storyboard.HOME) }
        else if menuID == MENU_MY_VOUCHERS      { return ("MyVouchersVC", Storyboard.HOME) }
        else if menuID == FCR_RECOMMENDATION    { return ("FCRRecommendationVC", Storyboard.HOME)}
        else if menuID == FCR_Analysis          { return ("FCRAnalysisViewController", Storyboard.HOME)}
        else if menuID == FCR_Home              { return ("FCRStatusViewController", Storyboard.HOME)}
//        else if menuID == MENU_ALL_TRANSACTION  { return ("TransactionsVC", Storyboard.HOME) }
//        else if menuID == MENU_MANAGE_CARD      { return ("ManageCardViewController", Storyboard.HOME)}
        else if menuID == MENU_ELV8_HOME        { return ("Elv8BaseVC", Storyboard.ELEV8)}
        else if menuID == MENU_CB_PAY_NOW_HOME  { return ("CBHomeDashBoardVC", Storyboard.CREDIT_BUILDER)}
        else if menuID == MENU_CB_SCORE_HOME    { return ("CBScoreDashboardVC", Storyboard.CREDIT_BUILDER)}
        else                                    { return nil }
    }
    
    
    func tableCellTapAction(index: NSInteger) {
        let model = menuArray[index]
        
        if model.menuID == MENU_LOGOUT {
            CommonHandler.shared().presentLoginViewController()
        }
        else if model.menuID == MENU_FAQ {
            let vc = WebPageVC()
            vc.setData(url: ServiceUrl.FAQ_LINK, urlType: .WEB_LINK)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_STASH_EARN {
            guard let url = StoredData.shared().loginDataModel?.pp_url else { return }
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .WEB_LINK)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_TRANSFER_FUNDS {
            if StoredData.shared().locDataModel?.sup_cards == false {
                CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SCIntroVC", storyboardName: Storyboard.HOME), animated: true)
            }
            else {
                CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SCListVC", storyboardName: Storyboard.HOME), animated: true)
            }
            
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_REGISTER_FOR_CALL_BACK {
            openRegisterForCallBackPage()
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_JOIN_US_ON_TELEGRAM {
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "TelegramRevisedVC", storyboardName: Storyboard.HOME)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_CONTACT_US {
            openContactUsPage()
            
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_TRANSFER_TO_BANK {
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "BenificiaryListVC", storyboardName: Storyboard.HOME)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_PCR_DOWNLOAD_REPORT {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_PCR_CHECK_REPORT {
            CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRIntroVC", storyboardName: Storyboard.PCR), animated: true)
            self.sideMenuViewController.hideViewController()
        }
        else if model.menuID == MENU_PAY_BILL_EMI {
            self.selectedIndex = index
            tableView.reloadData()

            CommonHandler.shared().moveToPaymentScreen(showMenu: true)
            self.sideMenuViewController.hideViewController()
        }
        else {
            self.selectMenuActionWith(index: index)
        }
    }
    
    func openRegisterForCallBackPage(){
        let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
        let deviceId = CommonUtils.shared().getValidatedString(string:CommonUtils.shared().getDeviceID())
        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.MAIN_WEB_URL + "contact-us" + "?" + "auth_token=" + token + "&device_id=" + deviceId + "&app_tickets=app_tickets", urlType: .WEB_LINK)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
    
    func openContactUsPage() {
        let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
        let deviceId = CommonUtils.shared().getValidatedString(string:CommonUtils.shared().getDeviceID())

        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.MAIN_WEB_URL + "detail?tab=customer-support" + "&auth_token=" + token + "&device_id=" + deviceId + "&mode=app", urlType: .WEB_LINK)
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
}

extension MenuVC : UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menuArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuTableCell", for: indexPath) as! MenuTableCell
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        
        let model = menuArray[indexPath.row]
        cell.menuLabelText.text = model.title
        cell.menuLabelText.font = CustomFont.shared().GETFONT_REGULAR(19)
        
        if self.selectedIndex == indexPath.row {
            cell.menuImageLogo.image = UIImage(named: model.imageName)
            cell.menuLabelText.textColor = Color.DARK_RED
        }
        else {
            cell.menuImageLogo.image = UIImage(named: model.disableImageName)
            cell.menuLabelText.textColor = .black
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableCellTapAction(index: indexPath.row)
    }
}
