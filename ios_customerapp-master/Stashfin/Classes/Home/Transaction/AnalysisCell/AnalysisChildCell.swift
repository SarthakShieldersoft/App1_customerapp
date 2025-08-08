//
//  AnalysisChildCell.swift
//  Stashfin
//
//  Created by Mac New on 21/10/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class AnalysisChildCell: UITableViewCell {

    @IBOutlet weak var analysisLabel: UILabel!
    @IBOutlet weak var countLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var colorView: UIView!

    func setProperties(category: String, txn_counts: String, amount: String, lineColor: UIColor) {
        self.backgroundColor = .white
        self.selectionStyle = .none
        self.accessoryType = .none
    
        analysisLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        countLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        amountLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)

        analysisLabel.textColor = .black
        countLabel.textColor = .gray
        amountLabel.textColor = Color.DARK_RED
        colorView.backgroundColor = lineColor

        analysisLabel.text = category
        countLabel.text = "Count: \(txn_counts)"
        amountLabel.text = amount.formatCurrency
    }
}
