//
//  CameraOverlayView.swift
//  Stashfin
//
//  Created by Mac on 20/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation

protocol CameraOverlayDelegate {
    func captureButtonAction()
    func closeButtonAction()
}

class CameraOverlayView: UIView {
    @IBOutlet weak var takePictureButton: NextButtonView!
    @IBOutlet weak var msgLbl: UILabel!
    
    private var delegate: CameraOverlayDelegate?
    
    func setProperties(width: CGFloat, height: CGFloat, delegate: CameraOverlayDelegate){
        self.delegate = delegate
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        msgLbl.text = "Please keep your PAN card in center"
        msgLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        
        takePictureButton.setProperties(nextBtnTitle: "Capture", delegate: self)
    }
    
    @IBAction func closeButtonAction(_ sender: Any) {
        self.delegate?.closeButtonAction()
    }
}

extension CameraOverlayView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.delegate?.captureButtonAction()
    }
}
