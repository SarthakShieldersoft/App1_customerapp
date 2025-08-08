//
//  UPIClientView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 04/01/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class UPIClientView: UIView {
    @IBOutlet weak var statusImg: UIImageView!
    @IBOutlet var customContainerVw: UIView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var UPIIcon: UIImageView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("UPIClientView", owner: self, options: nil)
        customContainerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(image: String, title: String, status: Int){
        UPIIcon.sd_setImage(with: URL(string: image))
        
        titleLbl.text = title
        titleLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        statusImg.image = status == 1 ? UIImage(named: "check_green") : UIImage(named: "cross-2")
    }
}
