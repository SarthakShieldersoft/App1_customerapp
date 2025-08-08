//
//  VerticalCardView.swift
//  Stashfin
//
//  Created by Mac New on 30/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class VerticalCardView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var compLogoImageView: UIImageView!
    @IBOutlet weak var bankLogoImageView: UIImageView!
    @IBOutlet weak var visaImageView: UIImageView!
    @IBOutlet weak var cardTitleLabel: UILabel!
    @IBOutlet weak var cardTypeView: UIView!
    @IBOutlet weak var cardTypeLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var cardNumberLabel: UILabel!
    @IBOutlet weak var expDateLabel: UILabel!
    @IBOutlet weak var cvvLabel: UILabel!
    @IBOutlet weak var cardBalanceLabel: UILabel!
    @IBOutlet weak var copyButton: UIButton!
    @IBOutlet weak var cvvButton: UIButton!
    
    private var cvv = ""
    private var cardNumberSave = ""
    private var expirySave = ""
    private var textColor: UIColor = .white

    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("VerticalCardView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(cardBalance: Double? = nil, model: LoanModel.CardModel.Cards.PhysicalVirtualModel?, cardType: CardType) {
        cardTypeView.setCornerRadius(radius: 11.0)
        
        if let month = model?.expiry_month, let year = model?.expiry_year {
            self.expirySave = CommonUtils.shared().getValidatedString(string: month) + "/" + CommonUtils.shared().getValidatedString(string: year)
        }
        
        self.cardNumberSave = CommonUtils.shared().getValidatedString(string: model?.card_no).formatCardNumber()
        self.cvv = CommonUtils.shared().getValidatedString(string: model?.cvv)
        
        if var category = StoredData.shared().cardDataModel?.card_details?.card_category {
            category = category.lowercased()
            
            cardTitleLabel.font = CustomFont.shared().GETFONT_MEDIUM_ITALIC(15)

            if category == "all_in_one" {
                cardTitleLabel.text = "#allinone"
                cardTitleLabel.textColor = .white

                compLogoImageView.image = UIImage(named: "card_white_stashfin_logo")
                cardImageView.image = UIImage(named: "vertical_all_in_one_card")
                visaImageView.image = UIImage(named: "visa_platinum_white")
                copyButton.setImage(UIImage(named: "copy"), for: .normal)
            }
            else if category == "women" {
                cardTitleLabel.text = "#LiveBoundless"
                cardTitleLabel.textColor = .darkGray

                compLogoImageView.image = UIImage(named: "stashfin_new_logo")
                cardImageView.image = UIImage(named: "vertical_women_card")
                visaImageView.image =  UIImage().changeImageColor(imageName: "visa_platinum_white", newColor: .black)
                copyButton.setImage(UIImage().changeImageColor(imageName: "copy", newColor: .black), for: .normal)
                self.textColor = .black
            }
            else if category == "health_first" {
                cardTitleLabel.text = "#healthfirst"
                cardTitleLabel.textColor = .darkGray

                compLogoImageView.image = UIImage(named: "stashfin_new_logo")
                cardImageView.image = UIImage(named: "vertical_health_card")
                visaImageView.image =  UIImage().changeImageColor(imageName: "visa_platinum_white", newColor: .black)
                copyButton.setImage(UIImage().changeImageColor(imageName: "copy", newColor: .black), for: .normal)
                self.textColor = .black
            }
        }
        
        if let bank = model?.card_bank, bank.lowercased() == "nsdl" {
            bankLogoImageView.image = UIImage(named: "nsdl_logo")
        }
        else {
            bankLogoImageView.image = UIImage(named: "sbm_logo")
        }

        if cardType == .Physical {
            cardTypeLabel.text = "Physical Card"
        }
        else if cardType == .Virtual {
            cardTypeLabel.text = "Virtual Card"
        }
        cardTypeLabel.font = CustomFont.shared().GETFONT_MEDIUM(11)
                        
        nameLabel.font = CustomFont.shared().GETFONT_MEDIUM(17)
        nameLabel.text = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.card_details?.name).capitalized
        nameLabel.textColor = self.textColor

        let attributedString = NSMutableAttributedString()
        attributedString.attributedText("card balance\n", color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(14))
        attributedString.attributedText("\(cardBalance ?? 0)".formatCurrency, color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(29))
        cardBalanceLabel.attributedText = attributedString
        
        cvvButton.sendActions(for: .touchUpInside)
    }
    
    @IBAction func copyButtonAction(_ sender: UIButton) {
        UIPasteboard.general.string = self.cardNumberSave

        ToastBannerUtils.shared().showBanner(msg: "Copied", duration: 2.0)
    }
    
    @IBAction func cvvButtonAction(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        
        updateCVVLabel(show: sender.isSelected)
        updateExpiryLabel(show: !sender.isSelected)
        updateNumberLabel(show: !sender.isSelected)
    }
    
    private func updateCVVLabel(show: Bool) {
        let attributedString = NSMutableAttributedString()
        
        if show {
            attributedString.attributedText("cvv\n\(self.cvv)", color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(14))
        }
        else {
            attributedString.attributedText("cvv\nXXX", color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(14))
        }
        
        cvvLabel.attributedText = attributedString
    }
    
    private func updateExpiryLabel(show: Bool) {
        let attributedString = NSMutableAttributedString()
        
        if show {
            attributedString.attributedText("exp date\n\(self.expirySave)", color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(14))
        }
        else {
            attributedString.attributedText("exp date\nXX/XXXX", color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(14))
        }
        
        expDateLabel.attributedText = attributedString
    }
    
    private func updateNumberLabel(show: Bool) {
        let attributedString = NSMutableAttributedString()
        
        if show {
            attributedString.attributedText(self.cardNumberSave, color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(19))
        }
        else {
            attributedString.attributedText("XXXX XXXX\nXXXX XXXX", color: self.textColor, font:CustomFont.shared().GETFONT_MEDIUM(19))
        }
        
        attributedString.addLineSpacing(spacing: 0)
        
        cardNumberLabel.attributedText = attributedString
    }
}
