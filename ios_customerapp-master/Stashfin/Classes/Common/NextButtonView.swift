//
//  NextButtonView.swift
//  Stashfin
//
//  Created by Mac on 09/01/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit

protocol NextButtonDelegate {
    func nextButtonAction(tag: Int)
}

class NextButtonView: UIView {
    
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var nextButtonWidth: NSLayoutConstraint!

    private var delegate: NextButtonDelegate?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("NextButtonView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(nextBtnTitle: String = "Next", nextBtnTitleColor: UIColor = .white, buttonBGColor: UIColor = Color.DARK_RED, delegate: NextButtonDelegate? = nil, tag: Int = 100, isEnabled: Bool = true) {
        
        self.backgroundColor = .clear
        self.layer.masksToBounds = true
        self.nextButton.tag = tag
        enableButton(isEnabled: isEnabled, buttonBGColor: buttonBGColor)
        nextButton.setTitle(nextBtnTitle, for: .normal)
        nextButton.setTitleColor(nextBtnTitleColor, for: .normal)
        self.delegate = delegate
    }
    
    func enableButton(isEnabled: Bool = true, buttonBGColor: UIColor = Color.DARK_RED) {
        nextButton.setRoundButtonProperties(isEnabled: isEnabled, buttonBGColor: buttonBGColor)
    }
    
    func updateWidthConstraint(multiplier: CGFloat) {
        self.nextButtonWidth = self.nextButtonWidth.changeMultiplier(multiplier: multiplier)
    }
    
    func getButton() -> UIButton {
        return nextButton
    }
    
    @IBAction func doneButtonAction(_ sender: Any) {
        delegate?.nextButtonAction(tag: self.nextButton.tag)
    }
    
    func setLeftImageAndRightLabel(imgName:String) {
        imgView.image = UIImage(named: imgName)
    }
}
