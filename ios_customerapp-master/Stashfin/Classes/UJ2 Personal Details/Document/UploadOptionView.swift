//
//  UploadOptionView.swift
//  Stashfin
//
//  Created by Mac on 06/03/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol UploadOptionDelegate {
    func openGallery(index: Int)
    func openDocumentDirectory(index: Int)
}

class UploadOptionView: UIView {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var documentButton: UIButton!
    @IBOutlet weak var galleryButton: UIButton!
    @IBOutlet weak var popupView: UIView!
    
    private var delegate: UploadOptionDelegate?
    private var index: Int!
    
    
    func setProperties(width: CGFloat, height: CGFloat, delegate: UploadOptionDelegate, showCameraOption: Bool = false) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        // Do any additional setup after loading the view.
        self.delegate = delegate
        
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        
        popupView.layer.cornerRadius = 8
        
        self.setButtonProperties(button: galleryButton, title: "Gallery", image: "galleryicon")

        self.setButtonProperties(button: documentButton, title: showCameraOption ? "Camera" : "Document", image:  showCameraOption ? "cameraicon" : "doc_new")
    }
    
    func setIndex(index: Int) {
        self.index = index
    }
    
    func setButtonProperties(button: UIButton, title: String, image: String) {
        button.setShadow()
        button.setTitle(title, for: .normal)
        button.setImage(UIImage(named: image), for: .normal)
        button.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        button.titleLabel?.numberOfLines = 2
        button.setAlignmentOfButton(isTab: false)
    }
    
    @IBAction func galleryButtonAction(_ sender: Any) {
        closeButton.sendActions(for: .touchUpInside)
        delegate?.openGallery(index: index)
    }
    
    @IBAction func documentButtonAction(_ sender: Any) {
        closeButton.sendActions(for: .touchUpInside)
        delegate?.openDocumentDirectory(index: index)
    }
    
    @IBAction func closeButtonAction(_ sender: Any) {
        self.alpha = 0
    }
}
