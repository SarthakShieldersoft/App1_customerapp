//
//  TransactionCell.swift
//  Stashfin
//
//  Created by Mac New on 21/10/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import SwiftFortuneWheel

class TransactionCell: UITableViewCell {
    

    @IBOutlet weak var companyLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var transactionIDLabel: UILabel!
    @IBOutlet weak var typeLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var infoButton: UIButton!

    func setProperties(txRef: String, otherPartyName: String, amount: String, type: String, date: String , discrption : String? = nil) {
        self.backgroundColor = .white
        self.selectionStyle = .none
        self.accessoryType = .none
        infoButton.setTitle("", for: .normal)
        companyLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        dateLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        transactionIDLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        typeLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        amountLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        if let _  = discrption {
            infoButton.isHidden = false
        }else{
            infoButton.isHidden = true
        }

        companyLabel.textColor = .black
        dateLabel.textColor = .gray
        transactionIDLabel.textColor = .black
        
        if type.uppercased() == "DEBIT" {
            typeLabel.textColor = Color.DARK_RED
            amountLabel.textColor = Color.DARK_RED
        }
        else {
            typeLabel.textColor = Color.MILD_GREEN
            amountLabel.textColor = Color.MILD_GREEN
        }
        
        companyLabel.text = otherPartyName
        dateLabel.text = date
        transactionIDLabel.text = "Transaction ID : \(txRef)"
        typeLabel.text = type
        amountLabel.text = amount.formatCurrency
    }
    
    #if STASHFIN
    @IBAction private func didTapOnInfoButton(sender : UIButton){
            let st = UIStoryboard(name: Storyboard.SIMPLE_LIST, bundle: nil)
            if let vc = st.instantiateViewController(withIdentifier: "LoyaltyPopOverVC") as? LoyaltyPopOverVC {
                let _ = vc.view
                vc.setDataForTransaction(title: "Balance update check" , height: 80)
                if let popoverPresentationController = vc.popoverPresentationController {
                    if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
                        vc.resignFirstResponder()
                        vc.view.endEditing(true)
                    }
                    popoverPresentationController.permittedArrowDirections = .down
                    popoverPresentationController.sourceView = sender
                    popoverPresentationController.sourceRect = sender.bounds
                    popoverPresentationController.delegate = self
                    CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
                }
            }
    }
    #endif
}

extension TransactionCell : UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
        return true
    }
}

#if STASHFIN
extension TransactionCell : LoyaltyPopOverVCDelegate {
    func didTapOnCancel(tag: Int) {
        
    }
}
#endif

