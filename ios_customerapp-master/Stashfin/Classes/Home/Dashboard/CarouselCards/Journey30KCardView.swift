//
//  Journey30KCardView.swift
//  Stashfin
//
//  Created by Mac on 04/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol Journey30KCardDelegate {
    func buttonAction(tag: Int)
}

class Journey30KCardView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var staticLabel: UILabel!

    @IBOutlet weak var bgButton: UIButton!
    
    private var delegate: Journey30KCardDelegate?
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
        Bundle.main.loadNibNamed("Journey30KCardView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(line1: String, line2: String, cardImage: String, delegate: Journey30KCardDelegate? = nil, tag: Int = 10000) {
        cardImageView.image = UIImage(named: cardImage)
        
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: line1,
                                                              attributes:[.font: CustomFont.shared().GETFONT_BOLD(18),
                                                                          .foregroundColor: UIColor.white]))
        
        if !line2.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "\n"+line2,
                                                                  attributes: [.font: CustomFont.shared().GETFONT_BOLD(30),
                                                                               .foregroundColor: UIColor.white]))
        }
            
        staticLabel.attributedText = fullAttributedString
        self.delegate = delegate
        self.buttonTag = tag
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        delegate?.buttonAction(tag: self.buttonTag)
    }
}
