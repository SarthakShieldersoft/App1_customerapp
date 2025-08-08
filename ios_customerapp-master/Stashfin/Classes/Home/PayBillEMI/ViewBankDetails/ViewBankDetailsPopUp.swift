//
//  ViewBankDetailsPopUp.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 10/01/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class ViewBankDetailsPopUp: UIView {
    
    @IBOutlet weak var accNoBtn: UIButton!
    @IBOutlet weak var bankName: UILabel!
    @IBOutlet weak var accountName: UILabel!
    @IBOutlet weak var subtitleLbl: UILabel!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var ifscLbl: UILabel!
    @IBOutlet weak var beneficiaryLbl: UILabel!
    @IBOutlet weak var popUpView: UIView!
    
    private var accNo = ""
    private var accName = ""
    private var ifscCode = ""
    private var namebank = ""
    
    private func setLabels(label: UILabel, text1: String){
        label.text = text1
        label.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
    }
    
    private func copyToClipBoard(data: String, message: String){
        UIPasteboard.general.string = data
        ToastBannerUtils.shared().showBanner(msg: message, duration: 2.0)
    }
    
    private func setProperties(){

        topLbl.text = "Account Details"
        topLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSAttributedString(string: "Take a screenshot of the bank details and pay on the same account, stashfin will not reverse the fund if transfers to an incorrect account\n\n", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(13)]))
        attributedText.append(NSAttributedString(string: "The payment will be updated within 24 hours - 48 hours", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(13), .foregroundColor: UIColor.darkGray]))
        subtitleLbl.attributedText = attributedText
        
        accNo = CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.virtual_account_number)
        accName = "Akara Capital Advisors Pvt Ltd EMI ESCROW Account"
        ifscCode = "ICIC0000106"
        namebank = "ICICI Bank"
        setLabels(label: beneficiaryLbl, text1: "Account No :\n\n\(accNo)")
        accNoBtn.isHidden = accNo.isEmpty
        
        setLabels(label: accountName, text1: "Account Name :\n\n\(accName)")
        
        setLabels(label: ifscLbl, text1: "IFSC Code :\n\n\(ifscCode)")
        
        setLabels(label: bankName, text1: "Bank Name :\n\n\(namebank)")
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popUpView.layer.masksToBounds = true
        popUpView.layer.cornerRadius = 15
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        setProperties()
    }
    
    func showPopup() {
        
        popUpView.alpha = 0
        
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction func copyBankName(_ sender: Any) {
        copyToClipBoard(data: namebank, message: "Bank Name Copied")
    }
    
    @IBAction func copyAccountName(_ sender: Any) {
        copyToClipBoard(data: accName, message: "Account Name Copied")
    }
    
    @IBAction func copyIFSCData(_ sender: Any) {
        copyToClipBoard(data: ifscCode, message: "IFSC Code Copied")
    }
    
    @IBAction func copyBeneficiaryData(_ sender: Any) {
        copyToClipBoard(data: accNo, message: "Account Number Copied")
    }

    @IBAction func onPressCrossBtn(_ sender: Any) {
        self.removeFromSuperview()
    }
}
