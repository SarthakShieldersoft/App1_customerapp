//
//  OtherCardView.swift
//  Stashfin
//
//  Created by Mac on 10/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol NewVendorCardDelegate {
    func arrowButtonAction(tag: Int)
}

class NewVendorCardView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var nextArrowButton: UIButton!

    private var delegate: NewVendorCardDelegate?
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
        Bundle.main.loadNibNamed("NewVendorCardView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(delegate: NewVendorCardDelegate? = nil, tag: Int = 10000) {
        self.delegate = delegate
        self.buttonTag = tag
    }
    
    @IBAction func nextArrowButtonClicked(_ sender: Any) {
        delegate?.arrowButtonAction(tag: self.buttonTag)
    }
}
