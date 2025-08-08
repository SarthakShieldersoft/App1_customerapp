//
//  CustomActionSheetPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 01/12/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

protocol CustomActionSheetPopUpDelegate{
    func didTapOnCrossButtonPopup(tag : Int)
    func didTapOnDoneButtonPopup(tag : Int)
}

class CustomActionSheetPopUp : UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var titlelbl: UILabel!
    @IBOutlet weak var nxtButton : NextButtonView!

    var delegate : CustomActionSheetPopUpDelegate?
    let vModel = CustomActionSheetPopUpVM()
    
    override func layoutSubviews() {
        super.layoutSubviews()
        popupView.round(corners: [.topLeft,.topRight] , cornerRadius: 30)
        popupView.setShadow(radius: 30)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat , delegate : CustomActionSheetPopUpDelegate?) {
        self.delegate =  delegate
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        titlelbl.attributedText = vModel.getAttributedText()
        nxtButton.setProperties(nextBtnTitle: vModel.getButtonText() , delegate: self)
    }
    
    @IBAction private func BgButtonAction(sender : UIButton) {
        delegate?.didTapOnCrossButtonPopup(tag: sender.tag)
    }
    
    @IBAction private func crossButtonAction(sender : UIButton){
        delegate?.didTapOnCrossButtonPopup(tag: sender.tag)
    }
}

extension CustomActionSheetPopUp : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnDoneButtonPopup(tag: tag)
    }
    
}
