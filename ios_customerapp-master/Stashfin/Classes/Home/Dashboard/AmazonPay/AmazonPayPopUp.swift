//
//  AmazonPayPopUp.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 06/10/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class AmazonPayPopUp : UIView {
    
    @IBOutlet weak var popUpView: UIView!
    @IBOutlet weak var descriptionLbl: UILabel!
    @IBOutlet weak var registerButton: UIButton!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var confirmButton: NextButtonView!
    @IBOutlet weak var amazonCardView : SelectionView!

    @IBOutlet weak var termsAndConditionsLbl: UILabel!
    
    func setProperties(){
        let attributedText = NSMutableAttributedString(string: "Transfer to Amazon Pay", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16), .underlineStyle: NSUnderlineStyle.single.rawValue])
        
        //SA-3711
        if let amazonCashback = StoredData.shared().locDataModel?.amazon_cashback {
            attributedText.append(NSAttributedString(string: "\n\nGet Stashcash equal to \("\(amazonCashback)".formatAmountDouble)%* of the amount you transfer to your Amazon Pay account.", attributes: [.font: CustomFont.shared().GETFONT_BOLD(16),.foregroundColor: UIColor.darkGray]))
        }
        
        titleLbl.attributedText = attributedText
        titleLbl.textAlignment = .center
        
        amazonCardView.setProperties(title: "Amazon", centerImageName: "amazon_pay")
        amazonCardView.isSelected = true

        descriptionLbl.text = "Funds will be directly transferred to your\nAmazon Pay account linked with the mobile\nnumber registered with Stashfin. Please\nconfirm to go ahead."
        descriptionLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        descriptionLbl.textAlignment = .center
        
        confirmButton.setProperties(nextBtnTitle: "Confirm", delegate: self)
        
        registerButton.setTitle("I am not registered with Amazon", for: .normal)
        registerButton.setUnderline(color: UIColor.black ,font: CustomFont.shared().GETFONT_REGULAR(16))
        
        termsAndConditionsLbl.text = "*T&Cs apply"
        termsAndConditionsLbl.font =  CustomFont.shared().GETFONT_REGULAR(16)
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popUpView.layer.masksToBounds = true
        popUpView.layer.cornerRadius = 15
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func showPopup() {
        
        popUpView.alpha = 0
        
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    @IBAction func onClickNotRegistered(_ sender: Any) {
        closeButtonClicked(sender)
        
        if let url = URL(string: ServiceUrl.AMAZON_PAY_APP_URL) {
            UIApplication.shared.open(url)
        }
    }
}

extension AmazonPayPopUp : NextButtonDelegate{
    func nextButtonAction(tag: Int) {
        closeButtonClicked(UIButton())
        
        CommonHandler.shared().openGetFundsScreen(transferMode: .AmazonPay)
    }
}
