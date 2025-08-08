//
//  CustomSwitchView.swift
//  Stashfin
//
//  Created by Kshitij Negi on 30/01/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol CustomSwitchViewDelegate {
    func didTapOnSwitch(switchButton : UISwitch ,tagValue : Int)
}

class CustomSwitchView : UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var leftImageView: UIImageView!
    @IBOutlet weak var switchView: UISwitch!
    @IBOutlet weak var titleLbl: UILabel!
    
    var delegate : CustomSwitchViewDelegate?
    var tagValue : Int =  1000
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomSwitchView", owner: self, options: nil)
        containerView.fixInView(self)
        switchView.addTarget(self, action: #selector(onSwitchValueChanged), for: .valueChanged)
        self.layer.masksToBounds = true
    }
    
    func setProperties(title: String, imageName : String ,  switchIsSelected : String = "0", delegate : CustomSwitchViewDelegate , tag : Int = 1000) {
        self.delegate = delegate
        self.backgroundColor = Color.LIGHTER_GRAY
        tagValue = tag
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        titleLbl.text = title
        leftImageView.image = UIImage(named: imageName)
        if switchIsSelected.lowercased() == "1"{
            switchView.isOn = true
        }else{
            switchView.isOn = false
        }
    }
    
    func getStateOfSwictButton() -> Bool {
        return switchView.isOn
    }
    
    @objc func onSwitchValueChanged(_ switchButton: UISwitch) {
        delegate?.didTapOnSwitch(switchButton : switchButton, tagValue: self.tagValue)
        switchView.isOn = !switchView.isOn
    }
    
}
