//
//  JourneyHeaderView.swift
//  Stashfin
//
//  Created by Mac on 19/02/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit
import Flutter

protocol JourneyHeaderViewDelegate
{
    func didTapOnFilterAction(listItem:ListModel)
}

class JourneyHeaderView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var rightMenuButton: UIButton!
    @IBOutlet weak var referButton: UIButton!
    
    private var delegate : JourneyHeaderViewDelegate?
    private let UPLOAD_BANK_STMT_ID     = 1001
    private let UPLOAD_DOC_ID           = 1002
    private let MUTE_NOTIFICATION_ID    = 1003
    private let MY_VOUCHERS_ID          = 1004
    private let NFC_ID                  = 1005
    private let UPDATE_BANK_ACCOUNT     = 1006

    private var menuOptionArray: [ListModel] = []
    private var showMyVouchersMenu = false
    private var uppercasedTitle = false
    private var isFromLoyality  = false
    
    private let all                     = 0
    private let referral                = 1
    private let spinTheWheel            = 2
    private let onlineTransactions      = 3
    private let emiPayment              = 4
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("JourneyHeaderView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties() {
        backButton.isHidden = true
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        titleLabel.isHidden = true
        rightMenuButton.isHidden = true
    }
    
    func setTitleWith(line1: String = "", showBack: Bool = false, showRightMenu: Bool = false, showReferIcon: Bool = false, isTransparentHeader: Bool = false, showMyVouchersMenu: Bool = false, uppercasedTitle: Bool = true, isFromLoyalty: Bool = false, delegate: JourneyHeaderViewDelegate? = nil) {
        self.delegate = delegate
        self.isHidden = false
        
        titleLabel.isHidden = false
        rightMenuButton.isHidden = !showRightMenu
        
        //SA-3632
        if let _ = CommonUtils.shared().getSpecificVC(targetClass: DashboardVC.self, navController: CommonHandler.shared().homeNavController) as? DashboardVC {
            backButton.isHidden = false
        }
        else {
            backButton.isHidden = !showBack
        }
        
#if STASHFIN
        referButton.isHidden = !(showReferIcon && StoredData.shared().loginDataModel?.refer_eligible == true)
#elseif SENTINEL
        referButton.isHidden = true
#endif
        self.showMyVouchersMenu = showMyVouchersMenu
        self.uppercasedTitle = uppercasedTitle
        self.isFromLoyality = isFromLoyalty
        
        if isTransparentHeader {
            bgView.backgroundColor = .clear
            backButton.setImage(UIImage(named: "arrow_2"), for: .normal)
            rightMenuButton.setImage(UIImage(named: "three_dots_gray"), for: .normal)
            titleLabel.textColor = .black
            CommonHandler.shared().setStatusBarHeader(color: .white)
        }
        else {
            bgView.backgroundColor = Color.DARK_RED
            backButton.setImage(UIImage(named: "back_arrow"), for: .normal)
            rightMenuButton.setImage(UIImage(named: "three_dots_white"), for: .normal)
            titleLabel.textColor = .white
            CommonHandler.shared().setStatusBarHeader()
        }
        setTitleTextAndFrame(line1: line1)
    }
    
    private func setTitleTextAndFrame(line1: String) {
        
        var frame = titleLabel.frame
        titleLabel.text = self.uppercasedTitle ? line1.uppercased() : line1
        
        if backButton.isHidden {
            frame.origin.x = 10
        }
        else {
            frame.origin.x = backButton.frame.origin.x+backButton.frame.size.width+10
        }
        titleLabel.frame = frame
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        //SA-3632
        if let _ = CommonUtils.shared().getSpecificVC(targetClass: DashboardVC.self, navController: CommonHandler.shared().homeNavController) as? DashboardVC {
            //User will move to Dashboard
            Webservices.shared().fetchLoginData { isSuccess in
                if isSuccess {
                    CommonHandler.shared().navigationHandleBasedOnLoginData()
                }
            }
        }
        else {
            CommonHandler.shared().currentNavController.popViewController(animated: false)
        }
    }
    
    @IBAction func referButtonAction(_ sender: Any) {
        CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "RewardsClubDashBoardVC", storyboardName: Storyboard.MYREFERRALS), animated: true)
    }
    
    
    @IBAction func rightMenuButtonAction(_ sender: UIButton) {
        
        menuOptionArray = []
        
        if isFromLoyality == true {
            menuOptionArray.append(ListModel(title: "All", icon: nil, itemID: all))
            menuOptionArray.append(ListModel(title: "Referral", icon: nil, itemID: referral))
            menuOptionArray.append(ListModel(title: "Spin the Wheel", icon: nil, itemID: spinTheWheel))
            menuOptionArray.append(ListModel(title: "Online Transactions", icon: nil, itemID: onlineTransactions))
            menuOptionArray.append(ListModel(title: "Emi Payment", icon: nil, itemID: emiPayment))
        }
        else {
            
#if SENTINEL
            if StoredData.shared().loginDataModel?.reupload_bank_statement == true {
                menuOptionArray.append(ListModel(title: "Upload Bank Statement", icon: "menu_upload_bank", itemID: UPLOAD_BANK_STMT_ID))
            }
            
            if StoredData.shared().loginDataModel?.reupload_document == true {
                menuOptionArray.append(ListModel(title: "Upload Documents", icon: "menu_upload_document", itemID: UPLOAD_DOC_ID))
            }
#endif
            
            if StoredData.shared().loginDataModel?.update_bank_details == true {
                menuOptionArray.append(ListModel(title: "Update Bank Account", icon: "menu_upload_bank", itemID: UPDATE_BANK_ACCOUNT))
            }

            let token = CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN))
            
            if !token.isEmpty {
                menuOptionArray.append(ListModel(title: StoredData.shared().getMuteNotificationStatus().title, icon: "menu_mute_notification", itemID: MUTE_NOTIFICATION_ID))
            }
            
            if self.showMyVouchersMenu {
                menuOptionArray.append(ListModel(title: "My Vouchers", icon: "menu_my_voucher_black", itemID: MY_VOUCHERS_ID))
            }
            
#if STASHFIN
            if let status = StoredData.shared().loginDataModel?.stashfin_employee, status == "1", #available(iOS 13.0, *) {
                menuOptionArray.append(ListModel(title: "Stashin/Stashout", icon: "menu_nfc_sign_icon", itemID: NFC_ID))
            }
#endif
        }
        
        if !menuOptionArray.isEmpty {
            let st = UIStoryboard(name: Storyboard.SIMPLE_LIST, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "SimpleListVC") as? SimpleListVC {
                vc.setData(listArray: menuOptionArray, delegate: self)

                if let popoverPresentationController = vc.popoverPresentationController {
                    if let vc = CommonHandler.shared().loginNavController.viewControllers.last {
                        vc.resignFirstResponder()
                        vc.view.endEditing(true)
                    }
                    popoverPresentationController.permittedArrowDirections = .up
                    popoverPresentationController.sourceView = sender
                    popoverPresentationController.sourceRect = sender.bounds
                    popoverPresentationController.delegate = self
                    CommonHandler.shared().loginNavController.present(vc, animated: true, completion: nil)
                }
            }
        }
    }
}

extension JourneyHeaderView: SimpleListVCDelegate {
    
    func selectedListOption(item: ListModel) {
        
        DispatchQueue.main.async {
            CommonHandler.shared().loginNavController.dismiss(animated: true) {
                
                if item.itemID == self.UPLOAD_BANK_STMT_ID {
                    if let occupation = StoredData.shared().loginDataModel?.occupation {
                        if occupation.get().lowercased() == "salaried" {
                            CommonHandler.shared().navigateToScreen(id: LandingPage.BANK_STATEMENT_SALARIED)
                        }
                        else {
                            CommonHandler.shared().navigateToScreen(id: LandingPage.BANK_STATEMENT_BUSINESS)
                        }
                    }
                    else {
                        CommonHandler.shared().navigateToScreen(id: LandingPage.BANK_STATEMENT_SALARIED)
                    }
                }
                else if item.itemID == self.UPDATE_BANK_ACCOUNT {
                    CommonHandler.shared().navigateToScreen(id: LandingPage.ACCOUNT_DETAIL_SALARY, updateBankAccount: true)
                }
                else if item.itemID == self.UPLOAD_DOC_ID {
                    CommonHandler.shared().navigateToScreen(id: LandingPage.DOCUMENTS_SALARY)
                }
                else if item.itemID == self.MUTE_NOTIFICATION_ID {
                    self.showMuteNotification()
                }
                else if item.itemID == self.MY_VOUCHERS_ID {
                    CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "MyVouchersVC", storyboardName: Storyboard.HOME), animated: true)
                }
                else if item.itemID == self.NFC_ID {
                    CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "NFCScannerVC", storyboardName: Storyboard.NFC), animated: true)
                }
            }
        }
        delegate?.didTapOnFilterAction(listItem: item)
    }
    
    private func showMuteNotification() {
        if let showMuteNotification = FirebaseRemoteConfigManager.sharedInstance.json(forKey: .flutter_switch, subKey: "muteNotification") as? Bool, showMuteNotification {
            let flutterVC = FlutterViewController(project: nil, initialRoute: "/mute_notification_screen", nibName: nil, bundle: nil)
            flutterVC.modalPresentationStyle = .overCurrentContext
            CommonHandler.shared().currentNavController.present(flutterVC, animated: false, completion: nil)
            AppDelegate.instance.prepareMethodChannel(flutterVC: flutterVC)
        }
        else {
            CommonHandler.shared().loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "MuteNotificationVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
    }
}

extension JourneyHeaderView: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
        return true
    }
}
