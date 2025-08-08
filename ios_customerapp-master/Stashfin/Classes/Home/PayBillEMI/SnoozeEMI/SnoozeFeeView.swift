//
//  SnoozeFeeView.swift
//  Stashfin
//
//  Created by Mac on 12/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol SnoozeOptionDelegate {
    func checkboxAction(tag: Int)
}

class SnoozeFeeView: UIView {
    
    private var delegate: SnoozeOptionDelegate?
    private var index: Int!
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var optionButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    
    // Title view
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var label11: UILabel!
    @IBOutlet weak var label12: UILabel!
    @IBOutlet weak var label13: UILabel!
    
    // EMI Date view
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var label21: UILabel!
    @IBOutlet weak var label22: UILabel!
    @IBOutlet weak var label23: UILabel!
    
    // Snooze Interest view
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var label31: UILabel!
    @IBOutlet weak var label32: UILabel!
    @IBOutlet weak var label33: UILabel!
    
    // Principal Amount view
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var label41: UILabel!
    @IBOutlet weak var label42: UILabel!
    @IBOutlet weak var label43: UILabel!
    
    // Interest view
    @IBOutlet weak var view5: UIView!
    @IBOutlet weak var label51: UILabel!
    @IBOutlet weak var label52: UILabel!
    @IBOutlet weak var label53: UILabel!
    
    // EMI Amount view
    @IBOutlet weak var view6: UIView!
    @IBOutlet weak var label61: UILabel!
    @IBOutlet weak var label62: UILabel!
    @IBOutlet weak var label63: UILabel!
    
    private var heightConstraint: NSLayoutConstraint!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("SnoozeFeeView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(constraints: NSLayoutConstraint, tagTitle: String, title: String, description: String, data: [String : Any], payAmount: String, snoozeInterest: String, delegate: SnoozeOptionDelegate, tag: Int) {
        
        self.delegate = delegate
        self.index = tag
        self.heightConstraint = constraints
        
        bgView.setShadow()
        bgView.setCornerRadius()
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = title
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        descriptionLabel.textColor = Color.DARK_RED
        descriptionLabel.text = description
        
        amountLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        amountLabel.text = payAmount
        
        optionButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(15)
        optionButton.setTitle(tagTitle, for: .normal)
        
        // 1 row
        label12.backgroundColor = Color.DARK_RED
        label12.textColor = .white
        setLabelProperties(lbl: label12, title: "Next EMI")
        
        label13.backgroundColor = Color.DARK_RED
        label13.textColor = .white
        setLabelProperties(lbl: label13, title: "Updated EMI")
        
        // 2 row
        setLabelProperties(lbl: label21, title: "EMI Date", isBold: false)
        setLabelProperties(lbl: label22, title: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: CommonUtils.shared().getValidatedString(string: data["emi_date"]), outputFormat: "d MMM"))
        setLabelProperties(lbl: label23, title: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: CommonUtils.shared().getValidatedString(string: data["new_emi_date"]), outputFormat: "d MMM"))
        
        var snoozeInterestValue = snoozeInterest
        
        if snoozeInterestValue != "-" {
            snoozeInterestValue = snoozeInterest.formatCurrency
        }
        
        // 3 row
        setLabelProperties(lbl: label31, title: "Snooze Interest (added interest of 1 month)", isBold: false)
        setLabelProperties(lbl: label32, title: "-")
        setLabelProperties(lbl: label33, title: snoozeInterestValue)
        
        // 4 row
        setLabelProperties(lbl: label41, title: "Principal", isBold: false)
        setLabelProperties(lbl: label42, title: CommonUtils.shared().getValidatedString(string: data["prncpl"]).formatCurrency)
        setLabelProperties(lbl: label43, title: CommonUtils.shared().getValidatedString(string: data["prncpl"]).formatCurrency)
        
        // 5 row
        setLabelProperties(lbl: label51, title: "Interest", isBold: false)
        setLabelProperties(lbl: label52, title: CommonUtils.shared().getValidatedString(string: data["intrst"]).formatCurrency)
        setLabelProperties(lbl: label53, title: CommonUtils.shared().getValidatedString(string: data["intrst"]).formatCurrency)
        
        
        var updatedEMIAmount = 0.0
        
        if snoozeInterest == "-" {
            updatedEMIAmount += 0.0
        }
        else {
            updatedEMIAmount += Double(snoozeInterest)!
        }
        
        updatedEMIAmount += Double(CommonUtils.shared().getValidatedString(string: data["prncpl"]))!
        updatedEMIAmount += Double(CommonUtils.shared().getValidatedString(string: data["intrst"]))!
        
        // 6 row
        setLabelProperties(lbl: label61, title: "EMI Amount", isBold: false)
        setLabelProperties(lbl: label62, title: CommonUtils.shared().getValidatedString(string: data["amt"]).formatCurrency)
        setLabelProperties(lbl: label63, title: "\(updatedEMIAmount)".formatCurrency)
    }
    
    private func setLabelProperties(lbl: UILabel, title: String, isBold: Bool = true) {
        lbl.font = isBold ? CustomFont.shared().GETFONT_SEMI_BOLD(15) : CustomFont.shared().GETFONT_REGULAR(15)
        lbl.text = title
    }
    
    @IBAction func cardButtonClicked(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        
        heightConstraint.constant = sender.isSelected ? 6*50 + 120 : 120
        
        view1.isHidden = !sender.isSelected
        view2.isHidden = !sender.isSelected
        view3.isHidden = !sender.isSelected
        view4.isHidden = !sender.isSelected
        view5.isHidden = !sender.isSelected
        view6.isHidden = !sender.isSelected
    }
    
    @IBAction func checkBoxButtonClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
        self.delegate?.checkboxAction(tag: self.index)
    }
}
