//
//  CheckMarkCustomView.swift
//  Stashfin
//
//  Created by Kshitij Negi on 30/11/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
import UIKit

class CheckMarkCustomView : UIView {
    
    @IBOutlet weak var containerView : UIView!
    
    @IBOutlet weak var imagView : UIImageView!
    @IBOutlet weak var titleLbl : UILabel!

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CheckMarkCustomView", owner: self, options: nil)
        containerView.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(imageName: String, title: String) {
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        titleLbl.textColor = UIColor.black
        titleLbl.text = title

        imagView.image = UIImage(named: imageName)
    }
    
    func setPropertiesWithAttributedText(imageName: String? = "", attributedTitle: NSAttributedString, imageUrl: String? = nil) {
        titleLbl.attributedText = attributedTitle
        
        if let imageUrl = imageUrl {
            imagView.sd_setImage(with: URL(string: imageUrl), placeholderImage: UIImage(named: "credit_shield_new"))
        }
        else if let imageName = imageName, !imageName.isEmpty {
            imagView.image = UIImage(named: imageName)
        }
    }
}
