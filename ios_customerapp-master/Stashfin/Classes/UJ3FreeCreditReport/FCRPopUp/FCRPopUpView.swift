//
//  FCRPopUpView.swift
//  Stashfin
//
//  Created by Kshitij Negi on 18/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

protocol FCRPopUpViewDelegate  {
    func didTapOnApplyButton(tag : Int)
    func didTapOnCloseButton(tag : Int)
}

class FCRPopUpView: UIView {
    @IBOutlet  fileprivate weak var titleLbl : UILabel!
    @IBOutlet  fileprivate weak var applyButton : UIButton!
    @IBOutlet var containerView: UIView!
    @IBOutlet var bgButton: UIButton!
    private var delegate: FCRPopUpViewDelegate?
    
     func doInitialConfigurations(width: CGFloat, height: CGFloat) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        titleLbl.textColor = UIColor.black
        containerView.layer.masksToBounds = true
        containerView.layer.cornerRadius = 15
        applyButton.backgroundColor = Color.DARK_RED
        applyButton.setCornerRadius(radius: 15)
        applyButton.setTitle("Apply", for: .normal)
        applyButton.setTitle("Apply", for: .selected)
        applyButton.setTitleColor(UIColor.white, for: .normal)
        applyButton.titleLabel?.font = CustomFont.shared().GETFONT_BOLD(16)

    }
    
    func configureView(delegate : FCRPopUpViewDelegate ){
        self.delegate = delegate
        titleLbl.text = "Apply For Stashfin Credit Line Card!"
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
    
    @IBAction func bgButtonClicked(_ sender: UIButton) {
        self.alpha = 0
        delegate?.didTapOnCloseButton(tag: sender.tag)
    }

    @IBAction func closeButtonClicked(_ sender: UIButton) {
        self.alpha = 0
        delegate?.didTapOnCloseButton(tag: sender.tag)
    }
    
    @IBAction func applyButtonClicked(_ sender: UIButton) {
        self.alpha = 0
        delegate?.didTapOnApplyButton(tag: sender.tag)
    }
}
