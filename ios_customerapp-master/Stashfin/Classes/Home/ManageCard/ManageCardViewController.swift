//
//  ManageCardViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 30/01/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class ManageCardViewController: UIViewController {
    
    @IBOutlet weak var swictView1 :  CustomSwitchView!
    @IBOutlet weak var swictView2 :  CustomSwitchView!
    @IBOutlet weak var swictView3 :  CustomSwitchView!
    @IBOutlet weak var swictView4 :  CustomSwitchView!
    @IBOutlet weak var swictView5 :  CustomSwitchView!
    @IBOutlet weak var swictView6 :  CustomSwitchView!
    @IBOutlet weak var arrowView1 :  CustomArrowView!
    @IBOutlet weak var arrowView2 :  CustomArrowView!
    @IBOutlet weak var arrowView3 :  CustomArrowView!
    
    private var TAG_P_CARD = 1001
    private var TAG_V_CARD = 1002
    private var TAG_POS  = 1003
    private var TAG_ATM  = 1004
    private var TAG_ONLINE_T  = 1005
    private var TAG_TAP_ON_PAY  = 1006
    private var TAG_CHANGE_PIN  = 1007
    private var TAG_CARD_BLOCK  = 1008
    private var TAG_CARD_STATEMENT  = 1009
    
    var params = [String : Any]()
    
    override func viewDidLoad() {
        Webservices.shared().getCardDetailsFromServer(showLoader: true) { [weak self] isSuccess in
            self?.doInitialConfigurations()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.MANAGE_CARD.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Manage Card")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func doInitialConfigurations(){
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        swictView3.setProperties(title: "Point Of Sales Transactions", imageName: "pos", switchIsSelected: StoredData.shared().cardDataModel?.card_details?.pos_allowed ?? "0", delegate: self, tag: TAG_POS)
        
        swictView5.setProperties(title: "Online Transaction", imageName: "onlineTransaction", switchIsSelected: StoredData.shared().cardDataModel?.card_details?.ecom_allowed ?? "0", delegate: self, tag: TAG_ONLINE_T)
        
        if (StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical) && !(StoredData.shared().cardDataModel?.cards?.physical?.lockStatus?.uppercased() == "BL" || (StoredData.shared().cardDataModel?.cards?.physical?.lockStatus?.uppercased() == "B"))){
            
            swictView1.setProperties(title: "Lock Physical Card", imageName: "lock_physical_card", switchIsSelected: StoredData.shared().cardDataModel?.cards?.physical?.lockStatus?.uppercased() == "L" ? "1" : "0", delegate: self, tag: TAG_P_CARD)
            
            swictView4.setProperties(title: "ATM Transactions", imageName: "atm-2", switchIsSelected: StoredData.shared().cardDataModel?.card_details?.atm_allowed ?? "0", delegate: self, tag : TAG_ATM)
            
            swictView6.setProperties(title: "Tap To Pay", imageName: "tapPay" , switchIsSelected: StoredData.shared().cardDataModel?.card_details?.contactless_allowed ?? "0", delegate: self, tag : TAG_TAP_ON_PAY)
        }
        else {
            swictView1.isHidden = true
            swictView4.isHidden = true
            swictView6.isHidden = true
        }
        
        
        if (StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual) && !(StoredData.shared().cardDataModel?.cards?.virtual?.lockStatus?.uppercased() == "BL" || (StoredData.shared().cardDataModel?.cards?.virtual?.lockStatus?.uppercased() == "B"))){
            
            swictView2.setProperties(title: "Lock Online Card", imageName: "lock_online_card", switchIsSelected: StoredData.shared().cardDataModel?.cards?.virtual?.lockStatus?.uppercased() == "L" ? "1" : "0", delegate: self, tag: TAG_V_CARD)
        }
        else {
            swictView2.isHidden = true
        }
        
        
        if StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical) {
            arrowView1.setProperties(title: "Change Card PIN", delegate: self, imageName: "changePin" , tagValue : TAG_CHANGE_PIN)
            arrowView2.setProperties(title: "Block Card Permanently", delegate: self, imageName: "block_card" , tagValue : TAG_CARD_BLOCK)
        }
        else {
            arrowView1.isHidden = true
            arrowView2.isHidden = true
        }
        
        if (StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Physical)) || (StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) && StoredData.shared().isCardRegistered(vendorType: .OLD, cardType: .Virtual)) {
            arrowView3.setProperties(title: "Card Statement", delegate: self, imageName: "cardStatement-1" , tagValue : TAG_CARD_STATEMENT)
        }
        else {
            arrowView3.isHidden = true
        }
    }
    
    private func callSaveManageCardData(params : [String : Any] , tagValue : Int ){
        
        let params = ["mode" : "changeCardTransactionPolicy"]
        
        Webservices.shared().callSaveManageCardStates(showLoader: true, params: params , tagValue: tagValue) { [weak self]  isSuccess , tagValue   in
            guard let `self` = self else { return }
            if isSuccess {
                if tagValue == self.TAG_P_CARD {
                    self.swictView1.switchView.isOn = !self.swictView1.switchView.isOn
                    StoredData.shared().updateCardStatus(status: self.swictView1.switchView.isOn, cardType: .Physical)
                }
                if tagValue == self.TAG_V_CARD {
                    self.swictView2.switchView.isOn = !self.swictView2.switchView.isOn
                    StoredData.shared().updateCardStatus(status: self.swictView2.switchView.isOn, cardType: .Virtual)
                }
                if tagValue == self.TAG_POS {
                    self.swictView3.switchView.isOn = !self.swictView3.switchView.isOn
                }
                if tagValue == self.TAG_ATM {
                    self.swictView4.switchView.isOn = !self.swictView4.switchView.isOn
                }
                if tagValue == self.TAG_ONLINE_T {
                    self.swictView5.switchView.isOn = !self.swictView5.switchView.isOn
                }
                if tagValue == self.TAG_TAP_ON_PAY {
                    self.swictView6.switchView.isOn = !self.swictView6.switchView.isOn
                }
            }
        }
    }
}


extension ManageCardViewController : CustomArrowViewDelegate {
    func didTapOnArrow(tagValue: Int) {
        if tagValue == TAG_CHANGE_PIN {
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "CardPinVC", storyboardName: Storyboard.HOME)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
        else if tagValue == TAG_CARD_BLOCK {
            if let paymentStatus = StoredData.shared().cardDataModel?.payment_status?.lowercased(), StoredData.shared().isCardBlocked(cardType: .Physical) && (paymentStatus == "no request found" || paymentStatus == "failed") {
                
                //redirect to block card thank you screen
                let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "CardBlockedVC", storyboardName: Storyboard.HOME)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
            else if let paymentStatus = StoredData.shared().cardDataModel?.payment_status?.lowercased(), StoredData.shared().isCardBlocked(cardType: .Physical) && (paymentStatus == "paid" || paymentStatus == "processing") {
                
                //redirect to payment status screen
                let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "PaymentStatusVC", storyboardName: Storyboard.HOME)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
            else if let paymentStatus = StoredData.shared().cardDataModel?.payment_status?.lowercased(), (paymentStatus == "no request found" && !StoredData.shared().isCardOTPVerified(vendorType: .OLD, cardType: .Physical) && StoredData.shared().isCardUnlocked(vendorType: .OLD, cardType: .Physical)) {
                
                if let status = StoredData.shared().getShippingDetails(vendorType: .OLD)?.courier_status?.lowercased(), (status == "preparing For dispatch" || status == "dispatched") {
                    //redirect to payment status screen
                    let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "PaymentStatusVC", storyboardName: Storyboard.HOME)
                    CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                }
                else {
                    //Block Card Screen
                    let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "BlockCardVC", storyboardName: Storyboard.HOME)
                    CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                }
            }
            else if StoredData.shared().isCardUnlocked(vendorType: .OLD, cardType: .Physical) {
                
                //Block Card Screen
                let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "BlockCardVC", storyboardName: Storyboard.HOME)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
        else if tagValue == TAG_CARD_STATEMENT {
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "RequestCardStatementVC", storyboardName: Storyboard.HOME)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}


extension ManageCardViewController : CustomSwitchViewDelegate {
    func didTapOnSwitch(switchButton: UISwitch, tagValue: Int) {
        params.removeAll()
        if tagValue == TAG_P_CARD {
            params["lock_card_p"] = swictView1.getStateOfSwictButton() ? "L" : "UL"
            callSaveManageCardData(params : params, tagValue: tagValue)
        }
        else if tagValue == TAG_V_CARD {
            params["lock_card_v"] = swictView2.getStateOfSwictButton() ? "L" : "UL"
            callSaveManageCardData(params : params , tagValue: tagValue)
        }
        else if tagValue == TAG_POS {
            params["point_sale_transactions"] = swictView3.getStateOfSwictButton() ? "1" : "0"
            callSaveManageCardData(params : params, tagValue: tagValue)
        }
        else if tagValue == TAG_ATM {
            params["atm_transactions"] = swictView4.getStateOfSwictButton() ? "1" : "0"
            callSaveManageCardData(params : params , tagValue: tagValue)
        }
        else if tagValue == TAG_ONLINE_T {
            params["online_transactions"] = swictView5.getStateOfSwictButton() ? "1" : "0"
            callSaveManageCardData(params : params , tagValue: tagValue)
        }
        else if tagValue == TAG_TAP_ON_PAY {
            params["tap_to_pay"] = swictView6.getStateOfSwictButton() ? "1" : "0"
            callSaveManageCardData(params : params , tagValue : tagValue)
        }
    }
}


