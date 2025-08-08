//
//  RedeemPointsView.swift
//  Stashfin
//
//  Created by Mac New on 09/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit


protocol RedeemPointsViewDelegate {
    func checkboxAction(finalAmount: Double, isSelected: Bool)
}

class RedeemPointsView: UIView {

    @IBOutlet weak var bgView: UIView!

    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var payableView: UIView!
    @IBOutlet weak var totalPayableView: UIView!

    @IBOutlet weak var payableKeyLabel: UILabel!
    @IBOutlet weak var payableValueLabel: UILabel!

    @IBOutlet weak var pointsKeyLabel: UILabel!
    @IBOutlet weak var pointsValueLabel: UILabel!
    
    @IBOutlet weak var totalPayableKeyLabel: UILabel!
    @IBOutlet weak var totalPayableValueLabel: UILabel!

    private var delegate: RedeemPointsViewDelegate?

    private var payableAmount: Double = 0
    private var redeemablePoints: Double = 0
    private var totalRedeemPoints: Double = 0

    func setProperties(delegate: RedeemPointsViewDelegate? = nil, totalPoints: Double) {
        
        self.delegate = delegate
        self.totalRedeemPoints = totalPoints

        bgView.setShadow()
        bgView.setCornerRadius()

        payableKeyLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        payableKeyLabel.text = "Payable Amount"
        
        payableValueLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)

        pointsKeyLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        pointsKeyLabel.text = "Redeem Stashcash"
        
        pointsValueLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)

        totalPayableKeyLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        totalPayableKeyLabel.text = "Total Payable Amount"
        
        totalPayableValueLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        checkBoxButton.isSelected = false
    }
    
    func updateAmount(payableAmount: Double? = nil, redeemPoints: Double? = nil) {
        if let amount = payableAmount {
            self.payableAmount = amount
        }
        
        if let points = redeemPoints {
            self.redeemablePoints = points
        }
        
        updateText()
    }
    
    private func updateText() {
        payableValueLabel.text = "\(self.payableAmount)".formatCurrency

        if checkBoxButton.isSelected {
            pointsValueLabel.text = "\(self.redeemablePoints)".formatCurrency
            totalPayableValueLabel.text = "\(self.payableAmount - self.redeemablePoints)".formatCurrency
        }
        else {
            pointsValueLabel.text = "\(self.totalRedeemPoints)".formatCurrency
            totalPayableValueLabel.text = "\(self.payableAmount)".formatCurrency
        }
        
        notifyUpdate()
    }
    
    private func notifyUpdate() {
        if checkBoxButton.isSelected {
            self.delegate?.checkboxAction(finalAmount: self.payableAmount - self.redeemablePoints, isSelected: checkBoxButton.isSelected)
        }
        else {
            self.delegate?.checkboxAction(finalAmount: self.payableAmount, isSelected: checkBoxButton.isSelected)
        }
    }
    
    @IBAction func checkBoxButtonClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
        payableView.isHidden = !checkBoxButton.isSelected
        totalPayableView.isHidden = !checkBoxButton.isSelected
        
        updateText()
    }
}
