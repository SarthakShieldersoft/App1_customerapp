//
//  ButtonTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit
protocol ButtonTableViewCellDelegate {
    func didTapOnAppyNowButton(tag: Int)
}
class ButtonTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var buttonView : NextButtonView!
    var delegate : ButtonTableViewCellDelegate?
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        
    }
    
    func configureCell(buttonTitle : String){
        buttonView.setProperties(nextBtnTitle: buttonTitle, delegate: self, tag: 1000, isEnabled: true)
    }
}

extension ButtonTableViewCell : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnAppyNowButton(tag: tag)
    }
}
