//
//  UJ2PDTopTabView.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class UJ2PDTopTabView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var button1: UIButton!
    @IBOutlet weak var button2: UIButton!
    @IBOutlet weak var button3: UIButton!
    @IBOutlet weak var button4: UIButton!
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("UJ2PDTopTabView", owner: self, options: nil)
        containerView.fixInView(self)
        containerView.backgroundColor = Color.DARK_RED
        self.layer.masksToBounds = true
    }
    
    func setProperties(selectedOption: Int = 0) {
        let btnArray = [button1, button2, button3, button4]
        
        for (index, item) in btnArray.enumerated() {
            item?.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)

            if index <= selectedOption {
                item?.setBackgroundImage(UIImage(named: "ButtonBottomWhite"), for: .normal)
            }
        }
    }
    
}
