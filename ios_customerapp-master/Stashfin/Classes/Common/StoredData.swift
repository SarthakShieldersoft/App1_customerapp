//
//  StoredData.swift
//  Stashfin
//
//  Created by Mac on 16/11/19.
//  Copyright © 2019 Mac. All rights reserved.
//

import Foundation
import UIKit

struct HelpVideosModel: Codable {
    var page_name: String
    var complete_status: Int64
    var click: Int64
}

class StoredData{
    //Initializer access level change now
    private static var instance: StoredData?
    
    static func shared() -> StoredData{
        if instance == nil {
            instance = StoredData()
        }
        return instance!
    }
    
    enum VendorType {
        case NEW
        case OLD
        case NEW_OLD //First check new vendor than old
    }
    
    enum MuteNotificationStatus: String {
        case no_mute
        case enable
        case mute
        
        var title: String {
            switch self {
            case .no_mute: return "Mute Notifications"
            case .enable: return "Enable Notifications"
            case .mute: return "Mute Notifications"
            }
        }
    }
    
    struct APNSNotificationInfo {
        var notificationID: Any?
        var redirectionPage: Any?
        var videoURL: Any?
        var type: String
    }
    
    struct DeepLinkInfo {
        var redirectPage: String?
        var tab: String?
    }

    struct SocialLoginModel: Codable {
        let email : String?
        let name : String?
        let profilePic : String?
        let social_source : String?
        let social_id : String?
    }
    
    var totalStashCash : String?
    var cityMasterArray: [DropDown] = []
    var stateMasterArray: [DropDown] = []
    var emailListArray: [DropDown] = []
    var showCardAddressPopUp = false

    
    var isFCR = false
    var mobileNumber : String?
    var mobileNumberStashFin : String?
    var deviceId : String?
    var isOkycHome = false
    
    private(set) var loginDataModel: LoginModelClasses.UserModel?
    private(set) var locDataModel: LoanModel.LOCModel?
    var cardDataModel: LoanModel.CardModel?
    var elv8DataModel: Elv8ModelClasses.Elv8HomeModel?

    private(set) var pinCode: String?
    private(set) var productID: Int?
    private(set) var isLoggedIn = false
    private(set) var showNewVirCardPopupAfterLogin = true
    private(set) var apnsInfo: APNSNotificationInfo?
    private(set) var deepLinkInfo: DeepLinkInfo?
    private(set) var socialLoginModel: SocialLoginModel?
    private(set) var redeemMultipleAmount: Int = 1500
    private(set) var redeemAllowedPercentage: Double = 100
    private(set) var balanceOnCard: Double?
    private(set) var openPayBillEMIScreen = true

    
    func getMuteNotificationStatus() -> MuteNotificationStatus {
        if StoredData.shared().loginDataModel?.all_loan_paid == false {
            return .no_mute
        }
        else {
            if StoredData.shared().loginDataModel?.mute_notification == true {
                return .enable
            }
            else {
                return .mute
            }
        }
    }
    
    func sampleAddress() -> String {
        
        return "<html><body><p>Please make sure that your address is as per the following format :</p><p><strong>1.&nbsp;</strong>Mention&nbsp;<em>house Number, Street Number, Locality and City&nbsp;</em>in the Address fields.</p><p><strong>2.</strong>&nbsp;Separate the different parts of your address by using commas (,).</p><p><strong>3.&nbsp;</strong>PIN Code should be mentioned in the PIN Code field, and not in the Address field.</p><p>A sample of a proper address is:&nbsp;</p><p><strong>Address: J-201, Press Enclave,&nbsp; Malviya Nagar</strong></p><p><strong>State: Delhi-NCR</strong></p><p><strong>City: New Delhi</strong></p><p><strong>PIN Code: 110017</strong></p><p><em>*An incorrect address might lead to your application being rejected.</em></p></body></html>"
    }
    
    func getAppStatus() -> String? {
        
        if let loginData = loginDataModel {
            if loginData.landing_page == LandingPage.LOAN_CLOSED {
                return ApplicationStatus.CANCELLED
            }
            else {
                return loginData.latest_loan_details?.current_status?.lowercased()
            }
        }
        
        return nil
    }
    
    func getRedeemPercentile(redeemValue: Double, emiVoucherAmount: Double) -> Double {
        
        let allowedRedeemAmount = Int(emiVoucherAmount * (redeemAllowedPercentage / 100))
        var nearByMultipleOfRedeemAmount = (Int(redeemValue) / redeemMultipleAmount) * redeemMultipleAmount
        
        if allowedRedeemAmount < nearByMultipleOfRedeemAmount {
            nearByMultipleOfRedeemAmount = (allowedRedeemAmount / redeemMultipleAmount) * redeemMultipleAmount
        }
        
        return Double(nearByMultipleOfRedeemAmount)
    }
    
    func setOpenPayBillEMIScreen(show: Bool) {
        self.openPayBillEMIScreen = show
    }
    
    func setRedeemMultipleAmount(maxRedeem: Int) {
        self.redeemMultipleAmount = maxRedeem
    }
    
    func setBalanceOnCard(balance: Double?) {
        self.balanceOnCard = balance
    }
    
    func setRedeemAllowedPercentage(percent: Double) {
        self.redeemAllowedPercentage = percent
    }
    
    func setLoginData(model: LoginModelClasses.UserModel?) {
        self.loginDataModel = model
        setCustomerID()
    }
    
    func setSocialLoginData(model: SocialLoginModel?) {
        self.socialLoginModel = model
    }
    
    func setLandingPage(page: String) {
        self.loginDataModel?.landing_page = page
    }
    
    func setMuteNotification(val: Bool) {
        self.loginDataModel?.mute_notification = val
    }
    
    func setUserProfilePicURL(url: String) {
        self.loginDataModel?.profile_pic = url
    }
    
    private func setCustomerID() {
        if let loginData = self.loginDataModel, let custID = loginData.customer_id {
            CommonUtils.shared().saveData(value: custID, key: UserDefaultKey.CUSTOMER_ID)
            
            setPhoneNumber(custID: custID, phone: loginData.phone)
            setEmail(custID: custID, email: loginData.email)
            setMPINStatus(status: (loginData.m_pin?.get() == "1"))
            //SA-2368
//            setPinCode(pin: loginData.pincode)
            setTouchIDStatus(status: (loginData.biometric == "1"))
        }
    }
    
    func getCustomerID() -> String? {
        if let custID = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.CUSTOMER_ID) as? String, !custID.isEmpty {
            return custID
        }

        return nil
    }
    
    private func setPhoneNumber(custID: String, phone: String?) {
        if let phone = phone {
            CommonUtils.shared().saveData(value: phone, key: "\(UserDefaultKey.CUSTOMER_PHONE)_\(custID)")
        }
    }
    
    func getPhoneNumber() -> String? {
        if let custID = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.CUSTOMER_ID) as? String, !custID.isEmpty
        {
            if let phone = CommonUtils.shared().getDataFromSecretUserDefault(key: "\(UserDefaultKey.CUSTOMER_PHONE)_\(custID)") as? String, !phone.isEmpty
            {
                return phone
            }
        }
        
        return nil
    }
    
    private func setEmail(custID: String, email: String?) {
        if let email = email {
            CommonUtils.shared().saveData(value: email, key: "\(UserDefaultKey.CUSTOMER_EMAIL)_\(custID)")
        }
    }
    
    func getEmail() -> String? {
        if let custID = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.CUSTOMER_ID) as? String, !custID.isEmpty
        {
            if let email = CommonUtils.shared().getDataFromSecretUserDefault(key: "\(UserDefaultKey.CUSTOMER_EMAIL)_\(custID)") as? String, !email.isEmpty
            {
                return email
            }
        }
        
        return nil
    }
    
    func setMPINStatus(status: Bool) {
        if let custID = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.CUSTOMER_ID) as? String, !custID.isEmpty
        {
            CommonUtils.shared().saveData(value: status, key: "\(UserDefaultKey.CUSTOMER_MPIN_STATUS)_\(custID)")
        }
    }
    
    func getMPINStatus() -> Bool {
        if let custID = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.CUSTOMER_ID) as? String, !custID.isEmpty
        {
            if let mPinStatus = CommonUtils.shared().getDataFromSecretUserDefault(key: "\(UserDefaultKey.CUSTOMER_MPIN_STATUS)_\(custID)") as? Bool, mPinStatus == true {
                return true
            }
        }
        
        return false
    }
    
    //SA-2368
    func setPinCode(pin: String?) {
        self.pinCode = pin
    }
    
    func setProductID(id: Int?) {
        self.productID = id
    }
    
    func setIsLoggedIn(status: Bool) {
        self.isLoggedIn = status
    }
    
    func setNewVirCardPopupAfterLogin(status: Bool) {
        self.showNewVirCardPopupAfterLogin = status
    }
    
    func setOfferEligible(status: Bool) {
        self.loginDataModel?.offer_eligible = status
    }
    
    func setTouchIDStatus(status: Bool) {
        if let custID = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.CUSTOMER_ID) as? String, !custID.isEmpty
        {
            CommonUtils.shared().saveData(value: status, key: "\(UserDefaultKey.CUSTOMER_TOUCHID_STATUS)_\(custID)")
        }
    }
    
    func getTouchIDStatus() -> Bool {
        if let custID = CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.CUSTOMER_ID) as? String, !custID.isEmpty
        {
            if let status = CommonUtils.shared().getDataFromSecretUserDefault(key: "\(UserDefaultKey.CUSTOMER_TOUCHID_STATUS)_\(custID)") as? Bool, status == true {
                return true
            }
        }
        
        return false
    }
    
    func setDeepLinkInfo(deepLinkInfo: DeepLinkInfo? = nil) {
        self.deepLinkInfo = deepLinkInfo
    }

    func setAPNSNotificationInfo(notificationInfo: APNSNotificationInfo? = nil) {
        self.apnsInfo = notificationInfo
    }
    
    func isSupplementaryCardUser() -> Bool {
        if let product = StoredData.shared().loginDataModel?.product_code, product.lowercased().contains("sup_card") {
            return true
        }
        
        return false
    }
    
    func isSelfFundingUser() -> Bool {
        if StoredData.shared().loginDataModel?.landing_page == LandingPage.BASIC_REJECT {
            return true
        }
        
        if let isSelf = StoredData.shared().loginDataModel?.is_self, isSelf.get() == "1", StoredData.shared().loginDataModel?.landing_page == LandingPage.SELF_FUND_DashBoard {
            return true
        }
        
        return false
    }
    
    func isElv8User() -> Bool {
        if StoredData.shared().loginDataModel?.landing_page == LandingPage.ELV8_DashBoard {
            return true
        }
        
        if let isElevate = StoredData.shared().loginDataModel?.is_elevate, isElevate == true, StoredData.shared().loginDataModel?.landing_page == LandingPage.DASHBOARD {
            return true
        }
        
        return false
    }
    
    func isCreditBuilderUser() -> Bool {
        if StoredData.shared().loginDataModel?.landing_page == LandingPage.CB_PAY_NOW || StoredData.shared().loginDataModel?.landing_page == LandingPage.CB_SCORE {
            return true
        }
        
        return false
    }

    func hasCard(vendorType: VendorType, cardType: CardType) -> Bool {
        
        if let cardData = self.cardDataModel
        {
            if vendorType == .NEW {
                if let cards = cardData.new_vendor?.cards, !cards.isEmpty, let card = cards.filter({ $0.card_type == cardType.rawValue }).first, let cardNumber = card.card_no, !cardNumber.isEmpty
                {
                    return true
                }
            }
            else if vendorType == .OLD {
                if cardType == .Physical, let card = cardData.cards?.physical, let cardNumber = card.card_no, !cardNumber.isEmpty {
                    return true
                }
                else if cardType == .Virtual, let card = cardData.cards?.virtual, let cardNumber = card.card_no, !cardNumber.isEmpty {
                    return true
                }
            }
            else if vendorType == .NEW_OLD {
                if hasCard(vendorType: .NEW, cardType: cardType) {
                    return true
                }
                else if hasCard(vendorType: .OLD, cardType: cardType) {
                    return true
                }
            }
        }
        
        return false
    }
    
    func hasStashFinCard() -> Bool {
        if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) || StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) {
            return true
        }
        else {
            if StoredData.shared().loginDataModel?.is_card_enabled == true {
                CommonAlert.shared().showAlert(message: "No Stashfin Card Found. Apply for Stashfin Card", okTitle: "Ok", okAction: { (action) in
                    
                    if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_CARDS) {
                        menuVC.tableCellTapAction(index: index)
                    }
                })
            }
            return false
        }
    }
    
    //this add funds button will be enable if card is assigned and registered, else it will be visible as disable and redirection will be also disable.
    func isCardAssignedAndRegisteredForSelfFunding() -> Bool {
        if (StoredData.shared().hasCard(vendorType: .NEW_OLD, cardType: .Virtual) && StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Virtual)) || (StoredData.shared().hasCard(vendorType: .NEW_OLD, cardType: .Physical) && StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Physical)) {
            return true
        }
        return false
    }
    
    func checkLOCAvailable() -> Bool {
        if let model = StoredData.shared().locDataModel {
            if model.can_reload_card == false {
                CommonAlert.shared().showAlert(message: model.loc_error ?? "Please contact customer care")
                return false
            }
        }
        return true
    }
    
    func isCardRegistered(vendorType: VendorType, cardType: CardType) -> Bool {
        
        if let cardData = self.cardDataModel
        {
            if vendorType == .NEW {
                if let cards = cardData.new_vendor?.cards, !cards.isEmpty, let card = cards.filter({ $0.card_type == cardType.rawValue }).first, card.registered?.get() == "1"
                {
                    return true
                }
            }
            else if vendorType == .OLD {
                if cardType == .Physical, let card = cardData.cards?.physical, card.registered == true {
                    return true
                }
                else if cardType == .Virtual, let card = cardData.cards?.virtual, card.registered == true {
                    return true
                }
            }
            else if vendorType == .NEW_OLD {
                if hasCard(vendorType: .NEW, cardType: cardType) {
                    if isCardRegistered(vendorType: .NEW, cardType: cardType) {
                        return true
                    }
                }
                else {
                    if isCardRegistered(vendorType: .OLD, cardType: cardType) {
                        return true
                    }
                }
            }
        }
        
        return false
    }
    
    func isCardOTPVerified(vendorType: VendorType, cardType: CardType) -> Bool {
        
        if let cardData = self.cardDataModel
        {
            if vendorType == .NEW {
                if let cards = cardData.new_vendor?.cards, !cards.isEmpty, let card = cards.filter({ $0.card_type == cardType.rawValue }).first, card.otp_verified?.get() == "1"
                {
                    return true
                }
            }
            else if vendorType == .OLD {
                if cardType == .Physical, let card = cardData.cards?.physical, card.otp_verified == true {
                    return true
                }
                else if cardType == .Virtual, let card = cardData.cards?.virtual, card.otp_verified == true {
                    return true
                }
            }
            else if vendorType == .NEW_OLD {
                if hasCard(vendorType: .NEW, cardType: cardType) {
                    if isCardOTPVerified(vendorType: .NEW, cardType: cardType) {
                        return true
                    }
                }
                else {
                    if isCardOTPVerified(vendorType: .OLD, cardType: cardType) {
                        return true
                    }
                }
            }
        }
        
        return false
    }
    
    func isCardBlocked(cardType: CardType) -> Bool {
        
        if let cardData = self.cardDataModel
        {
            if cardType == .Physical, let card = cardData.cards?.physical, let lockStatus = card.lockStatus?.uppercased()
            {
                if lockStatus == "L" || lockStatus == "B" || lockStatus == "BL" {
                    return true
                }
            }
            else if cardType == .Virtual, let card = cardData.cards?.virtual, let lockStatus = card.lockStatus?.uppercased()
            {
                if lockStatus == "L" || lockStatus == "B" || lockStatus == "BL" {
                    return true
                }
            }
        }
        
        return false
    }
    
    func isCardUnlocked(vendorType: VendorType, cardType: CardType) -> Bool {
        
        if let cardData = self.cardDataModel
        {
            if vendorType == .NEW {
                if hasCard(vendorType: vendorType, cardType: cardType) {
                    return true
                }
            }
            else if vendorType == .OLD {
                if cardType == .Physical, let card = cardData.cards?.physical, card.lockStatus?.uppercased() == "UL" {
                    return true
                }
                else if cardType == .Virtual, let card = cardData.cards?.virtual, card.lockStatus?.uppercased() == "UL" {
                    return true
                }
            }
            else if vendorType == .NEW_OLD {
                if hasCard(vendorType: .NEW, cardType: cardType) {
                    return true
                }
                else {
                    if isCardUnlocked(vendorType: .OLD, cardType: cardType) {
                        return true
                    }
                }
            }
        }
        
        return false
    }
    
    func setLOCData(model: LoanModel.LOCModel?) {
        self.locDataModel = model
        setBalanceOnCard(balance: model?.balance_on_card)
    }
    
    func setCardData(model: LoanModel.CardModel?) {
        self.cardDataModel = model
        setBalanceOnCard(balance: model?.balance_details?.available)
    }
    
    func setElv8HomeDashboardData(model: Elv8ModelClasses.Elv8HomeModel?) {
        self.elv8DataModel = model
    }
    
    func updateCardStatus(status: Bool, cardType: CardType) {
        switch cardType {
        case .Virtual:
            self.cardDataModel?.cards?.virtual?.lockStatus = status ? "L" : "UL"
        case .Physical:
            self.cardDataModel?.cards?.physical?.lockStatus = status ? "L" : "UL"
        default:
            break
        }
    }
    
    func getShippingDetails(vendorType: VendorType) -> LoanModel.CardModel.ShippingDetails? {
        if let cardData = self.cardDataModel
        {
            if vendorType == .NEW {
                return cardData.new_vendor?.shipping_details
            }
            else if vendorType == .OLD {
                return cardData.shipping_details
            }
            else if vendorType == .NEW_OLD {
                if hasCard(vendorType: .NEW, cardType: .Physical) {
                    if let shipDetails = getShippingDetails(vendorType: .NEW) {
                        return shipDetails
                    }
                }
                else {
                    if let shipDetails = getShippingDetails(vendorType: .OLD) {
                        return shipDetails
                    }
                }
            }
        }
        
        return nil
    }
    
    func getRespectiveCardImage(cardType: CardType) -> UIImage {
        if cardType == .Supplementary {
            return UIImage(named: "supplementary_card")!
        }
        else if cardType == .Army {
            return UIImage(named: "army_card")!
        }
        else if (!StoredData.shared().isCardBlocked(cardType: .Physical) && cardType == .Physical && StoredData.shared().cardDataModel?.cards?.physical?.vendor_code?.contains("matchmove_federal") ?? true) || (!StoredData.shared().isCardBlocked(cardType: .Virtual) && cardType == .Virtual && StoredData.shared().cardDataModel?.cards?.virtual?.vendor_code?.contains("matchmove_federal") ?? true) {
#if SENTINEL
            return UIImage(named: "card_red")!
#elseif STASHFIN
            return UIImage(named: "card_blue")!
#endif
        }
        else {
#if SENTINEL
            return UIImage(named: "card_red")!
#elseif STASHFIN
            return UIImage(named: "card_gray")!
#endif
        }
    }
    
    func dateDropDownArray() -> [DropDown]{
        var arr = [DropDown]()
        arr.append(DropDown(code: "1", name: "1"))
        arr.append(DropDown(code: "2", name: "2"))
        arr.append(DropDown(code: "3", name: "3"))
        arr.append(DropDown(code: "4", name: "4"))
        arr.append(DropDown(code: "5", name: "5"))
        arr.append(DropDown(code: "6", name: "6"))
        arr.append(DropDown(code: "7", name: "7"))
        arr.append(DropDown(code: "8", name: "8"))
        arr.append(DropDown(code: "9", name: "9"))
        arr.append(DropDown(code: "10", name: "10"))
        arr.append(DropDown(code: "11", name: "11"))
        arr.append(DropDown(code: "12", name: "12"))
        arr.append(DropDown(code: "13", name: "13"))
        arr.append(DropDown(code: "14", name: "14"))
        arr.append(DropDown(code: "15", name: "15"))
        arr.append(DropDown(code: "16", name: "16"))
        arr.append(DropDown(code: "17", name: "17"))
        arr.append(DropDown(code: "18", name: "18"))
        arr.append(DropDown(code: "19", name: "19"))
        arr.append(DropDown(code: "20", name: "20"))
        arr.append(DropDown(code: "21", name: "21"))
        arr.append(DropDown(code: "22", name: "22"))
        arr.append(DropDown(code: "23", name: "23"))
        arr.append(DropDown(code: "24", name: "24"))
        arr.append(DropDown(code: "25", name: "25"))
        arr.append(DropDown(code: "26", name: "26"))
        arr.append(DropDown(code: "27", name: "27"))
        arr.append(DropDown(code: "28", name: "28"))
        arr.append(DropDown(code: "29", name: "29"))
        arr.append(DropDown(code: "30", name: "30"))
        arr.append(DropDown(code: "31", name: "31"))
        return arr
    }
    
    func genderDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "m", name: "Male"))
        arr.append(DropDown(code: "f", name: "Female"))
        return arr
    }
    
    func employmentDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "Salaried", name: "Salaried"))
        arr.append(DropDown(code: "Self Employed", name: "Self Employed"))
        return arr
    }
    
    func modeOfIncomeDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "BANK", name: "In Bank"))
        arr.append(DropDown(code: "CHEQUE", name: "By Cheque"))
        arr.append(DropDown(code: "CASH", name: "In Cash"))
        return arr
    }
    
    func OVDIDDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "1", name: "Aadhaar Card"))
        arr.append(DropDown(code: "2", name: "Driving Licence"))
        arr.append(DropDown(code: "3", name: "Passport"))
        arr.append(DropDown(code: "4", name: "Voter ID"))
        return arr
    }
    
    func relationshipDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        
#if SENTINEL
        arr.append(DropDown(code: "Spouse", name: "Spouse"))
        arr.append(DropDown(code: "Parent", name: "Parent"))

#elseif STASHFIN
        arr.append(DropDown(code: "Spouse", name: "Spouse"))
        arr.append(DropDown(code: "Sibling", name: "Sibling"))
        arr.append(DropDown(code: "Parent", name: "Parent"))
        arr.append(DropDown(code: "Child", name: "Child"))
#endif
        
        return arr
    }
    
    func relationship2DropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        
#if SENTINEL
        arr.append(DropDown(code: "Friend", name: "Friend"))
        arr.append(DropDown(code: "Colleague", name: "Colleague"))

#elseif STASHFIN
        arr.append(DropDown(code: "Friend", name: "Friend"))
        arr.append(DropDown(code: "Spouse", name: "Spouse"))
        arr.append(DropDown(code: "Sibling", name: "Sibling"))
        arr.append(DropDown(code: "Parent", name: "Parent"))
        arr.append(DropDown(code: "Child", name: "Child"))
#endif

        return arr
    }
    
    func maritalStatusDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "M", name: "Married"))
        arr.append(DropDown(code: "U", name: "Unmarried"))
        return arr
    }
    
    func residenceTypeDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "SELF", name: "Self Owned"))
        arr.append(DropDown(code: "OBF", name: "Owned By Family"))
        arr.append(DropDown(code: "RBF", name: "Rented with Family"))
        arr.append(DropDown(code: "RBFRI", name: "Rented with Friends"))
        return arr
    }
    
    func experienceDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        for i in 0...30 {
            arr.append(DropDown(code: "\(i)", name: "\(i)"))
        }
        return arr
    }
    
    func turnoverDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "1L-10L", name: "1 Lakh - 10 Lakh"))
        arr.append(DropDown(code: "10L-25L", name: "10 Lakh - 25 Lakh"))
        arr.append(DropDown(code: "25L-50L", name: "25 Lakh - 50 Lakh"))
        arr.append(DropDown(code: "50L-1C", name: "50 Lakh - 1 Cr"))
        arr.append(DropDown(code: "1C - ", name: "1 Cr and above"))
        return arr
    }
    
    func numberOfEmployeeDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "0-5", name: "0 - 5"))
        arr.append(DropDown(code: "5-10", name: "5 - 10"))
        arr.append(DropDown(code: "10-20", name: "10 - 20"))
        arr.append(DropDown(code: ">20", name: ">20"))
        return arr
    }
    
    func addressOptionsDropDownArray() -> [DropDown] {
        
        var arr = [DropDown]()
        arr.append(DropDown(code: "Select Document", name: "Select Document"))
        arr.append(DropDown(code: "Electricity Bill", name: "Electricity Bill"))
        arr.append(DropDown(code: "Piped Gas Bill", name: "Piped Gas Bill"))
        arr.append(DropDown(code: "LPG Delivery Receipt", name: "LPG Delivery Receipt"))
        arr.append(DropDown(code: "Landline Bill", name: "Landline Bill"))
        arr.append(DropDown(code: "Wired broadband", name: "Wired broadband"))
        arr.append(DropDown(code: "Water Bill", name: "Water Bill"))
        arr.append(DropDown(code: "Rent Agreement", name: "Rent Agreement"))
        arr.append(DropDown(code: "Aadhaar Card Front", name: "Aadhaar Card Front"))
        arr.append(DropDown(code: "Driving Licence Front", name: "Driving Licence Front"))
        arr.append(DropDown(code: "Passport Front", name: "Passport Front"))
        arr.append(DropDown(code: "Voter ID Front", name: "Voter ID Front"))
        return arr
    }
    
    func utilityBillDropDownArray() -> [DropDown] {
        
        var arr = [DropDown]()
        arr.append(DropDown(code: "Select Document", name: "Select Document"))
        arr.append(DropDown(id: "1", code: "Electricity Bill", name: "Electricity Bill"))
        arr.append(DropDown(id: "2", code: "Piped Gas Bill", name: "Piped Gas Bill"))
        arr.append(DropDown(id: "3", code: "LPG Delivery Receipt", name: "LPG Delivery Receipt"))
        arr.append(DropDown(id: "0", code: "Landline Bill", name: "Landline Bill"))
        arr.append(DropDown(id: "0", code: "Wired broadband", name: "Wired broadband"))
        arr.append(DropDown(id: "0", code: "Water Bill", name: "Water Bill"))
        arr.append(DropDown(id: "0", code: "Society Maintenance Bill", name: "Society Maintenance Bill"))
        
        return arr
    }
    
    func bankingProofDropDownArray() -> [DropDown] {
        
        var arr = [DropDown]()
        arr.append(DropDown(code: "Select Document", name: "Select Document"))
        arr.append(DropDown(id: "1", code: "Passbook", name: "Passbook"))
        arr.append(DropDown(id: "2", code: "Cheque", name: "Cheque"))
        arr.append(DropDown(id: "3", code: "Bank Statement", name: "Bank Statement"))
        
        return arr
    }
    
    func businessSinceDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        if let currentYear = Int(Date().year) {
            for i in 1998 ... currentYear {
                arr.append(DropDown(code: "\(i)", name: "\(i)"))
            }
        }
        return arr
    }
    
    func ownerTypeDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "OWN", name: "Owned"))
        arr.append(DropDown(code: "RENT", name: "Rented"))
        return arr
    }
    
    func typeOfBusinessDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "Service", name: "Service"))
        arr.append(DropDown(code: "Financial Service", name: "Financial Service"))
        arr.append(DropDown(code: "Banking", name: "Banking"))
        arr.append(DropDown(code: "Retails store stand alone", name: "Retails store stand alone"))
        arr.append(DropDown(code: "Retails store stand Market", name: "Retails store stand Market"))
        arr.append(DropDown(code: "Retails store stand Mall", name: "Retails store stand Mall"))
        arr.append(DropDown(code: "Retails store Online", name: "Retails store Online"))
        arr.append(DropDown(code: "Outsourcing company", name: "Outsourcing company"))
        arr.append(DropDown(code: "Import/Export business", name: "Import/Export business"))
        arr.append(DropDown(code: "Wholesale consumer product", name: "Wholesale consumer product"))
        arr.append(DropDown(code: "Wholesale commodity", name: "Wholesale commodity"))
        arr.append(DropDown(code: "Manufacturing", name: "Manufacturing"))
        arr.append(DropDown(code: "Catering", name: "Catering"))
        arr.append(DropDown(code: "Freelancing", name: "Freelancing"))
        arr.append(DropDown(code: "Handyman Services", name: "Handyman Services"))
        arr.append(DropDown(code: "Education", name: "Education"))
        arr.append(DropDown(code: "Legal Consulting", name: "Legal Consulting"))
        arr.append(DropDown(code: "Consulting Other", name: "Consulting Other"))
        arr.append(DropDown(code: "Medical Practicing", name: "Medical Practicing"))
        arr.append(DropDown(code: "Transport Company", name: "Transport Company"))
        arr.append(DropDown(code: "Restaurant & Cafe", name: "Restaurant & Cafe"))
        
        
        return arr
    }
    
    func monthDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "January", name: "January"))
        arr.append(DropDown(code: "February", name: "February"))
        arr.append(DropDown(code: "March", name: "March"))
        arr.append(DropDown(code: "April", name: "April"))
        arr.append(DropDown(code: "May", name: "May"))
        arr.append(DropDown(code: "June", name: "June"))
        arr.append(DropDown(code: "July", name: "July"))
        arr.append(DropDown(code: "August", name: "August"))
        arr.append(DropDown(code: "September", name: "September"))
        arr.append(DropDown(code: "October", name: "October"))
        arr.append(DropDown(code: "November", name: "November"))
        arr.append(DropDown(code: "December", name: "December"))
        return arr
    }
    
    func yearDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        if let currentYear = Int(Date().year) {
            for i in 1980 ... currentYear {
                arr.append(DropDown(code: "\(i)", name: "\(i)"))
            }
        }
        return arr.reversed()
    }
    
    func timeSlotDropDownArray() -> [DropDown] {
        var arr = [DropDown]()
        arr.append(DropDown(code: "10", name: "10 AM-1 PM"))
        arr.append(DropDown(code: "13", name: "1 PM-4 PM"))
        arr.append(DropDown(code: "16", name: "4 PM-7 PM"))
        return arr
    }
    
    func getRandomColor(index: Int) -> UIColor {
        
        let colorArray = [UIColor(red: 165.0/255.0, green: 32.0/255.0, blue: 37.0/255.0, alpha: 1.0),
                          UIColor(red: 176.0/255.0, green: 0.0/255.0, blue: 242.0/255.0, alpha: 1.0),
                          UIColor(red: 255.0/255.0, green: 214.0/255.0, blue: 0.0/255.0, alpha: 1.0),
                          UIColor(red: 249.0/255.0, green: 0.0/255.0, blue: 106.0/255.0, alpha: 1.0),
                          UIColor(red: 98.0/255.0, green: 116.0/255.0, blue: 226.0/255.0, alpha: 1.0),
                          UIColor(red: 56.0/255.0, green: 190.0/255.0, blue: 85.0/255.0, alpha: 1.0),
                          UIColor(red: 249.0/255.0, green: 166.0/255.0, blue: 78.0/255.0, alpha: 1.0),
                          UIColor(red: 144.0/255.0, green: 229.0/255.0, blue: 255.0/255.0, alpha: 1.0)]
        
        return colorArray[index % colorArray.count]
    }
}
