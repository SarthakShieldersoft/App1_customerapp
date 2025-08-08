//
//  TransactionSuccessPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 15/11/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol TransactionSuccessPopUpDelegate {
    func didTapOnCrossButton(tag :Int)
}

class TransactionSuccessPopUp: UIView {

    @IBOutlet weak var popUpView : UIView!
    @IBOutlet weak var staticLbl : UILabel!
    @IBOutlet weak var toLbl : UILabel!
    @IBOutlet weak var amountLbl : UILabel!
    @IBOutlet weak var fromLbl : UILabel!
    @IBOutlet weak var remarksLbl : UILabel!
    @IBOutlet weak var dateLbl : UILabel!
    @IBOutlet weak var nameLbl : UILabel!
    @IBOutlet weak var amountStringLbl : UILabel!
    @IBOutlet weak var nameSenderLbl : UILabel!
    @IBOutlet weak var remarksStringLbl : UILabel!
    @IBOutlet weak var dateStringLbl : UILabel!
    @IBOutlet weak var nextButtonView : NextButtonView!
    
    var delegate : TransactionSuccessPopUpDelegate?

    override func layoutSubviews() {
        super.layoutSubviews()
        popUpView.setCornerRadius(radius: 30)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat , delegate : TransactionSuccessPopUpDelegate?) {
        self.delegate =  delegate
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setData(name : String? , nameSender : String? , remarks : String? , date : String?,amount : String? , referenceId : String?){
        
        let font = CustomFont.shared().GETFONT_REGULAR(12)
        let color = UIColor.black
        
        staticLbl.textAlignment = .center
        staticLbl.text = "Transaction Successful \n\n Reference ID : \(referenceId ?? "0") \n\n Transaction Details"
        toLbl.font = font
        amountLbl.font = font
        fromLbl.font = font
        remarksLbl.font = font
        dateLbl.font = font
        toLbl.textColor = color
        amountLbl.textColor = color
        fromLbl.textColor = color
        remarksLbl.textColor = color
        dateLbl.textColor = color
        
        nameLbl.font = font
        amountStringLbl.font = font
        nameSenderLbl.font = font
        remarksStringLbl.font = font
        dateStringLbl.font = font
        nameLbl.textColor = color
        amountStringLbl.textColor = color
        nameSenderLbl.textColor = color
        remarksStringLbl.textColor = color
        dateStringLbl.textColor = color

        
        toLbl.text = "To"
        amountLbl.text = "Amount"
        fromLbl.text = "From"
        remarksLbl.text = "Remarks"
        dateLbl.text = "Date"

        nameLbl.text = name
        amountStringLbl.text = amount
        nameSenderLbl.text = nameSender
        remarksStringLbl.text = remarks
        dateStringLbl.text = date
        
        nextButtonView.setProperties(nextBtnTitle: "Done", delegate: self, tag: 1000, isEnabled: true)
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
extension TransactionSuccessPopUp : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnCrossButton(tag:tag)
    }
}
