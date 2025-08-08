//
//  OtherCardView.swift
//  Stashfin
//
//  Created by Mac on 10/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol OtherCardDelegate {
    func buttonActionCallBack(tag: Int)
}

class OtherCardView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var infoImageHeight: NSLayoutConstraint!
    @IBOutlet weak var lockImageHeight: NSLayoutConstraint!

    @IBOutlet weak var nextArrowButton: UIButton!
    @IBOutlet weak var nextArrowButtonHeight: NSLayoutConstraint!
    
    private var delegate: OtherCardDelegate?
    private var buttonTag: Int!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("OtherCardView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(title: String, showInfo: Bool = false, showNext: Bool = false, showLock: Bool = false, delegate: OtherCardDelegate? = nil, tag: Int = 10000) {
        staticLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        
        staticLabel.text = title
        self.delegate = delegate
        self.buttonTag = tag
        
        nextArrowButton.layer.cornerRadius = 15

        lockImageHeight.constant = showLock ? 30 : 0
        infoImageHeight.constant = showInfo ? 30 : 0
        nextArrowButtonHeight.constant = showNext ? 30 : 0
    }
    
    @IBAction func nextArrowButtonClicked(_ sender: Any) {
        delegate?.buttonActionCallBack(tag: self.buttonTag)
    }
}
