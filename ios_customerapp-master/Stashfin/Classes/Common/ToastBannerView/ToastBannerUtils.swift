//
//  ToastBannerUtils.swift
//  Stashfin
//
//  Created by iMac on 09/02/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class ToastBannerUtils: NSObject {
    
    private static var instance: ToastBannerUtils?
    
    static func shared() -> ToastBannerUtils{
        if instance == nil {
            instance = ToastBannerUtils()
        }
        return instance!
    }
    
    private var bannerView: ToastBannerView!
    
    func showBanner(msg: String, duration: Double? = nil) {
        
        if bannerView == nil {
            bannerView = .fromNib()
            AppDelegate.instance.window?.addSubview(bannerView)
            bannerView.setProperties()
            bannerView.alpha = 0
        }
        
        if !bannerView.isVisible {
            bannerView.showPopup(title: msg)
            
            if let duration = duration {
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    self.bannerView.closePopup()
                }
            }
        }
    }
    
    func hideBanner(msg: String = "") {
        if bannerView.isVisible {
            bannerView.closePopup(message: msg)
        }
    }
}
