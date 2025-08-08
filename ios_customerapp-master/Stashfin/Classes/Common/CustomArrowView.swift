//
//  CustomArrayView.swift
//  Stashfin
//
//  Created by Kshitij Negi on 30/01/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

protocol CustomArrowViewDelegate {
    func didTapOnArrow(tagValue : Int)
}

class CustomArrowView : UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var leftImageView: UIImageView!
    @IBOutlet weak var rightImageView: UIImageView!
    @IBOutlet weak var titleLbl: UILabel!
    
    private var delegate : CustomArrowViewDelegate?
    var tagValue  = 1000
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomArrowView", owner: self, options: nil)
        containerView.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(title: String, delegate: CustomArrowViewDelegate , imageName : String ,  switchIsSelected : Bool = false , tagValue : Int = 1000) {
        self.backgroundColor = Color.LIGHTER_GRAY
        self.delegate = delegate
        self.tagValue = tagValue
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        titleLbl.text = title
        leftImageView.image = UIImage(named: imageName)
    }
    
    @IBAction private func didTapOnArrow() {
        delegate?.didTapOnArrow(tagValue: self.tagValue)
        
    }
}
