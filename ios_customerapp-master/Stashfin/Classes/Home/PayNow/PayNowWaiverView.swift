//
//  PayNowWaiverView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 02/05/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol PayNowWaiverViewDelegate {
    func checkBoxActionAmnt(isSelected: Bool, amount: Double)
}
class PayNowWaiverView: UIView {
    
    @IBOutlet weak var errorLbl: UILabel!
    @IBOutlet weak var waiverTopLbl: UILabel!
    @IBOutlet weak var waiverCheckBoxBtn: UIButton!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var waiverCardView: UIView!
    @IBOutlet weak var waiverSubtitleLbl: UILabel!
    
    private var countDownTimer: Timer?
    private var delegate: PayNowWaiverViewDelegate?
    private var amount: Double = 0
    private var error = false
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PayNowWaiverView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(amount: Double, timer: Double, delegate: PayNowWaiverViewDelegate? = nil) {
        self.delegate = delegate
        self.amount = amount
        
        setCardProperties(card: waiverCardView)
        waiverCheckBoxBtn.setCheckboxProperties()
        
        waiverTopLbl.text = "Congratulations! Avail Waiver Amount"
        waiverTopLbl.textColor = .darkGray
        waiverTopLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        var countDown = timer
        
        countDownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            // Decrement the counter and update the label on the main thread
            DispatchQueue.main.async {
                countDown -= 1
                self?.setWaiverTimer(amount: amount, timer: countDown)
                
                // Stop the timer and display a message when the counter reaches 0
                if countDown <= 0 {
                    self?.countDownTimer?.invalidate()
                }
            }
        }
        
        errorLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        errorLbl.textColor = Color.DARK_RED
    }
    
    private func setWaiverTimer(amount: Double, timer: Double) {
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSAttributedString(string: "\(amount)".formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_BOLD(32), .foregroundColor: Color.DARK_BLUE]))
        attributedText.append(NSAttributedString(string: "\n\nOffer ends in\n\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(15), .foregroundColor: UIColor.darkGray]))
        
        attributedText.append(NSAttributedString(string: convertSecondsToDays(countdown: Int(timer)), attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18), .foregroundColor: Color.DARK_BLUE]))
        
        waiverSubtitleLbl.attributedText = attributedText
    }
    
    func showError(show: Bool){
        errorLbl.text = show ? "Waiver offer is not applicable on partial payment." : ""
        error = show
        
        handleError()
    }
    
    private func handleError() {
        if error {
            waiverCheckBoxBtn.isSelected = false
            delegate?.checkBoxActionAmnt(isSelected: waiverCheckBoxBtn.isSelected, amount: 0)
        }else {
            waiverCheckBoxBtn.isSelected = !waiverCheckBoxBtn.isSelected
            delegate?.checkBoxActionAmnt(isSelected: waiverCheckBoxBtn.isSelected, amount: amount)
        }
    }
    
    private func convertSecondsToDays(countdown: Int) -> String {
        let day = countdown / (24 * 3600)
        var temp = countdown % (24 * 3600)
        let hour = temp / 3600
        temp %= 3600
        let minutes = temp / 60
        temp %= 60
        let seconds = temp
        let dayText = day > 1 ? "days" : "day"
        return "\(day > 0 ? "\(day) \(dayText) : " : "")\(hour > 0 ? "\(hour) hr : " : "")\(minutes > 0 ? "\(minutes) min : " : "")\(seconds) sec"
    }
    
    private func setCardProperties(card: UIView){
        card.layer.borderColor = Color.PAY_NOW_BORDER.cgColor
        card.layer.borderWidth = 2
        card.setCornerRadius(radius: 13)
        card.setShadow(radius: 2)
    }
    
    deinit {
        // Stop the timer when the view controller is deallocated
        countDownTimer?.invalidate()
    }
    
    @IBAction func checkBoxBtnAction(_ sender: Any) {
        handleError()
    }
}
