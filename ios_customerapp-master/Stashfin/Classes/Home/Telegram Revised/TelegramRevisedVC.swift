//
//  TelegramRevisedVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 25/11/21.
//  Copyright © 2021 Mac. All rights reserved.

import UIKit

class TelegramRevisedVC : UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var askLaterButton: UIButton!
    @IBOutlet weak var whyToJoinTelegramButton: UIButton!
    
    @IBOutlet weak var step1DescLabel: UILabel!
    @IBOutlet weak var step2DescTextView: NonSelectableLinkTextView!
    @IBOutlet weak var step4DescLabel: UILabel!
    @IBOutlet weak var step5DescLabel: UILabel!
    
    private var textPopupView: CustomPopupView!
    private var response: [String : Any]?
    private var telegramPopup : TelegramPopUpView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(20)
        headingLabel.text = "Join us on Telegram"
        
        let telegramCashBack = String(StoredData.shared().loginDataModel?.telegram_cashback ?? 0)
        let descriptionString = NSMutableAttributedString()
        let descriptionString1 = NSMutableAttributedString()
        let descriptionString2 = NSMutableAttributedString()
        let descriptionString3 = NSMutableAttributedString()
        let descriptionString4 = NSMutableAttributedString()
        let descriptionString5 = NSMutableAttributedString()

        let staticText = NSMutableAttributedString()
        staticText.attributedText("Stashcash", color: UIColor.black, font: CustomFont.shared().GETFONT_BOLD(15))
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        let attributedData = NSMutableAttributedString()
        attributedData.attributedText("Get guaranteed ", color: UIColor.black, font:  CustomFont.shared().GETFONT_REGULAR(15))
        descriptionString.append(attributedData)
        descriptionString.append(staticText)
        descriptionString1.attributedText(" worth upto to", color: UIColor.black, font:  CustomFont.shared().GETFONT_REGULAR(15))
        descriptionString2.attributedText(" ₹\(telegramCashBack)", color: UIColor.black, font: CustomFont.shared().GETFONT_BOLD(15))
        descriptionString3.attributedText(" when you register with us on Telegram!\n\n You can get notified about the latest offers from Stashfin. Click on 'Join Now' to join us or find us as ", color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(15))
        descriptionString4.attributedText("@StashFinBot", color: UIColor.black, font: CustomFont.shared().GETFONT_BOLD(15))
        descriptionString5.attributedText(" on Telegram by following these steps.", color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(15))
        
        descriptionString.append(descriptionString1)
        descriptionString.append(descriptionString2)
        descriptionString.append(descriptionString3)
        descriptionString.append(descriptionString4)
        descriptionString.append(descriptionString5)
        
        descriptionLabel.attributedText = descriptionString
        
        step1DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step4DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step5DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        step1DescLabel.text = "Download the Telegram App"
        let step2AttributedString = NSMutableAttributedString()
        
        step2AttributedString.append(NSAttributedString(string: "Find us as @StashFinBot on Telegram or simply ",
                                                        attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
        
        step2AttributedString.append(NSAttributedString(string: "click here",
                                                        attributes:[.link: URL(string: ServiceUrl.TELEGRAM_BOT_URL)!,
                                                                    .font: CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
        
        step2DescTextView.setProperties(attributedText: step2AttributedString)
        
        step4DescLabel.text = "Enter your registered mobile number"
        step5DescLabel.text = "Verify your OTP"
        buttonView.setProperties(nextBtnTitle: "Join Now", delegate: self)
        askLaterButton.setTitle("Ask Me Later", for: .normal)
        whyToJoinTelegramButton.setTitle("Why should I join Stashfin on telegram?", for: .normal)
        whyToJoinTelegramButton.setUnderline()
        askLaterButton.setUnderline()
    }
    
    private func openUrlForTelegramBot(){
        guard let url = URL(string: ServiceUrl.TELEGRAM_BOT_URL) else { return }
        UIApplication.shared.open(url)
    }
    
    @IBAction func whyShouldIJoinTelegramButton(_ sender : UIButton) {
        self.telegramPopup = .fromNib()
        self.telegramPopup.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self)
        self.view.addSubview(self.telegramPopup)
        self.telegramPopup.showPopup()
    }
    
    @IBAction func askLaterButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension TelegramRevisedVC : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        openUrlForTelegramBot()
    }
}

extension TelegramRevisedVC : CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        if let page = self.response?["landing_page"] as? String {
            CommonHandler.shared().navigateToScreen(id: page, response: self.response)
        }
    }
}

extension TelegramRevisedVC : TelegramPopUpDelegate {
    
    func didTapOnCrossButton(tag: Int) {
        telegramPopup.removeFromSuperview()
    }
    
    func didTapOnDoneButton(tag: Int) {
        telegramPopup.removeFromSuperview()
        openUrlForTelegramBot()
    }
}
