//
//  TotalPayableAmountSubView.swift
//  Stashfin
//
//  Created by Mac on 06/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


protocol TPASubViewDelegate {
    func infoButtonAction()
}

class TotalPayableAmountSubView: UIView {

    @IBOutlet var containerView: UIView!

    @IBOutlet weak var totalAmountLabel: EdgeInsetLabel!
    @IBOutlet weak var emiNumberLabel: UILabel!
    @IBOutlet weak var approvedAmountLabel: UILabel!
    @IBOutlet weak var interestLabel: UILabel!
    @IBOutlet weak var feeLabel: UILabel!
    @IBOutlet weak var disbursalAmountLabel: UILabel!
    @IBOutlet weak var deviderLabel: UILabel!
    @IBOutlet weak var infoButton: UIButton!

    private var delegate: TPASubViewDelegate?

    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("TotalPayableAmountSubView", owner: self, options: nil)
        containerView.fixInView(self)
    }

    private func setTotalAmount(amount: String) {
        deviderLabel.isHidden = false
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Total Payable Amount : ",
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        attributedString.append(NSAttributedString(string: amount.formatCurrency,
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        totalAmountLabel.attributedText = attributedString
    }
    
    private func setLabel(label: UILabel, string1: String, string2: String) {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: string1,
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(14)]))
        
        attributedString.append(NSAttributedString(string: "\n\n\(string2)",
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        
        label.attributedText = attributedString
    }
    
    func setData(totalAmount: Double? = nil, emiNumber: (String, String), approvedAmount: (String, String), interest: (String, String), fee: (String, String), amount: (String, String), showInfoIcon: Bool, delegate: TPASubViewDelegate? = nil) {
        
        self.delegate = delegate

        if let totalAmount = totalAmount, totalAmount > 0 {
            setTotalAmount(amount: "\(totalAmount)")
        }
        else {
            deviderLabel.isHidden = true
        }
        
        setLabel(label: emiNumberLabel, string1: emiNumber.0, string2: emiNumber.1)
        setLabel(label: approvedAmountLabel, string1: approvedAmount.0, string2: approvedAmount.1)
        setLabel(label: interestLabel, string1: interest.0, string2: interest.1)
        setLabel(label: feeLabel, string1: fee.0, string2: fee.1)
        setLabel(label: disbursalAmountLabel, string1: amount.0, string2: amount.1)
        
        infoButton.isHidden = !showInfoIcon
    }
    
    @IBAction func infoButtonClicked(_ sender: Any) {
        self.delegate?.infoButtonAction()
    }
}
