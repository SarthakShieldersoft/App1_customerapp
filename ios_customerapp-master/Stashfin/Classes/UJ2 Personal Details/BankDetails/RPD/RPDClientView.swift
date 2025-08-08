//
//  RPDClientView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 01/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit


protocol RPDClientViewDelegate {
    func upiButtonAction(tag: Int)
}

class RPDClientView: UIView {
    @IBOutlet var customContainerVw: UIView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var UPIIcon: UIImageView!

    private var delegate: RPDClientViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("RPDClientView", owner: self, options: nil)
        customContainerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(image: String, title: String, tag: Int, delegate: RPDClientViewDelegate){
        self.tag = tag
        self.delegate = delegate
        
        UPIIcon.image = UIImage(named: image)
        UPIIcon.setCornerRadius(radius: 30)
        
        titleLbl.text = title
        titleLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
    }
    
    @IBAction func UPIButtonAction(_ sender: Any) {
        self.delegate?.upiButtonAction(tag: self.tag)
    }
}
