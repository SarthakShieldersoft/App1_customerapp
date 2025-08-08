//
//  TelegramPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 26/11/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
import UIKit


protocol TelegramPopUpDelegate {
    
    func didTapOnCrossButton(tag : Int)
    func didTapOnDoneButton(tag : Int)
    
}

class TelegramPopUpView: UIView {
    
    @IBOutlet weak var crossButton : UIButton!
    @IBOutlet weak var popUpView : UIView!
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var step1DescLabel: UILabel!
    @IBOutlet weak var step2DescLabel: UILabel!
    @IBOutlet weak var step3DescLabel: UILabel!
    @IBOutlet weak var nxtButton: NextButtonView!

    var delegate : TelegramPopUpDelegate?

    override func layoutSubviews() {
        super.layoutSubviews()
        popUpView.setCornerRadius(radius: 30)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat , delegate : TelegramPopUpDelegate?) {
        
        self.delegate =  delegate
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        crossButton.setTitle("", for: .normal)
        
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(20)
        step1DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step2DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step3DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        let telegramCashback = String(StoredData.shared().loginDataModel?.telegram_cashback ?? 0)
        let descriptionString = NSMutableAttributedString()
        let descriptionString1 =  NSMutableAttributedString()
        let descriptionString2 =  NSMutableAttributedString()
        let descriptionString3 =  NSMutableAttributedString()
        let descriptionString4 =  NSMutableAttributedString()

        descriptionString1.attributedText("Get guaranteed ", color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(15))
        descriptionString2.attributedText("Stashcash ", color: UIColor.black, font: CustomFont.shared().GETFONT_BOLD(15))
        descriptionString3.attributedText("worth up to ", color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(15))
        descriptionString4.attributedText(" ₹\(telegramCashback)", color: UIColor.black, font: CustomFont.shared().GETFONT_BOLD(15))

        descriptionString.append(descriptionString1)
        descriptionString.append(descriptionString2)
        descriptionString.append(descriptionString3)
        descriptionString.append(descriptionString4)

        titleLbl.text = "Why should I join Stashfin on Telegram?"
        step1DescLabel.attributedText = descriptionString
        step2DescLabel.text = "Get all the important update about your loan application"
        step3DescLabel.text = "Get notified about the latest offers from Stashfin."
        nxtButton.setProperties(nextBtnTitle: "Join Now", delegate: self, tag: 1000, isEnabled: true)
    }
    
    
    func showPopup() {
        self.alpha = 1
        popUpView.alpha = 0
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction private func BgButtonAction(sender : UIButton){
        delegate?.didTapOnCrossButton(tag: sender.tag)
    }
    
    @IBAction private func crossButtonAction(sender : UIButton){
        delegate?.didTapOnCrossButton(tag: sender.tag)
    }
}

extension TelegramPopUpView : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnDoneButton(tag: tag)
    }
}
