//
//  DashboardVC.swift
//  Stashfin
//
//  Created by Mac on 21/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class DashboardVC: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var bg1View: UIView!
    @IBOutlet weak var bg2View: UIView!
    @IBOutlet weak var bg3View: UIView!
    
    @IBOutlet weak var cardDetailLabel: UILabel!
    @IBOutlet weak var emiDetailLabel: UILabel!
    @IBOutlet weak var billDetailLabel: UILabel!
    
    @IBOutlet weak var limitView: UIView!
    @IBOutlet weak var ulimitView: UIView!
    @IBOutlet weak var avlimitView: UIView!
    @IBOutlet weak var ulimitViewWidth: NSLayoutConstraint!
    
    @IBOutlet weak var alimitLabel: UILabel!
    @IBOutlet weak var alimitImgView: UIImageView!
    
    @IBOutlet weak var ulimitLabel: UILabel!
    @IBOutlet weak var ulimitImgView: UIImageView!
        
    @IBOutlet weak var cardBgView: UIView!
    @IBOutlet weak var balanceInfoButtonWidth: NSLayoutConstraint!
    @IBOutlet weak var billInfoButtonWidth: NSLayoutConstraint!

    private var textPopupView: CustomPopupView!
    private var infoPopupView: FeeDetailsPopupView!
    private var locBlurView: FreeLOCBlurView!
    
    private var cardCarousel: iCarousel!
    
    private var carouselModelArray: [String] = []
//#if STASHFIN
//    private var cardAddressPopUp : CardDeliveryAddressPopUp!
//    private var cardCustomActionSheet : CustomActionSheetPopUp!
//#endif
    
//    private let CAROUSEL_NO_CARD                = "CAROUSEL_NO_CARD"
//    private let CAROUSEL_PHYSICAL_CARD          = "CAROUSEL_PHYSICAL_CARD"
//    private let CAROUSEL_VIRTUAL_CARD           = "CAROUSEL_VIRTUAL_CARD"
    private let CAROUSEL_FREE_CARD              = "CAROUSEL_FREE_CARD"
//    private let CAROUSEL_REQUEST_CARD           = "CAROUSEL_REQUEST_CARD"
//    private let CAROUSEL_BLOCKED_CARD           = "CAROUSEL_BLOCKED_CARD"
//    private let CAROUSEL_PENDING_REG_CARD       = "CAROUSEL_PENDING_REG_CARD"
//    private let CAROUSEL_ACTIVATE_PH_CARD       = "CAROUSEL_ACTIVATE_PH_CARD"
//    private let CAROUSEL_ACTIVATE_V_CARD        = "CAROUSEL_ACTIVATE_V_CARD"
//    private let CAROUSEL_REGISTER_NEW_CARD      = "CAROUSEL_REGISTER_NEW_CARD"
//    private let CAROUSEL_SUPPLEMENTARY_CARD     = "CAROUSEL_SUPPLEMENTARY_CARD"
    private let CAROUSEL_INCREASE_LIMIT_CARD    = "CAROUSEL_INCREASE_LIMIT_CARD"
//    private let CAROUSEL_GET_30K_CARD           = "CAROUSEL_GET_30K_CARD"
    private let CAROUSEL_P2P_CARD               = "CAROUSEL_P2P_CARD"
    private let WAIVER_CAMPAIGN_CARD            = "WAIVER_CAMPAIGN_CARD"
//    private let SELF_FUNDING_LOC_CARD           = "SELF_FUNDING_LOC_CARD"
//    private let CARD_NOT_ENABLED                = "CARD_NOT_ENABLED"
    private let CAROUSEL_DEFAULT_CARD           = "CAROUSEL_DEFAULT_CARD"
    private let CAROUSEL_PCR_GET_REPORT         = "CAROUSEL_PCR_GET_REPORT"

    
    private var menuArray: [MenuModel] = []
    
//    let MENU_LOAD_MY_CARD       = "Load My Card"
//    let MENU_VIEW_ALL_TXN       = "View all Transactions"
    let MENU_PAY_BILL_EMI       = "Pay Bill & EMI"
    let MENU_FUTURE_PAYMENTS    = "Future Payments"
    let MENU_GET_INSTANT_FUNDS  = "Get Instant Funds"
//    let MENU_GET_STASHFIN_CARDS = "Get Stashfin Cards"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        setupView()
        
        if StoredData.shared().loginDataModel?.offer_eligible == true {
            showOfferPopup()
        }
//#if STASHFIN
//        if StoredData.shared().loginDataModel?.card_verification == true && StoredData.shared().showCardAddressPopUp == true {
//            showCardAddressPopUp()
//        }
//#endif
        
        if StoredData.shared().loginDataModel?.is_payment_overdue == true && StoredData.shared().openPayBillEMIScreen == true {
            StoredData.shared().setOpenPayBillEMIScreen(show: false)
            
            CommonHandler.shared().moveToPaymentScreen()
        }
        
        setLOCDisplayData()
//        callGetEmailIdList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.DASHBOARD.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Home")
        }
//        if StoredData.shared().isOkycHome {
//            callOkycStatus { isSuccess in
//
//            }
//        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    /*
    private func callOkycStatus(handler : @escaping (_ isSuccess:Bool) -> Void){
        var param = [String : Any]()
        param["mode"] = "okycCheckStatus"
        param["card_type"] = "P"
        
        Webservices.shared().callOkycStatus(showLoader: true, params: param) {  isSuccess,parsedJson in
            if isSuccess {
                
                if parsedJson?.address_verify_required ?? false {
                    
                    let param: [String : Any] = ["mode" : "addressVerification"]
                    
                    Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                        
                        if let dictionary = responseObj as? [String : Any] {
                            if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                                let vc = WebPageVC()
                                vc.setData(url: url, urlType: .VERIFY_ADDRESS_HOME)
                                CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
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
            }else{
                
            }
        }
    }
    
    private func openNewCardActivationPopup() {
        
        if StoredData.shared().showNewVirCardPopupAfterLogin {
            //In Card Overview Api response added 1 string param "card_overview->card_address_url". This will have a url and when we are getting this url we need to show a popup from bottom of screen 1.png
            
            if let url = StoredData.shared().cardDataModel?.card_address_url, !url.isEmpty {
                
                let cardBank = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.cards?.physical?.card_bank).uppercased()
                let cardNumber = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.cards?.physical?.card_no).suffix(4)
                
                let msg = "<html><body><center><p>Your \(cardBank) Stashfin Credit Line Card ending \(cardNumber) has been blocked. Hence you will not be able to load funds on your old \(cardBank) Stashfin Card.</p><p>Verify your address and KYC for a new, upgraded and lifetime free card to be delivered at your doorstep.</p><p><i>*Any outstanding balance on your old \(cardBank) Stashfin Card will be trasferred to your upgraded Stashfin Card within 5 working day's of activating your new card</i></p></center></body></html>"
                
                let cardActivatePopup: CardPopupView = .fromNib()
                cardActivatePopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                cardActivatePopup.setProperties(title: "Your \(cardBank) Stashfin Card has been blocked!", message: msg, delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "exclamation", showNextButton: true, nextButtonTitle: "Activate Card", tag: 10001)
                
                self.view.addSubview(cardActivatePopup)
                
                cardActivatePopup.showPopup()
                
                StoredData.shared().setNewVirCardPopupAfterLogin(status: false)
            }
            else {
                //If card_address_url will not have any url and new_vendor object having non null values then we will show 2.png or 3.png
                if let newVendor = StoredData.shared().cardDataModel?.new_vendor
                {
                    if let shipDetails = newVendor.shipping_details {
                        //When we will show 3.png- if card_overview->new_vendor-> shipping_details is not null.
                        
                        let addressType = CommonUtils.shared().getValidatedString(string: shipDetails.address_type)
                        
                        let courierCompany = CommonUtils.shared().getValidatedString(string: shipDetails.courier_company)
                        
                        let trackingNumber = CommonUtils.shared().getValidatedString(string: shipDetails.courier_tracking_number)
                        
                        let msg = "<html><body><center><p>Your new Card has been dispatched to your \(addressType) Address. The \(courierCompany) Tracking ID Number is \(trackingNumber). Register your new Card to start using your funds instantly!</p></center></body></html>"
                        
                        let cardActivatePopup: CardPopupView = .fromNib()
                        cardActivatePopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                        cardActivatePopup.setProperties(title: "Activate your New Card!", message: msg, delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "congratulation_pullup", showNextButton: true, nextButtonTitle: "Activate Card", showLinkButton: true, linkButtonTitle: "Track your Physical Card", tag: 10002)
                        
                        self.view.addSubview(cardActivatePopup)
                        
                        cardActivatePopup.showPopup()
                        
                        StoredData.shared().setNewVirCardPopupAfterLogin(status: false)
                    }
                    else if let details = newVendor.details, let _ = details.entityId, let _ = details.vendor_code
                    {
                        //When we will show 2.png- if card_overview->new_vendor->details object is not blank (at least entityId and vendor_code should not be blank inside this object)
                        
                        let msg = "<html><body><center><p>You have been assigned a new Card. The Tracking ID of your new Card will be shared with you within 3 working days.</p></center></body></html>"
                        
                        let cardActivatePopup: CardPopupView = .fromNib()
                        cardActivatePopup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                        cardActivatePopup.setProperties(title: "Activate your New Card!", message: msg, delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "congratulation_pullup", showNextButton: true, nextButtonTitle: "Activate Card", tag: 10002)
                        
                        self.view.addSubview(cardActivatePopup)
                        cardActivatePopup.showPopup()
                        StoredData.shared().setNewVirCardPopupAfterLogin(status: false)
                    }
                }
            }
        }
    }

    
    private func callGetEmailIdList() {
        Webservices.shared().getEmailIdList(showLoader: true) { isSuccess in
            if isSuccess {
                
            }
        }
    }

     
#if STASHFIN
    private func showCardDeliveryPopup(){
        self.cardAddressPopUp = .fromNib()
        self.cardAddressPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
        self.view.addSubview(self.cardAddressPopUp)
        self.cardAddressPopUp.showPopup()
    }
    
    private func callCardAddressPopup(showloader: Bool , confirmAddressNum : String){
        
        Webservices.shared().serviceCardAddressPopup(showLoader: showloader, confirmAddressNum: confirmAddressNum) { isSuccess in
            if confirmAddressNum == "1" {
                self.showCardCustomActionSheetPopup()
            }
        }
    }
    
    private func showCardCustomActionSheetPopup(){
        self.cardCustomActionSheet = .fromNib()
        self.cardCustomActionSheet.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
        self.view.addSubview(self.cardCustomActionSheet)
    }
#endif
    */
    
    func setupCardCarouselData() {
        self.carouselModelArray.removeAll()
        
        //We need to check old assigned cards instead of new vendor cards
        if StoredData.shared().locDataModel?.waiver_campaign_url?.isValidURL ?? false {
            self.carouselModelArray.append(WAIVER_CAMPAIGN_CARD)
        }
        
        /*
        if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) || StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual)
        {
            if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical)
            {
                if StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical) {
                    if StoredData.shared().isCardBlocked(cardType: .Physical){
                        self.carouselModelArray.append(CAROUSEL_BLOCKED_CARD)
                    }
                    else {
                        self.carouselModelArray.append(CAROUSEL_PHYSICAL_CARD)
                    }
                }
                else {
                    if StoredData.shared().isCardOTPVerified(vendorType: .OLD, cardType: .Physical) {
                        self.carouselModelArray.append(CAROUSEL_PENDING_REG_CARD)
                    }
                    else {
                        self.carouselModelArray.append(CAROUSEL_ACTIVATE_PH_CARD)
                    }
                }
            }
            
            if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual)
            {
                if StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual) {
                    if StoredData.shared().isCardBlocked(cardType: .Virtual){
                        self.carouselModelArray.append(CAROUSEL_BLOCKED_CARD)
                    }
                    else {
                        self.carouselModelArray.append(CAROUSEL_VIRTUAL_CARD)
                    }
                }
                else {
                    if StoredData.shared().isCardOTPVerified(vendorType: .OLD, cardType: .Virtual) {
                        self.carouselModelArray.append(CAROUSEL_PENDING_REG_CARD)
                    }
                    else {
                        self.carouselModelArray.append(CAROUSEL_ACTIVATE_V_CARD)
                    }
                }
            }
        }
        else {
            if let custID = StoredData.shared().getCustomerID(), StoredData.shared().loginDataModel?.is_card_enabled == true {
                let key = "\(UserDefaultKey.CARD_REQUESTED)_\(custID)"
                
                if let requested = CommonUtils.shared().getDataFromSecretUserDefault(key: key) as? Bool, requested == true {
                    self.carouselModelArray.append(CAROUSEL_REQUEST_CARD)
                }
                else {
                    self.carouselModelArray.append(CAROUSEL_GET_30K_CARD)
                }
            }
        }
         */
        
        if CommonHandler.shared().isBillingOrFCPCustomer() {
            self.carouselModelArray.insert(CAROUSEL_FREE_CARD, at: 0)
        }
        
        //When we are having details in new_vendor then we will show a new card on front like 4.png
//        if StoredData.shared().cardDataModel?.new_vendor?.cards?.isEmpty == false {
//            self.carouselModelArray.insert(CAROUSEL_REGISTER_NEW_CARD, at: 0)
//        }
        
//        if let loginData = StoredData.shared().loginDataModel, loginData.sup_enable == true, StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical), StoredData.shared().isCardUnlocked(vendorType: .OLD, cardType: .Physical), StoredData.shared().locDataModel?.can_reload_card == true {
//
//            self.carouselModelArray.insert(CAROUSEL_SUPPLEMENTARY_CARD, at: 0)
//        }
        
#if STASHFIN
        if StoredData.shared().loginDataModel?.pp_url?.isValidURL ?? false {
            self.carouselModelArray.insert(CAROUSEL_P2P_CARD, at: 0)
        }
#endif

//        if let isSelf = StoredData.shared().loginDataModel?.is_self, isSelf.get() == "1" {
//            self.carouselModelArray.insert(SELF_FUNDING_LOC_CARD, at: 0)
//        }
//
//        if StoredData.shared().loginDataModel?.is_card_enabled == false {
//            self.carouselModelArray.insert(CARD_NOT_ENABLED, at: 0)
//        }
        
#if STASHFIN
        if StoredData.shared().locDataModel?.cli_eligible == 1 {
            self.carouselModelArray.insert(CAROUSEL_INCREASE_LIMIT_CARD, at: 0)
        }
#endif

        if CommonHandler.shared().checkPCREnabled() {
            self.carouselModelArray.insert(CAROUSEL_PCR_GET_REPORT, at: 0)
        }
        
        if self.carouselModelArray.isEmpty {
            //SA-2019 :: show card_default_banner
            self.carouselModelArray.append(CAROUSEL_DEFAULT_CARD)
        }
        
        cardCarousel.reloadData()
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        self.navigationController?.navigationBar.isHidden = true
        setupTableData()
        
        tableView.register(UINib(nibName: "ButtonCell", bundle: nil), forCellReuseIdentifier: "ButtonCell")
        tableView.tableFooterView = UIView()
        
        limitView.layer.borderColor = Color.BLUE.cgColor
        limitView.layer.borderWidth = 2.0
        limitView.layer.cornerRadius = 7.0
        limitView.layer.masksToBounds = true
        
        ulimitView.backgroundColor = .lightGray
        avlimitView.backgroundColor = Color.MILD_GREEN
        
        cardCarousel = iCarousel()
        cardCarousel.type = .coverFlow
        cardCarousel.backgroundColor = .white
        cardBgView.addSubview(cardCarousel)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            DispatchQueue.main.async {
                self.cardCarousel.frame = CGRect(x: 0, y: 0, width: self.cardBgView.frame.size.width, height: self.cardBgView.frame.size.height)
                self.cardCarousel.dataSource = self
            }
        }
        
        /*
        if StoredData.shared().loginDataModel?.is_card_enabled == true {
            openNewCardActivationPopup()
        }
         */
    }
    
    private func setupTableData() {
//        if !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) &&  !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) && StoredData.shared().loginDataModel?.imps_enable == false && StoredData.shared().loginDataModel?.is_card_enabled == true {
//            menuArray.append(MenuModel(title: MENU_GET_STASHFIN_CARDS, menuID: MENU_GET_STASHFIN_CARDS, imageName: "load_my_Card"))
//        }
//        else if (StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) || StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual)) && StoredData.shared().loginDataModel?.imps_enable == false && StoredData.shared().loginDataModel?.is_card_enabled == true {
//            menuArray.append(MenuModel(title: MENU_LOAD_MY_CARD, menuID: MENU_LOAD_MY_CARD, imageName: "load_my_Card"))
//        }
//        else
        if StoredData.shared().loginDataModel?.imps_enable == true || StoredData.shared().locDataModel?.amazon_loc == true {
            menuArray.append(MenuModel(title: MENU_GET_INSTANT_FUNDS, menuID: MENU_GET_INSTANT_FUNDS, imageName: "dash_instant_fund"))
        }
        
//        if StoredData.shared().hasStashFinCard() {
//            menuArray.append(MenuModel(title: MENU_VIEW_ALL_TXN, menuID: MENU_VIEW_ALL_TXN, imageName: "view_tnx"))
//        }

        menuArray.append(MenuModel(title: MENU_PAY_BILL_EMI, menuID: MENU_PAY_BILL_EMI, imageName: "EMI_amount"))
        menuArray.append(MenuModel(title: MENU_FUTURE_PAYMENTS, menuID: MENU_FUTURE_PAYMENTS, imageName: "outgoing_emi"))
    }
    
    private func setLimitValues(label: UILabel, imageView: UIImageView, color: UIColor, boldText: String, regularText: String) {
        imageView.backgroundColor = color
        imageView.setCornerRadius()
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: regularText,
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(14),
                                                                   .foregroundColor: UIColor.gray]))
        
        fullAttributedString.append(NSAttributedString(string: boldText,
                                                       attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(15),
                                                                    .foregroundColor: UIColor.black]))
        
        label.attributedText = fullAttributedString
    }
    
    private func setCardValues(bgView: UIView, boldText: String, regularText: String, label: UILabel) {
        bgView.setCornerRadius()
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: boldText,
                                                       attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
        
        fullAttributedString.append(NSAttributedString(string: regularText,
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        
        label.textColor = .white
        label.attributedText = fullAttributedString
    }
    
    func setLOCDisplayData() {
        
        self.balanceInfoButtonWidth.constant = 0
        self.billInfoButtonWidth.constant = 0

        Webservices.shared().getLOCDetailsFromServer { [weak self] (success, error) in
            guard let `self` = self else { return }
            self.setupCardCarouselData()
            
            if success, let model = StoredData.shared().locDataModel {
                
                if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                    menuVC.handleTransferFundsMenu()
                }
                
                if let locLimit = model.loc_limit, let usedLoc = model.used_loc {
                    if  locLimit == 0.0 {
                        self.ulimitViewWidth = self.ulimitViewWidth.changeMultiplier(multiplier: CGFloat(1.0))
                    }else{
                        self.ulimitViewWidth = self.ulimitViewWidth.changeMultiplier(multiplier: CGFloat(usedLoc / locLimit))
                    }
                }
                
//                if let totalBalance = model.total_balance, let balanceOnCard = StoredData.shared().balanceOnCard, balanceOnCard > 0, totalBalance > balanceOnCard {
//
//                    self.balanceInfoButtonWidth.constant = 25
//                }
                                
                self.setLimitValues(label: self.alimitLabel, imageView: self.alimitImgView, color: Color.BLUE, boldText: "\(model.loc_limit ?? 0)".formatCurrency, regularText: "Approved Limit ")
                
                self.setLimitValues(label: self.ulimitLabel, imageView: self.ulimitImgView, color: .lightGray, boldText: "\(model.used_loc ?? 0)".formatCurrency, regularText: "Used Limit ")
                                
                self.setCardValues(bgView: self.bg1View, boldText: "Available Limit\n", regularText: "\(model.remaining_loc ?? 0)".formatCurrency, label: self.cardDetailLabel)
                
                let emiAmount = Double(model.next_emi_amount.get()) ?? 0
                
                if CommonHandler.shared().isBillingOrFCPCustomer() || model.bill_amount > 0 {
                    if let billEMIAmount = model.bill_emi_amount?.get(), !billEMIAmount.isEmpty, let billEMIDay = model.bill_emi_day?.get(), !billEMIDay.isEmpty {
                        self.billInfoButtonWidth.constant = 25
                    }

                    self.setCardValues(bgView: self.bg2View, boldText: "EMI Details\n", regularText: "\(emiAmount)".formatCurrency+"\n"+"\(model.next_emi_date ?? "")", label: self.emiDetailLabel)
                    
                    if model.bill_amount > 0 {
                        self.setCardValues(bgView: self.bg3View, boldText: "Bill Details\n", regularText: "\(model.bill_amount ?? 0)".formatCurrency+"\n"+"\(model.bill_date ?? "")", label: self.billDetailLabel)
                    }
                    else {
                        self.setCardValues(bgView: self.bg3View, boldText: "Bill Details\n", regularText: "\(model.bill_amount ?? 0)".formatCurrency+"\n"+"-", label: self.billDetailLabel)
                    }
                }
                else {
                    self.setCardValues(bgView: self.bg2View, boldText: "EMI Amount\n", regularText: "\(emiAmount)".formatCurrency, label: self.emiDetailLabel)
                    
                    self.setCardValues(bgView: self.bg3View, boldText: "EMI Date\n", regularText: "\(model.next_emi_date ?? "")", label: self.billDetailLabel)
                }
                
                if CommonHandler.shared().isBillingOrFCPCustomer(), StoredData.shared().locDataModel?.can_reload_card == true {
                    self.showLOCBlurView()
                }
            }
        }
    }
    
    @IBAction func balanceInfoButtonClicked(_ sender: Any) {
        if self.infoPopupView == nil {
            var arr = [KeyValueModel]()
            
            if let model = StoredData.shared().locDataModel, let totalBalance = model.total_balance, let balanceOnCard = StoredData.shared().balanceOnCard {
                arr.append(KeyValueModel(field: "Current Balance", value: "\(balanceOnCard)".formatCurrency))
                
                arr.append(KeyValueModel(field: "Pending Balance", value: "\(totalBalance - balanceOnCard)".formatCurrency))
                
                arr.append(KeyValueModel(field: "Total Balance", value: "\(totalBalance)".formatCurrency))
            }
            
            self.infoPopupView = .fromNib()
            self.infoPopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, title: "Card Balance", arrList: arr)
            self.view.addSubview(self.infoPopupView)
        }
        self.infoPopupView.showPopup()
    }
    
    @IBAction func billInfoButtonClicked(_ sender: UIButton) {
        if let model = StoredData.shared().locDataModel, let billEMIAmount = model.bill_emi_amount?.get(), let billEMIDay = model.bill_emi_day?.get() {
            sender.tooltip("Pay before Bill Date else your amount will be converted into EMIs of \(billEMIAmount.formatCurrency) due on the \(billEMIDay) of every month.", orientation: .bottom, configuration: {
                configuration in
                configuration.labelConfiguration.font = CustomFont.shared().GETFONT_REGULAR(13)
                return configuration
            })
        }
    }
    
    private func showLOCBlurView() {
        if let custID = StoredData.shared().getCustomerID()
        {
            let key = "\(UserDefaultKey.FIRST_TIME)_FREE_LOC_\(custID)"
            
            if CommonUtils.shared().getDataFromSecretUserDefault(key: key) == nil
            {
                self.locBlurView = .fromNib()
                self.locBlurView.setProperties(width: (AppDelegate.instance.window?.frame.size.width)!, height: (AppDelegate.instance.window?.frame.size.height)!, delegate: self)
                AppDelegate.instance.window?.addSubview(self.locBlurView)
                self.locBlurView.showPopup()
                
                CommonUtils.shared().saveData(value: true, key: key)
            }
        }
    }

/*
#if STASHFIN
    private func showCardAddressPopUp(){
        self.cardAddressPopUp = .fromNib()
        self.cardAddressPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
        self.view.addSubview(self.cardAddressPopUp)
    }
#endif
     */
    
    private func showOfferPopup() {
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView?.setProperties(title: "Congratulations!", message: "You are eligible for offers, Grab now from offer page.", delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "offer", nextButtonTitle: "View Offer")
            self.view.addSubview(self.textPopupView)
        }
        self.textPopupView.showPopup()
    }
    
    /*
    func callVerifyAddressService(urlType: URLType) {
        
        let param: [String : Any] = ["mode" : "addressVerification"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                    let vc = WebPageVC()
                    vc.setData(url: url, urlType: urlType)
                    CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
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
    
    private func updateOfferFlag() {
        
        let param: [String: Any] = ["mode" : "updateOfferEligibleFlag"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, allowOfflineAlert: false, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                StoredData.shared().setOfferEligible(status: false)
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    /*
    private func callGetCardService() {
        
        let param: [String : Any] = ["mode" : "LOCCardRequest"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    if page == LandingPage.PROFILE {
                        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_CARDS) {
                            menuVC.tableCellTapAction(index: index)
                        }
                    }
                    else if page == LandingPage.VERIFY_ADDRESS {
                        let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
                        
                        if let vc = st.instantiateViewController(withIdentifier: "AddressVerificationVC") as? AddressVerificationVC {
                            vc.setData(urlType: .VERIFY_ADDRESS)
                            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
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
     */
    
    private func fundTransfer() {
        if StoredData.shared().checkLOCAvailable() {
            if StoredData.shared().locDataModel?.amazon_loc == true, StoredData.shared().loginDataModel?.imps_enable == true {
                let fundPopupView: FundSelectionPopup = .fromNib()
                fundPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                fundPopupView.setProperties(delegate: self)
                self.view.addSubview(fundPopupView)
                fundPopupView.showPopup()
            }
            else if StoredData.shared().loginDataModel?.imps_enable == true {
                openBankAccountVerificationPopup()
            }
            else if StoredData.shared().locDataModel?.amazon_loc == true {
                openAmazonPayPopup()
            }
        }
    }
}

extension DashboardVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "OffersVC", storyboardName: Storyboard.HOME), animated: true)
        
        updateOfferFlag()
    }
}

extension DashboardVC: FreeLOCBlurViewDelegate {
    func knowMoreAction() {
        CommonHandler.shared().openGetFundsScreen(showIntro: true)
    }
}

extension DashboardVC : UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menuArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "ButtonCell", for: indexPath) as! ButtonCell
        cell.setProperties()
        let model = menuArray[indexPath.row]

//        if model.menuID == MENU_LOAD_MY_CARD{
//#if STASHFIN
//            cell.titleLbl.isHidden = false
//            cell.imgView.isHidden = false
//#elseif SENTINEL
//            cell.titleLbl.isHidden = true
//            cell.imgView.isHidden = true
//#endif
//            cell.titleLbl.isHidden = true
//            cell.imgView.isHidden = true
//            cell.titleLbl.text = "Earn reward points"
//            cell.titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
//            cell.titleLbl.textColor = UIColor.white
//        }
//        else {
            cell.titleLbl.isHidden = true
            cell.imgView.isHidden = true
//        }
        cell.button.setImage(UIImage(named: model.imageName), for: .normal)
        cell.button.setTitle(model.title, for: .normal)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let model = menuArray[indexPath.row]
        
//        if model.menuID == MENU_LOAD_MY_CARD {
//            CommonHandler.shared().handleLOCNavigation(showIntro: false)
//        }
//        else if model.menuID == MENU_VIEW_ALL_TXN {
//            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "TransactionsVC", storyboardName: Storyboard.HOME), animated: true)
//        }
//        else
        if model.menuID == MENU_PAY_BILL_EMI {
//            if StoredData.shared().locDataModel?.waiver_campaign_url?.isValidURL ?? false {
//                self.buttonActionCallBack(tag: 104)
//                return
//            }
            
            CommonHandler.shared().moveToPaymentScreen()
        }
        else if model.menuID == MENU_FUTURE_PAYMENTS {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "FuturePaymentVC", storyboardName: Storyboard.HOME), animated: true)
        }
        else if model.menuID == MENU_GET_INSTANT_FUNDS {
            fundTransfer()
        }
        /*
        else if model.menuID == MENU_GET_STASHFIN_CARDS {

            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            if let vc = st.instantiateViewController(withIdentifier: "StashFinCardsVC") as? StashFinCardsVC {
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
         */
    }
}

extension DashboardVC: FreeLOCCardDelegate {
    func freeLOCButtonAction() {
        if StoredData.shared().checkLOCAvailable() {
            CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "LoadCardIntroVC", storyboardName: Storyboard.HOME), animated: true)
        }
    }
}

extension DashboardVC: FundSelectionDelegate {
    func openBankAccountVerificationPopup() {
        if CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.account_no).isEmpty {
            CommonAlert.shared().showAlert(message: "Bank details not found")
        }
        else {
            CommonHandler.shared().openGetFundsScreen()
        }
    }
    
    func openAmazonPayPopup() {
        let popup: AmazonPayPopUp = .fromNib()
        popup.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        popup.setProperties()
        self.view.addSubview(popup)
        popup.showPopup()
    }
}

extension DashboardVC: iCarouselDataSource {
    
    func numberOfItems(in carousel: iCarousel) -> Int {
        return self.carouselModelArray.count
    }
    
    func carousel(_ carousel: iCarousel, viewForItemAt index: Int, reusing view: UIView?) -> UIView {
        
        switch self.carouselModelArray[index] {
        case CAROUSEL_P2P_CARD:
            let cardView = P2PCardView(frame: cardCarousel.frame)
            cardView.setProperties(cardImageName: "card_p2p", onClick: { isSuccess in
                guard let url = StoredData.shared().loginDataModel?.pp_url else { return }
                let vc = WebPageVC()
                vc.setData(url: url, urlType: .WEB_LINK)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            })
            return cardView
            /*
        case SELF_FUNDING_LOC_CARD:
            let cardView = P2PCardView(frame: cardCarousel.frame)
            cardView.setProperties(cardImageName: "self_funding_loc_card", onClick: { isSuccess in
                CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SFLocUserIntroVC", storyboardName: Storyboard.SELF_FUNDING), animated: true)
            })
            return cardView

        case CARD_NOT_ENABLED:
            let cardView = P2PCardView(frame: cardCarousel.frame)
            cardView.setProperties(cardImageName: "card_not_enabled", onClick: { isSuccess in })
            return cardView
            */
        case WAIVER_CAMPAIGN_CARD:
            let cardView = P2PCardView(frame: cardCarousel.frame)
            cardView.setProperties(cardImageName: "waiver_campaign_card", onClick: { isSuccess in
                guard let url = StoredData.shared().locDataModel?.waiver_campaign_url else { return }
                let vc = WebPageVC()
                vc.setData(url: url, urlType: .WAIVER_CAMPAIGN)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            })
            return cardView
            /*
        case CAROUSEL_PHYSICAL_CARD:
            //Physical Card
            return getRespectiveCardView(model: StoredData.shared().cardDataModel?.cards?.physical)

        case CAROUSEL_VIRTUAL_CARD:
            //Virtual Card
            return getRespectiveCardView(model: StoredData.shared().cardDataModel?.cards?.virtual)
            */
        case CAROUSEL_FREE_CARD:
            //Free Card
            let cardView = FreeLOCCardView(frame: cardCarousel.frame)
            cardView.setProperties(delegate: self)
            return cardView
            /*
        case CAROUSEL_NO_CARD:

            let cardView = OtherCardView(frame: cardCarousel.frame)
            cardView.setProperties(title: "Stashfin Credit Line Card", showNext: true, delegate: self, tag: 101)
            return cardView

        case CAROUSEL_ACTIVATE_PH_CARD:

            let cardView = OtherCardView(frame: cardCarousel.frame)
            cardView.setProperties(title: "Activate Physical Card", showNext: true, delegate: self, tag: 101)
            return cardView

        case CAROUSEL_ACTIVATE_V_CARD:

            let cardView = OtherCardView(frame: cardCarousel.frame)
            cardView.setProperties(title: "Activate Virtual Card", showNext: true, delegate: self, tag: 102)
            return cardView

        case CAROUSEL_REQUEST_CARD:

            let cardView = OtherCardView(frame: cardCarousel.frame)
            cardView.setProperties(title: "Card will be dispatched soon")
            return cardView

        case CAROUSEL_BLOCKED_CARD:

            let cardView = OtherCardView(frame: cardCarousel.frame)
            cardView.setProperties(title: "Your Card is blocked", showLock: true)
            return cardView

        case CAROUSEL_PENDING_REG_CARD:

            let cardView = OtherCardView(frame: cardCarousel.frame)
            cardView.setProperties(title: "Your card registration is pending please contact our customer care!", showInfo: true)
            return cardView

        case CAROUSEL_REGISTER_NEW_CARD:

            let cardView = NewVendorCardView(frame: cardCarousel.frame)
            cardView.setProperties(delegate: self)
            return cardView

        case CAROUSEL_SUPPLEMENTARY_CARD:

            let cardView = SupplementaryCardView(frame: cardCarousel.frame)
            cardView.setProperties(delegate: self)
            return cardView
            */
        case CAROUSEL_INCREASE_LIMIT_CARD:
            let cardView = P2PCardView(frame: cardCarousel.frame)
            cardView.setProperties(cardImageName: "card_cli_banner", onClick: { isSuccess in
                Webservices.shared().callEnhanceLimitService(fetchLoginData: false)
            })
            return cardView
        
        case CAROUSEL_PCR_GET_REPORT:
            let cardView = P2PCardView(frame: cardCarousel.frame)
            
            let imageName = (StoredData.shared().loginDataModel?.pcr_active_subscriber == true) ? "pcr_download_banner" : "pcr_get_score_banner"
            
            cardView.setProperties(cardImageName: imageName, onClick: { isSuccess in
                if StoredData.shared().loginDataModel?.pcr_active_subscriber == true {
                    CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
                }
                else {
                    CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRIntroVC", storyboardName: Storyboard.PCR), animated: true)
                }
            })
            return cardView

//        case CAROUSEL_GET_30K_CARD:
//
//            let cardView = Journey30KCardView(frame: cardCarousel.frame)
//            cardView.setProperties(line1: "Get Stashfin Card Now!", line2: "", cardImage: "no_card", delegate: self, tag: 10002)
//            return cardView
          
        case CAROUSEL_DEFAULT_CARD:
            let cardView = P2PCardView(frame: cardCarousel.frame)
            cardView.setProperties(cardImageName: "card_default_banner", onClick: { isSuccess in })
            return cardView
            
        default:
            return UIView()
        }
    }
    
    /*
    private func getRespectiveCardView(model: LoanModel.CardModel.Cards.PhysicalVirtualModel?) -> UIView {
        let name = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.card_details?.name).uppercased()
        
        let number = CommonUtils.shared().getValidatedString(string: model?.card_no)
        
        var expiry = ""
        
        if let month = model?.expiry_month, let year = model?.expiry_year {
            expiry = CommonUtils.shared().getValidatedString(string: month) + "/" + CommonUtils.shared().getValidatedString(string: year)
        }
        
        let cvv = CommonUtils.shared().getValidatedString(string: model?.cvv)
        
        let cardView = CustomCardView(frame: cardCarousel.frame)
        cardView.setProperties(name: name, cardNumber: number, expiry: expiry, cvv: cvv, cardType: (model?.card_type?.uppercased() == Constants.VIRTUAL_CARD_TYPE) ? .Virtual : .Physical, showCVV: (model?.card_type?.uppercased() == Constants.VIRTUAL_CARD_TYPE))
        return cardView
    }
     */
}

/*
extension DashboardVC: OtherCardDelegate {
    func buttonActionCallBack(tag: Int) {
        switch tag {
        case 101:
            //CAROUSEL_NO_CARD / CAROUSEL_ACTIVATE_PH_CARD - Move to Request Physical Card Screen
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "RequestForCard", storyboardName: Storyboard.HOME), animated: true)
        case 102:
            //CAROUSEL_ACTIVATE_V_CARD - Move to Virtual Card Intro Page
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "CardActivationIntroVC") as? CardActivationIntroVC {
                vc.setData(cardType: .Virtual)
                vc.isFromDashBoard = true
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        default:
            break
        }
    }
}

extension DashboardVC: SupplementaryCardDelegate {
    func supArrowButtonAction(tag: Int) {
        
        if StoredData.shared().locDataModel?.sup_cards == false {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SCIntroVC", storyboardName: Storyboard.HOME), animated: true)
        }
        else {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SCListVC", storyboardName: Storyboard.HOME), animated: true)
        }
    }
}

extension DashboardVC: NewVendorCardDelegate {
    func arrowButtonAction(tag: Int) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToCardsScreen()
        }
    }
}

extension DashboardVC: CardPopupDelegate {
    func cardNextButtonAction(tag: Int) {
        //On Click of Activate Card button we will take customer on the screen where we shows both cards 5.png
        
        if tag == 10001 {
            if let url = StoredData.shared().cardDataModel?.card_address_url, !url.isEmpty {
                let vc = WebPageVC()
                vc.setData(url: url, urlType: .ACTIVATE_NEW_CARD)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
        else if tag == 10002 {
            if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                menuVC.moveToCardsScreen()
            }
        }
    }
    
    func linkButtonAction(tag: Int) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_TRACK_CARD) {
            menuVC.tableCellTapAction(index: index)
        }
        else {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "TrackCardVC") as? TrackCardVC {
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
    }
}

extension DashboardVC: Journey30KCardDelegate {
    func buttonAction(tag: Int) {
        if tag == 10002 {
            //Get 30K card
            callGetCardService()
        }
    }
}

extension DashboardVC : CardDashBoardVCDelegate {
    
    func callBack() {
        Webservices.shared().getCardDetailsFromServer { isSuccess in
        }
    }
}

#if STASHFIN
extension DashboardVC : CardDeliveryAddressPopUpDelegate {
    
    func didTapOnCrossButton(tag: Int) {
        cardAddressPopUp.removeFromSuperview()
    }
    
    func didTapOnDoneButton(tag: Int) {
        cardAddressPopUp.removeFromSuperview()
        callCardAddressPopup(showloader: true , confirmAddressNum: "1")
    }
    
    func didTapOnSelectDifferentAddress(tag: Int) {
        cardAddressPopUp.removeFromSuperview()
        callVerifyAddressService(urlType: .CHANGE_ADDRESS)
    }
    
    func callCardAddresspopup() {
        callCardAddressPopup(showloader: false , confirmAddressNum: "0")
    }
}

extension DashboardVC : CustomActionSheetPopUpDelegate {
    
    func didTapOnCrossButtonPopup(tag : Int){
        cardCustomActionSheet.removeFromSuperview()
    }
    
    func didTapOnDoneButtonPopup(tag : Int){
        cardCustomActionSheet.removeFromSuperview()
        
    }
}
#endif

 */
