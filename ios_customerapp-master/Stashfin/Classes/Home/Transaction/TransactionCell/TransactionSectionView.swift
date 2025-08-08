//
//  TransactionSectionView.swift
//  Stashfin
//
//  Created by Mac New on 21/10/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class TransactionSectionView: UITableViewHeaderFooterView {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var bgView: UIView!

    func setProperties(title: String, bgColor: UIColor = .white) {
        self.tintColor = bgColor
        self.backgroundColor = bgColor
        self.bgView.backgroundColor = bgColor

        titleLabel.textAlignment = .left
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        titleLabel.textColor = .white
        titleLabel.text = title
    }
}
