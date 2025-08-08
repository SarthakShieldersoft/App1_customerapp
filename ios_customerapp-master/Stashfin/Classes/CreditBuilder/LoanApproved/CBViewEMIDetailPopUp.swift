//
//  CBViewEMIDetailPopUp.swift
//  Stashfin
//
//  Created by Satyam Sheel on 08/12/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class CBViewEMIDetailPopUp : UIView{
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var image1: UIImageView!
    @IBOutlet weak var label1: UILabel!
    @IBOutlet weak var label2: UILabel!
    @IBOutlet weak var label4: UILabel!
    @IBOutlet weak var label6: UILabel!
    @IBOutlet weak var label8: UILabel!
    @IBOutlet weak var label10: UILabel!
    @IBOutlet weak var label12: UILabel!
    @IBOutlet weak var label14: UILabel!
    @IBOutlet weak var stackView: UIStackView!
    
    @IBOutlet weak var BoxView1: UIView!
    @IBOutlet weak var BoxView2: UIView!
    @IBOutlet weak var BoxView3: UIView!
    @IBOutlet weak var BoxView4: UIView!
    @IBOutlet weak var BoxView5: UIView!
    @IBOutlet weak var BoxView7: UIView!
    @IBOutlet weak var BoxView6: UIView!
    @IBOutlet weak var button1: NextButtonView!
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        containerView.backgroundColor = .white
        containerView.setCornerRadius(radius: 15)
    }
    
    func showPopup() {
        self.alpha = 1
        containerView.alpha = 0
        
        self.containerView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.containerView.alpha = 1.0
            self.containerView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    private func setLabel(label: UILabel, topContent: String, bottomContent: String){
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: topContent, attributes: [.font: CustomFont.shared().GETFONT_BOLD(15)]))
        attributedText.append(NSAttributedString(string: "\n\n\(bottomContent)" , attributes: [.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        label.attributedText = attributedText
        label.textAlignment = .center
    }
    
    private func setBorderAsPerDesign(view: UIView, width: CGFloat = 0.5, color: CGColor = Color.LIGHT_GRAY.cgColor ){
        view.layer.borderWidth = width
        view.layer.borderColor = color
    }
    
    func setProperties(planDetails: CBModelClasses.CBPlansModel.PlanDetails?){
        
        setBorderAsPerDesign(view: stackView, width: 1)
        stackView.setCornerRadius(radius: 13)
        
        setBorderAsPerDesign(view: BoxView1)
        setBorderAsPerDesign(view: BoxView2)
        setBorderAsPerDesign(view: BoxView3)
        setBorderAsPerDesign(view: BoxView4)
        setBorderAsPerDesign(view: BoxView5)
        setBorderAsPerDesign(view: BoxView6)
        setBorderAsPerDesign(view: BoxView7)
        
        button1.setProperties(nextBtnTitle: "Okay", delegate: self)
        
        let attributedText = NSMutableAttributedString()

        if let approvedAmt = planDetails?.approved_amount {
            attributedText.append(NSAttributedString(string: "\(approvedAmt)".formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_BOLD(27)]))
        }
        attributedText.append(NSAttributedString(string: "\nLoan Amount" , attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        label1.attributedText = attributedText
        label1.textAlignment = .center

        if let tentativeEMIDate = planDetails?.emi_date {
            setLabel(label: label4, topContent: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: tentativeEMIDate), bottomContent: "Tentative EMI Date")
        }
        else {
            setLabel(label: label4, topContent: "", bottomContent: "Tentative EMI Date")
        }
        
        setLabel(label: label2, topContent: "\(planDetails?.no_of_emi ?? 0)", bottomContent: "Number of EMIs")
        setLabel(label: label6, topContent: "\(planDetails?.emi_amount ?? 0)".formatCurrency, bottomContent: "Tentative EMI Amount")
        setLabel(label: label8, topContent: "\(planDetails?.processing_fees?.get() ?? "0")".formatCurrency, bottomContent: "Platform Fees")
        setLabel(label: label10, topContent: "\(planDetails?.interest ?? 0)".formatCurrency, bottomContent: "Interest")
        setLabel(label: label12, topContent: "\(planDetails?.instant_upfront_interest ?? 0)".formatCurrency, bottomContent: "Upfront Interest")
        setLabel(label: label14, topContent: "\(planDetails?.advance_emi ?? "0")".formatCurrency, bottomContent: "Advance EMI")
    }
}

extension CBViewEMIDetailPopUp: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.removeFromSuperview()
    }
}
