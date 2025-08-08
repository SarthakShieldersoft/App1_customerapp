//
//  TelegramLoadCardSuccessVC.swift
//  Stashfin
//
//  Created by Mac on 15/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class TelegramLoadCardSuccessVC : UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var step1DescLabel: UILabel!
    @IBOutlet weak var step2DescLabel: UILabel!
    @IBOutlet weak var step3DescLabel: UILabel!
    @IBOutlet weak var goHomeButton: UIButton!
    
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
        
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_DONE_PAGE.rawValue
        CommonHandler.shared().showFloatingButton()
          
        //SK Change - only call icon does not appear - so we showed first blank header and refreshed again
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                DispatchQueue.main.async {
                    header.setTitleWith(showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true, showCallButton: (StoredData.shared().mobileNumberStashFin != nil))
                }
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()

        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setupView() {
        
        let telegramCashback = String(StoredData.shared().loginDataModel?.telegram_cashback ?? 0)
                
        let formattedString = NSMutableAttributedString()
            .attributedText("Get guaranteed ", color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(16))
            .attributedText("Stashcash ", color: UIColor.black, font: CustomFont.shared().GETFONT_SEMI_BOLD(16))
            .attributedText("worth up to ", color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(16))
            .attributedText("₹\(telegramCashback)", color: UIColor.black, font: CustomFont.shared().GETFONT_SEMI_BOLD(16))
                
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        titleLabel.text = "You have successfully loaded your Stashfin Card!"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_BOLD(20)
        descriptionLabel.text = "Join us on Telegram"
        
        step1DescLabel.attributedText = formattedString
        
        step2DescLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        step2DescLabel.text = "Get all the important updates about your loan application"
        
        step3DescLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        step3DescLabel.text = "Get notified about the latest offers from Stashfin"
        
        goHomeButton.setTitle("Go to Home", for: .normal)
        goHomeButton.setUnderline()
        
        buttonView.setProperties(nextBtnTitle: "Join Now", delegate: self)
    }
    
    @IBAction func didTapOnGoToHomeButton(_sender : UIButton) {
        
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToHomeVC(refreshLOC: true)
        }
    }
}

extension TelegramLoadCardSuccessVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "TelegramRevisedVC", storyboardName: Storyboard.HOME)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
}

