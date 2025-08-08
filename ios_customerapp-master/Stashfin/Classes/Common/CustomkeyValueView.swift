//
//  CustomkeyValueView.swift
//  Stashfin
//
//  Created by Mac on 11/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class CustomkeyValueView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var contentViewHeight: NSLayoutConstraint!

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomkeyValueView", owner: self, options: nil)
        containerView.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(title: String, value: String, index: Int, alternateBgColor: UIColor) {
        
        if value.isEmpty {
            //If we want to display some text
            containerView.backgroundColor = .white
        }
        else {
            containerView.backgroundColor = (index % 2) == 0 ? .white : alternateBgColor
        }

        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        titleLabel.text = title
        
        valueLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        valueLabel.text = value
    }
    
    override func layoutSubviews() {
        
        let heightOfTitle = self.titleLabel.text!.heightOfStringWithWidth(width: self.titleLabel.frame.width, font: self.titleLabel.font) + 20
        let heightOfValue = self.valueLabel.text!.heightOfStringWithWidth(width: self.valueLabel.frame.width, font: self.valueLabel.font) + 20

        contentViewHeight.constant = max(heightOfTitle, heightOfValue)
    }
}
