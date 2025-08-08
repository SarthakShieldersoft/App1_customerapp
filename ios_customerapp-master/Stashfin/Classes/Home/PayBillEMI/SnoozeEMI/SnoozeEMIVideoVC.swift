//
//  SnoozeEMIVideoVC.swift
//  Stashfin
//
//  Created by Mac New on 27/10/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class SnoozeEMIVideoVC: UIViewController {
    
    @IBOutlet weak var applybuttonView: NextButtonView!
    @IBOutlet weak var sharebuttonView: NextButtonView!
    @IBOutlet var playerView: YTPlayerView!
    @IBOutlet weak var staticLavel: UILabel!
    
    private let SHARE_ID    = 1001
    private let APPLY_ID    = 1002
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.SNOOZE_EMI_VIDEO.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Snooze My EMI", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        sharebuttonView.isHidden = true
        applybuttonView.isHidden = true
        
        sharebuttonView.setProperties(nextBtnTitle: "Share Video", delegate: self, tag: SHARE_ID)
        applybuttonView.setProperties(nextBtnTitle: "Apply", delegate: self, tag: APPLY_ID)
        
        sharebuttonView.nextButton.setTitleColor(Color.DARK_RED, for: .normal)
        sharebuttonView.nextButton.layer.borderColor = Color.DARK_RED.cgColor
        sharebuttonView.nextButton.backgroundColor = .white
        
        staticLavel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        staticLavel.textColor = Color.DARK_RED
        staticLavel.text = "Watch the video before you decide to opt for EMI moratorium."
        
        let playerVariable: [String: AnyObject] = [
                                                   "controls"       : 0 as AnyObject,
//                                                   "modestbranding" : 1 as AnyObject, //not working
                                                   "playsinline"    : 1 as AnyObject,
                                                   "rel"            : 0 as AnyObject, //deprecated
//                                                   "showinfo"       : 0 as AnyObject, //deprecated
//                                                   "autoplay"       : 1 as AnyObject, //not working
                                                    ]

        //https://developers.google.com/youtube/player_parameters#release_notes_08_23_2018
        
        self.playerView.load(withVideoId: "itbN8jOCg8k", playerVars: playerVariable)
        self.playerView.delegate = self
        
        // Delay execution of my block for 2 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) { [weak self] in
            guard let self = self else {
                return
            }
            
            DispatchQueue.main.async {
                self.playerView.playVideo()
            }
        }
    }
}

extension SnoozeEMIVideoVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if tag == SHARE_ID {
            //Share
            let textToShare = ["Check out this video about Stashfin EMI moratorium policy https://youtu.be/itbN8jOCg8k"]
            let activityViewController = UIActivityViewController(activityItems: textToShare, applicationActivities: nil)
            activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
            self.present(activityViewController, animated: true, completion: nil)
        }
        else if tag == APPLY_ID {
            //Apply
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SnoozeMyEMIVC", storyboardName: Storyboard.HOME), animated: true)
        }
    }
}

extension SnoozeEMIVideoVC: YTPlayerViewDelegate {
    func playerView(_ playerView: YTPlayerView, didChangeTo state: YTPlayerState) {
        print("state is = ", state)
        
        if state == .ended {
            sharebuttonView.isHidden = false
            applybuttonView.isHidden = false
        }
    }
}



