//
//  KeyValueInfoCheckCustomView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 16/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol KVCCustomViewDelegate {
    func infoButtonAction(tag: Int)
    func checkBoxAction(tag: Int,isSelected: Bool)
}

class KeyValueInfoCheckCustomView: UIView {
    
    @IBOutlet weak var separatorLbl: UILabel!
    @IBOutlet weak var infoBtnWidthConstraint: NSLayoutConstraint!
    @IBOutlet weak var infoBtn: UIButton!
    @IBOutlet weak var checkBoxBtn: UIButton!
    @IBOutlet weak var trailingLbl: UILabel!
    @IBOutlet weak var leadingLbl: UILabel!
    @IBOutlet var containerVw: UIView!
    
    private var delegate: KVCCustomViewDelegate?
    private var chargesType : ChargeType?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("KeyValueInfoCheckCustomView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(leadingText: String, trailingText: String, type: ChargeType, isAmountBold: Bool?, showInfoBtn: Bool?, delegate: KVCCustomViewDelegate?, showCheckBox: Bool?, isCheckBoxSelected: Bool? = true, infoTag:Int?, checkBoxTag:Int?, separatorHide: Bool?){
        leadingLbl.text = leadingText
        trailingLbl.text = trailingText
        
        leadingLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        trailingLbl.textColor = (isAmountBold ?? false) ? .black : .darkGray
        trailingLbl.font = (isAmountBold ?? false) ? CustomFont.shared().GETFONT_BOLD(16) : CustomFont.shared().GETFONT_REGULAR(16)
        
        infoBtnWidthConstraint.constant = (showInfoBtn ?? false) ? 20 : 0
        
        checkBoxBtn.setCheckboxProperties(isSelected: isCheckBoxSelected ?? true)
        checkBoxBtn.isHidden = !(showCheckBox ?? false)
        
        separatorLbl.isHidden = separatorHide ?? false
        
        self.delegate = delegate
        self.chargesType = type
        
        infoBtn.tag = infoTag ?? 9999
        checkBoxBtn.tag = checkBoxTag ?? 9999
    }
    
    func hideSeparator(hide:Bool){
        separatorLbl.isHidden = hide
    }
    
    func setTrailingText(text: String){
        trailingLbl.text = text
    }
    
    func getChargesType() -> ChargeType {
        return chargesType ?? ChargeType.Default
    }
    
    func getCheckBox() -> UIButton {
        return checkBoxBtn
    }
    
    func showInfoBtn(show: Bool){
        infoBtnWidthConstraint.constant = show ? 20 : 0
    }
    
    @IBAction func onPressCheckBoxBtn(_ sender: Any) {
        checkBoxBtn.isSelected = !checkBoxBtn.isSelected
        delegate?.checkBoxAction(tag: self.checkBoxBtn.tag, isSelected: checkBoxBtn.isSelected)
    }
    
    @IBAction func onPressInfoBtn(_ sender: Any) {
        delegate?.infoButtonAction(tag: self.infoBtn.tag)
    }
}
