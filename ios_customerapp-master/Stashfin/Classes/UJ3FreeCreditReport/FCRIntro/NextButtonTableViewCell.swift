//
//  NextButtonTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 06/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit
protocol NextButtonTableViewCellDelegate {
    func didTapOnContinueButton(tag: Int)
}
class NextButtonTableViewCell: UITableViewCell {

    @IBOutlet  fileprivate weak var buttonView : NextButtonView!
    
    var delegate : NextButtonTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    func setProperties(delegate  : NextButtonTableViewCellDelegate , title : String = "continue" ) {
        self.delegate = delegate
        buttonView.setProperties(nextBtnTitle: title , delegate: self, tag: 250, isEnabled: true)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }

}

extension NextButtonTableViewCell : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnContinueButton(tag: tag)
    }
}
