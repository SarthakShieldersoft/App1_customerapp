//
//  FreeLOCCardView.swift
//  Stashfin
//
//  Created by Mac on 10/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol FreeLOCCardDelegate {
    func freeLOCButtonAction()
}

class FreeLOCCardView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    private var delegate: FreeLOCCardDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("FreeLOCCardView", owner: self, options: nil)
        containerView.fixInView(self)
        
        cardImageView.setCornerRadius(radius: 10)
    }
    
    func setProperties(delegate: FreeLOCCardDelegate? = nil) {
        self.delegate = delegate
    }
    
    @IBAction func nextButtonClicked(_ sender: Any) {
        self.delegate?.freeLOCButtonAction()
    }
}
