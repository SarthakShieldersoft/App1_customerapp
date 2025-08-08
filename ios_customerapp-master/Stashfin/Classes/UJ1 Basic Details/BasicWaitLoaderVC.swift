//
//  BasicWaitLoaderVC.swift
//  Stashfin
//
//  Created by Mac on 16/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class BasicWaitLoaderVC: UIViewController {
    
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var staticLabel2: UILabel!
    
    private var waitTime = 30
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.activityIndicator.transform = CGAffineTransform(scaleX: 2, y: 2)
        
        self.staticLabel1.text = "We are assessing your loan eligibilty..."
        self.staticLabel2.text = "This can take upto \(self.waitTime) seconds"
        
        self.staticLabel1.font = CustomFont.shared().GETFONT_REGULAR(18)
        self.staticLabel2.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        callServerAfterWaitTime()
    }
    
    func setData(time: Int?) {
        if let time = time {
            self.waitTime = time
        }
    }
    
    private func callServerAfterWaitTime() {
        let time = DispatchTime(uptimeNanoseconds: DispatchTime.now().uptimeNanoseconds + (UInt64(self.waitTime) * 1000000000))
        
        DispatchQueue.main.asyncAfter(deadline: time) {
            DispatchQueue.main.async {
                Webservices.shared().fetchLoginData { isSuccess in
                    if isSuccess {
                        CommonHandler.shared().navigationHandleBasedOnLoginData()
                    }
                }
            }
        }
    }
}
