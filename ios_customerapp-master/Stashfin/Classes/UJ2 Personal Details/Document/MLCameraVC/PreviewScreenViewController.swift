//
//  PreviewScreenViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 12/10/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit


protocol PreviewScreenViewControllerDelegate {
    func didTapOnSubmit(photo : UIImage)
}

class PreviewScreenViewController: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var takeSelfeButton: NextButtonView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var containerTitleLbl: UILabel!
    @IBOutlet weak var submitButton: NextButtonView!
    @IBOutlet weak var retryButton: NextButtonView!
    @IBOutlet weak var takeSelfeButtonConstant: NSLayoutConstraint!
    @IBOutlet weak var containerViewHeight: NSLayoutConstraint!
    
    private var restrictLivelinessTasks: Bool?
    var delegate : PreviewScreenViewControllerDelegate?
    private var attempts = 1
    private var selfieImage : UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "", showRightMenu: true, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Profile")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        else if let header =  CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(restrictLivelinessTasks: Bool?) {
        self.restrictLivelinessTasks = restrictLivelinessTasks
    }

    private func doInitialConfigurations() {
        titleLbl.text = "Please take selfie from here"
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        titleLbl.textColor = UIColor.black
        containerTitleLbl.text = "1/3 \n 3 attempts left"
        containerTitleLbl.textColor = Color.DARK_RED
        takeSelfeButton.setProperties(nextBtnTitle: "Take Selfie", delegate: self, tag: 2001 ,isEnabled: true)
        retryButton.setProperties(nextBtnTitle: "RETRY", delegate: self , tag: 2002)
        submitButton.setProperties(nextBtnTitle: "SUBMIT", delegate: self , tag: 2003)
        containerView.isHidden = true
        retryButton.setCornerRadius(radius: 15)
        submitButton.setCornerRadius(radius: 15)
    }
}

extension PreviewScreenViewController : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if tag == 2001 || tag == 2002 {
            let storyBoard : UIStoryboard = UIStoryboard(name: Storyboard.USERJ2, bundle:nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "CameraViewController") as! CameraViewController
            vc.setData(restrictLivelinessTasks: self.restrictLivelinessTasks)
            vc.delegate = self
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
        else if tag == 2003 {
            if let photo = selfieImage {
                delegate?.didTapOnSubmit(photo:photo)
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
}

extension PreviewScreenViewController : CameraViewControllerDelegate {
    func didCapturePhoto(photo: UIImage) {
        imgView.image = photo
        selfieImage = photo
        
#if SENTINEL
        titleLbl.text = "Captured selfie should not be blurred and it should be correct and clean"

#elseif STASHFIN
        titleLbl.text = "Captured selfie should be clean, loan may be rejected due to blurred or incorrect selfie"
#endif
        
        if attempts == 3 {
            retryButton.isHidden = true
            containerTitleLbl.text = "3/3"
            return
        }
        takeSelfeButton.isHidden = false
        takeSelfeButtonConstant.constant = 0
        containerView.isHidden = false
        containerViewHeight.constant = 170
        containerTitleLbl.text = "\(attempts)/3 \n \n \(3 - attempts) attempts left"
        attempts += 1
    }
}
