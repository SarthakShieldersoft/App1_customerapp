//
//  RecommendationButtonTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol  RecommendationButtonTableViewCellDelegate{
    func didTapOnApplyButon(tag : Int)
}

class RecommendationButtonTableViewCell: UITableViewCell {

    @IBOutlet weak var buttonView : NextButtonView!
    var delegate : RecommendationButtonTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    func configureCell(delegate : RecommendationButtonTableViewCellDelegate) {
        self.delegate = delegate
        buttonView.setProperties(nextBtnTitle: "Apply Now", delegate: self, tag: 1200, isEnabled: true)
    }
}

extension RecommendationButtonTableViewCell : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnApplyButon(tag: tag)
    }
}
