//
//  RadioButtonCardView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 19/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol RadioButtonCardViewDelegate{
    func radioBtnSelected(tag: Int)
}

class RadioButtonCardView: UIView {
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var bgBtn: UIButton!
    @IBOutlet weak var radioBtn: UIButton!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var textLbl: UILabel!
    
    private var delegate: RadioButtonCardViewDelegate?
    private var amount: Double?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("RadioButtonCardView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(text: String, tag: Int, amnt:Double, delegate: RadioButtonCardViewDelegate? = nil){
        textLbl.text = text
        self.amount = amnt
        textLbl.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        radioBtn.setImage(UIImage(named: "radio_btn"), for: .normal)
        radioBtn.setImage(UIImage(named: "radio_btn_selected"), for: .selected)
        cardView.setCornerRadius(radius: 10)
        cardView.setShadow(radius: 2)
        
        self.delegate = delegate
        self.tag = tag
    }
    
    func getAmount() -> Double {
        if let amount = amount {
            return amount
        }
        return 0
    }
    
    func getTag() -> Int {
        return tag
    }
    
    func getButton() -> UIButton {
        return radioBtn
    }
    
    @IBAction func bgBtnAction(_ sender: Any) {
        if !radioBtn.isSelected {
            radioBtn.isSelected = !radioBtn.isSelected
            delegate?.radioBtnSelected(tag: self.tag)
        }
    }
}
