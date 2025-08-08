//
//  NotificationTVCell.swift
//  Stashfin
//
//  Created by Mac on 27/09/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol NotificationCellDelegate {
    func reloadCell()
}

class NotificationTVCell: UITableViewCell {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var bannerImageView: UIImageView!
    @IBOutlet weak var bannerImageViewHeight: NSLayoutConstraint!
    @IBOutlet weak var arrowButton: UIButton!
    @IBOutlet weak var arrowButtonHeight: NSLayoutConstraint!
    @IBOutlet weak var playVideoButton: UIButton!
    @IBOutlet weak var playVideoButtonHeight: NSLayoutConstraint!

    private var delegate: NotificationCellDelegate?
    private var videoURL = ""
    
    func setProperties(model: NotificationModel, delegate: NotificationCellDelegate? = nil, index: Int) {
        containerView.setCornerRadius()
        containerView.setShadow()

        containerView.backgroundColor = Color.LIGHTER_GRAY
        
        iconImageView.layer.cornerRadius = iconImageView.frame.width/2
        iconImageView.backgroundColor = StoredData.shared().getRandomColor(index: index)
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = model.title ?? ""

        descriptionLabel.font = CustomFont.shared().GETFONT_LIGHT(16)
        descriptionLabel.text = model.body ?? ""
        
        dateLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        dateLabel.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: model.create_date, outputFormat: "dd MMM yyyy")

        arrowButtonHeight.constant = 0
        bannerImageViewHeight.constant = arrowButton.isSelected ? 120 : 0
        bannerImageView.isHidden = !arrowButton.isSelected
        
        playVideoButtonHeight.constant = 0
        playVideoButton.isHidden = true

//        if !(model.video ?? "").isEmpty {
//            playVideoButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
//            playVideoButton.setTitleColor(.white, for: .normal)
//            playVideoButton.backgroundColor = Color.DARK_RED
//            playVideoButton.setTitle("Play Video", for: .normal)
//            playVideoButton.setImage(UIImage(named: "play_red_circle"), for: .normal)
//
//            //Delay execution so that button takes desired cell width
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                DispatchQueue.main.async {
//                    self.playVideoButton.round(corners: [.bottomLeft, .bottomRight], cornerRadius: 5.0)
//                }
//            }
//
//            videoURL = ""
//        }
        
        self.delegate = delegate
    }
    
    @IBAction func arrowButtonAction(_ sender: UIButton) {
        arrowButton.isSelected = !arrowButton.isSelected
        bannerImageView.isHidden = !arrowButton.isSelected
        bannerImageViewHeight.constant = arrowButton.isSelected ? 80 : 0
        delegate?.reloadCell()
    }
    
    @IBAction func videoButtonAction(_ sender: UIButton) {
        CommonHandler.shared().playVideo(url: videoURL)
    }
}


