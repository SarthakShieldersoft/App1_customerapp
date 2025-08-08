//
//  VideoPopup.swift
//  Stashfin
//
//  Created by Mac New on 16/12/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol VideoPopupDelegate {
    func videoClosed(pageName: NeedHelpPage, completionStatus: Bool)
}

class VideoPopup: UIView {

    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet var playerView: YTPlayerView!
    
    private var videoCompletionStatus = false
    private var delegate: VideoPopupDelegate?
    private var pageName: NeedHelpPage?
    
    func setProperties(width: CGFloat, height: CGFloat, videoURL: String, delegate: VideoPopupDelegate? = nil, pageName: NeedHelpPage? = nil) {
        
        self.delegate = delegate
        self.pageName = pageName
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        let playerVariable: [String: AnyObject] = [
                                                   "controls"       : 0 as AnyObject,
//                                                   "modestbranding" : 1 as AnyObject, //not working
                                                   "playsinline"    : 1 as AnyObject,
                                                   "rel"            : 0 as AnyObject, //deprecated
//                                                   "showinfo"       : 0 as AnyObject, //deprecated
//                                                   "autoplay"       : 1 as AnyObject, //not working
                                                    ]

        //https://developers.google.com/youtube/player_parameters#release_notes_08_23_2018
        
        self.playerView.load(withVideoId: videoURL.replacingOccurrences(of: "https://youtu.be/", with: ""), playerVars: playerVariable)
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
    
    func showPopup() {
        
        self.alpha = 1
        playerView.alpha = 0
        
        UIView.animate(withDuration: 0.4) {
            self.playerView.alpha = 1
        }
    }
    
    @IBAction func cancelButtonClicked(_ sender: Any) {
        self.alpha = 0
        self.playerView.stopVideo()
        
        if let delegate = delegate, let pageName = self.pageName {
            delegate.videoClosed(pageName: pageName, completionStatus: self.videoCompletionStatus)
        }
    }
}

extension VideoPopup: YTPlayerViewDelegate {
    func playerView(_ playerView: YTPlayerView, didChangeTo state: YTPlayerState) {

        self.videoCompletionStatus = (state == .ended)
    }
}
