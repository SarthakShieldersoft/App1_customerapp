//
//  HeaderHomeView.swift
//  Stashfin
//
//  Created by Mac on 19/02/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit
import Flutter

protocol HeaderHomeViewDelegate
{
    func filterAction(listItem:ListModel)
}

class HeaderHomeView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var rightMenuButton: UIButton!
    @IBOutlet weak var callButton: UIButton!
    @IBOutlet weak var notificationButton: UIButton!
    @IBOutlet weak var referButton: UIButton!
    
    
    private var showSnoozeOption = false
    private var showCallOption   = false
    
    private let all                     = 0
    private let referral                = 1
    private let spinTheWheel            = 2
    private let onlineTransactions      = 3
    private let emiPayment              = 4
    
    private let NOTIFICATION_ID         = 1002
    private let MUTE_NOTIFICATION_ID    = 1003
    private let SNOOZE_EMI_ID           = 1004
    private let PRIVACY_POLICY          = 1005
    private let NFC_ID                  = 1006
    private let GRIEVANCE               = 1007
    private let PARTNER                 = 1008

    private var isFromLoyality          = false
    private var delegate: HeaderHomeViewDelegate?
    private var textPopupView: CustomPopupView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("HeaderHomeView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties() {
        
        backButton.isHidden = true
        menuButton.isHidden = true
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        
        callButton.isHidden = true
        notificationButton.isHidden = true
        referButton.isHidden = true
        rightMenuButton.isHidden = true
    }
    
    func setTitleWith(line1: String? = nil, showBack: Bool = false, showMenu: Bool = true, showRightMenu: Bool = true, showSnoozeOption: Bool = false, showNotificationIcon: Bool = true, showReferIcon: Bool = true, isTransparentHeader: Bool = false, isFromLoyality: Bool = false, showCallButton: Bool = false, delegate: HeaderHomeViewDelegate? = nil) {
        
        self.isHidden = false
        titleLabel.isHidden = false
        backButton.isHidden = !showBack
        menuButton.isHidden = !showMenu
        callButton.isHidden = !showCallButton
        notificationButton.isHidden = !(showNotificationIcon && callButton.isHidden)
        
#if STASHFIN
        referButton.isHidden = !(showReferIcon && StoredData.shared().loginDataModel?.refer_eligible == true)
#elseif SENTINEL
        referButton.isHidden = true
#endif
        
        rightMenuButton.isHidden = !showRightMenu

        self.delegate = delegate
        self.showSnoozeOption = showSnoozeOption
        self.showCallOption = showCallButton
        self.isFromLoyality = isFromLoyality

        if let line1 = line1 {
            titleLabel.text = line1
        }
        else {
            titleLabel.text = ""
        }
        
        bgView.backgroundColor = isTransparentHeader ? .clear : .white
        backButton.setImage(UIImage(named: "arrow_2"), for: .normal)
        rightMenuButton.setImage(UIImage(named: "three_dots_gray"), for: .normal)
        notificationButton.setImage(UIImage(named: "notification"), for: .normal)
        titleLabel.textColor = .black

        CommonHandler.shared().setStatusBarHeader(color: .white)
    }
    
    func applyDarkRedTheme() {
        bgView.backgroundColor = Color.DARK_RED
        backButton.setImage(UIImage(named: "back_arrow"), for: .normal)
        rightMenuButton.setImage(UIImage(named: "three_dots_white"), for: .normal)
        notificationButton.setImage(UIImage(named: "notificationwhite"), for: .normal)
        titleLabel.textColor = .white
        CommonHandler.shared().setStatusBarHeader()
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        CommonHandler.shared().currentNavController.popViewController(animated: true)
    }
    
    @IBAction func menuButtonAction(_ sender: Any) {
        CommonHandler.shared().homeNavController.presentLeftMenuViewController(sender)
    }
    
    @IBAction func notificationButtonAction(_ sender: Any) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "NotificationVC", storyboardName: Storyboard.HOME), animated: true)
    }
    
    @IBAction func referButtonAction(_ sender: Any) {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "RewardsClubDashBoardVC", storyboardName: Storyboard.MYREFERRALS)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
    
    @IBAction func callButtonAction(_ sender: Any) {
        self.textPopupView = .fromNib()
        self.textPopupView.setLayout(width: CommonHandler.shared().homeNavController.view.frame.width , height: CommonHandler.shared().homeNavController.view.frame.height)
        self.textPopupView.setProperties(title: "Contact Us", message: StoredData.shared().mobileNumberStashFin ?? "" , delegate: self, showCloseButton: true, showHeaderImage: false,showNextButton: true, nextButtonTitle: "Ok", enableNextButton: true, enableDismissOnTouch: true, tag: 1000)
        textPopupView.descTextView.centerText()
        CommonHandler.shared().homeNavController.view.addSubview(textPopupView)
        self.textPopupView.showPopup()
    }
    
    
    @IBAction func rightMenuButtonAction(_ sender: UIButton) {
        var  menuOptionArray = [ListModel]()

        if isFromLoyality == true {
            menuOptionArray.append(ListModel(title: "All", icon: nil, itemID: all))
            menuOptionArray.append(ListModel(title: "Referral", icon: nil, itemID: referral))
            menuOptionArray.append(ListModel(title: "Spin the Wheel", icon: nil, itemID: spinTheWheel))
            menuOptionArray.append(ListModel(title: "Online Transactions", icon: nil, itemID: onlineTransactions))
            menuOptionArray.append(ListModel(title: "Emi Payment", icon: nil, itemID: emiPayment))
        }
        else {
            menuOptionArray = [ListModel(title: StoredData.shared().getMuteNotificationStatus().title, icon: "menu_mute_notification", itemID: MUTE_NOTIFICATION_ID)]
            
            if showCallOption {
                menuOptionArray = [ListModel(title: "Notification" , icon: "notification", itemID: NOTIFICATION_ID)]
            }
            
            if let snooze = StoredData.shared().loginDataModel?.snooze_my_emi, snooze.get() == "1", self.showSnoozeOption {
                menuOptionArray.append(ListModel(title: "Snooze My EMI", icon: "menu_snooze_icon", itemID: SNOOZE_EMI_ID))
            }
            
            menuOptionArray.append(ListModel(title: "Privacy Policy", icon: "cardStatement_gray", itemID: PRIVACY_POLICY))
            
            menuOptionArray.append(ListModel(title: "Grievance Redressal Mechanism", icon: "cardStatement_gray", itemID: GRIEVANCE))

            menuOptionArray.append(ListModel(title: "Partners", icon: "cardStatement_gray", itemID: PARTNER))

#if STASHFIN
            if let status = StoredData.shared().loginDataModel?.stashfin_employee, status == "1", #available(iOS 13.0, *) {
                menuOptionArray.append(ListModel(title: "Stashin/Stashout", icon: "menu_nfc_sign_icon", itemID: NFC_ID))
            }
#endif
        }
        
        let st = UIStoryboard(name: Storyboard.SIMPLE_LIST, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "SimpleListVC") as? SimpleListVC {
            if isFromLoyality{
                vc.setData(listArray: menuOptionArray, delegate: self)
            }else{
                vc.setData(listArray: menuOptionArray, delegate: self, width: 320)
            }
            if let popoverPresentationController = vc.popoverPresentationController {
                if let vc = CommonHandler.shared().homeNavController.viewControllers.last {
                    vc.resignFirstResponder()
                    vc.view.endEditing(true)
                }
                popoverPresentationController.permittedArrowDirections = .up
                popoverPresentationController.sourceView = sender
                popoverPresentationController.sourceRect = sender.bounds
                popoverPresentationController.delegate = self
                CommonHandler.shared().homeNavController.present(vc, animated: true, completion: nil)
            }
        }
    }
}

extension HeaderHomeView: SimpleListVCDelegate {
    
    func selectedListOption(item: ListModel) {
        
        DispatchQueue.main.async {
            CommonHandler.shared().homeNavController.dismiss(animated: true) {
                
                if item.itemID == self.MUTE_NOTIFICATION_ID {
                    self.showMuteNotification()
                }
                else if item.itemID == self.SNOOZE_EMI_ID {
                    CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SnoozeEMIVideoVC", storyboardName: Storyboard.HOME), animated: true)
                }
                else if item.itemID == self.NOTIFICATION_ID {
                    CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "NotificationVC", storyboardName: Storyboard.HOME), animated: true)
                }
                else if item.itemID == self.PRIVACY_POLICY {
                    let vc = WebPageVC()
                    vc.setData(url: ServiceUrl.PRIVACY_POLICY, urlType: .WEB_LINK)
                    CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
                }
                else if item.itemID == self.GRIEVANCE {
                    let vc = WebPageVC()
                    vc.setData(url: ServiceUrl.GRIEVANCE_LINK, urlType: .WEB_LINK)
                    CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
                }
                else if item.itemID == self.PARTNER {
                    let vc = WebPageVC()
                    vc.setData(url: ServiceUrl.PARTNER_LINK, urlType: .WEB_LINK)
                    CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
                }
                else if item.itemID == self.NFC_ID {
                    CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "NFCScannerVC", storyboardName: Storyboard.NFC), animated: true)
                }
            }
        }
        delegate?.filterAction(listItem: item)
    }
    
    //SK Change - With Code 1 -
    //With flutterEngine - no red/black screen issue in transitions but caching issue
    //Without flutterEngine - red/black screen issue in transitions a little with release mode and a long with debug mode
    private func showMuteNotification() {
        if let showMuteNotification = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .flutter_switch, subKey: "muteNotification") as? Bool, showMuteNotification {
            //Code 1
//            let flutterVC = FlutterViewController(project: nil, initialRoute: "/mute_notification_screen", nibName: nil, bundle: nil)
//            flutterVC.view.backgroundColor = .white
//            CommonHandler.shared().currentNavController.pushViewController(flutterVC, animated: false)

            let flutterVC = FlutterViewController(project: nil, initialRoute: "/mute_notification_screen", nibName: nil, bundle: nil)
            flutterVC.modalPresentationStyle = .overCurrentContext
            CommonHandler.shared().currentNavController.present(flutterVC, animated: false, completion: nil)
            AppDelegate.instance.prepareMethodChannel(flutterVC: flutterVC)
        }
        else {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "MuteNotificationVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
    }
}

extension HeaderHomeView: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
        return true
    }
}

extension HeaderHomeView : CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        textPopupView.removeFromSuperview()
    }
}
